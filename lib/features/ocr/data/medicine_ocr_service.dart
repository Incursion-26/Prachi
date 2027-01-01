import 'dart:io';
import 'dart:math' as math;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../domain/medicine_text_extractor.dart';
import '../domain/ocr_scan_result.dart';
import 'image_preprocessor.dart';

/// Completely offline on-device OCR service backed by Google ML Kit's bundled
/// Latin text recognition model (`com.google.mlkit:text-recognition`).
///
/// Uses an adaptive multi-pass pipeline so clear cartons complete in a single
/// fast pass, while faint dot-matrix strips or rotated labels automatically
/// trigger enhancement and orientation retries.
class MedicineOcrService {
  MedicineOcrService({
    ImagePreprocessor? preprocessor,
    MedicineTextExtractor? extractor,
  })  : _preprocessor = preprocessor ?? const ImagePreprocessor(),
        _extractor = extractor ?? MedicineTextExtractor();

  final ImagePreprocessor _preprocessor;
  final MedicineTextExtractor _extractor;
  TextRecognizer? _recognizer;
  bool _isClosed = false;

  TextRecognizer _ensureRecognizer() {
    if (_isClosed) {
      throw StateError('MedicineOcrService has already been disposed.');
    }
    return _recognizer ??= TextRecognizer(script: TextRecognitionScript.latin);
  }

  /// Runs offline OCR and structured extraction on [imagePath].
  ///
  /// Set [cropToViewfinder] to `true` for live camera captures taken inside
  /// the scanner guide frame; leave `false` for full gallery images.
  Future<OcrExtractedData> scanImageFile(
    String imagePath, {
    MedicinePackagingFormat packagingFormat = MedicinePackagingFormat.auto,
    bool cropToViewfinder = false,
    void Function(String status)? onProgress,
  }) async {
    final stopwatch = Stopwatch()..start();
    var passesRun = 0;

    // Pass 1: Fast EXIF-normalized (+ optional ROI crop) pass.
    onProgress?.call('Reading medicine label offline...');
    var best = await _runSinglePass(
      sourcePath: imagePath,
      profile: PreprocessProfile.fast,
      packagingFormat: packagingFormat,
      cropToViewfinder: cropToViewfinder,
      rotationDegrees: 0,
    );
    passesRun++;

    // Pass 2: If batch or expiry is missing/low-confidence, run the
    // dot-matrix/foil enhancement pass and merge the strongest fields.
    if (!best.hasHighConfidenceCriticalFields) {
      onProgress?.call('Enhancing faint or dot-matrix print...');
      final enhanced = await _runSinglePass(
        sourcePath: imagePath,
        profile: PreprocessProfile.dotMatrixEnhanced,
        packagingFormat: packagingFormat,
        cropToViewfinder: cropToViewfinder,
        rotationDegrees: 0,
      );
      passesRun++;
      best = _mergeResults(best, enhanced);
    }

    // Pass 3: If camera capture cropped too tightly and missed critical fields,
    // retry the uncropped full frame once before rotating.
    if (cropToViewfinder && !best.hasCriticalFields) {
      onProgress?.call('Scanning full frame...');
      final fullFrame = await _runSinglePass(
        sourcePath: imagePath,
        profile: PreprocessProfile.fast,
        packagingFormat: packagingFormat,
        cropToViewfinder: false,
        rotationDegrees: 0,
      );
      passesRun++;
      best = _mergeResults(best, fullFrame);
    }

    // Pass 4: Orientation recovery for sideways/upside-down strips or bottles.
    // Only executed when both batch and expiry are still missing or text is sparse.
    final sparseText = best.rawText.trim().length < 18;
    if (sparseText || (!best.batchNumber.isPresent && !best.expDate.isPresent)) {
      for (final angle in const [90, 270, 180]) {
        onProgress?.call('Checking rotated orientation ($angle°)...');
        final rotated = await _runSinglePass(
          sourcePath: imagePath,
          profile: PreprocessProfile.fast,
          packagingFormat: packagingFormat,
          cropToViewfinder: false,
          rotationDegrees: angle,
        );
        passesRun++;
        best = _mergeResults(best, rotated);
        if (best.hasHighConfidenceCriticalFields) break;
      }
    }

    stopwatch.stop();

    return OcrExtractedData(
      medicineName: best.medicineName,
      batchNumber: best.batchNumber,
      mfgDate: best.mfgDate,
      expDate: best.expDate,
      manufacturer: best.manufacturer,
      rawText: best.rawText,
      warnings: best.warnings,
      packagingFormat: packagingFormat,
      processingMs: stopwatch.elapsedMilliseconds,
      passesRun: passesRun,
      appliedRotationDegrees: best.appliedRotationDegrees,
    );
  }

  Future<OcrExtractedData> _runSinglePass({
    required String sourcePath,
    required PreprocessProfile profile,
    required MedicinePackagingFormat packagingFormat,
    required bool cropToViewfinder,
    required int rotationDegrees,
  }) async {
    File? tempFile;
    try {
      final preprocessed = await _preprocessor.preprocessFile(
        sourcePath: sourcePath,
        profile: profile,
        packagingFormat: packagingFormat,
        cropToViewfinder: cropToViewfinder,
        rotationDegrees: rotationDegrees,
      );
      tempFile = preprocessed.file;

      final inputImage = InputImage.fromFilePath(tempFile.path);
      final recognized = await _ensureRecognizer().processImage(inputImage);
      final observations = _toObservations(recognized);

      return _extractor.extract(
        observations,
        packagingFormat: packagingFormat,
        appliedRotationDegrees: rotationDegrees,
      );
    } finally {
      if (tempFile != null) {
        try {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        } catch (_) {
          // Non-fatal temp cache cleanup failure.
        }
      }
    }
  }

  List<OcrLineObservation> _toObservations(RecognizedText recognized) {
    final lines = <OcrLineObservation>[];
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        final text = line.text.trim();
        if (text.isEmpty) continue;

        final confidence = _computeLineConfidence(line);
        final rect = line.boundingBox;
        lines.add(
          OcrLineObservation(
            text: text,
            confidence: confidence,
            boundingBox: OcrBoundingBox(
              left: rect.left,
              top: rect.top,
              right: rect.right,
              bottom: rect.bottom,
            ),
            angle: line.angle,
          ),
        );
      }
    }

    // Sort top-to-bottom, left-to-right so multi-column labels pair cleanly.
    lines.sort((a, b) {
      final aTop = a.boundingBox?.top ?? 0;
      final bTop = b.boundingBox?.top ?? 0;
      final dy = (aTop - bTop).abs();
      final avgHeight = math.max(
        10.0,
        ((a.boundingBox?.height ?? 16) + (b.boundingBox?.height ?? 16)) / 2,
      );
      if (dy < avgHeight * 0.55) {
        final aLeft = a.boundingBox?.left ?? 0;
        final bLeft = b.boundingBox?.left ?? 0;
        return aLeft.compareTo(bLeft);
      }
      return aTop.compareTo(bTop);
    });

    return lines;
  }

  /// Combines ML Kit's line confidence with element-level confidence when
  /// reported by Android. Returns `null` if unavailable (never fabricates 1.0).
  double? _computeLineConfidence(TextLine line) {
    final elementScores = line.elements
        .map((e) => e.confidence)
        .whereType<double>()
        .where((c) => c >= 0.0 && c <= 1.0)
        .toList();

    if (elementScores.isNotEmpty) {
      final avg = elementScores.reduce((a, b) => a + b) / elementScores.length;
      final lineScore = line.confidence;
      if (lineScore != null && lineScore >= 0.0 && lineScore <= 1.0) {
        return (avg * 0.65 + lineScore * 0.35).clamp(0.0, 1.0);
      }
      return avg.clamp(0.0, 1.0);
    }

    final lineScore = line.confidence;
    if (lineScore != null && lineScore >= 0.0 && lineScore <= 1.0) {
      return lineScore;
    }
    return null;
  }

  /// Merges two OCR passes field-by-field, keeping whichever result has the
  /// higher validated confidence for each field.
  OcrExtractedData _mergeResults(
    OcrExtractedData primary,
    OcrExtractedData secondary,
  ) {
    ExtractedField<T> pickBest<T>(ExtractedField<T> a, ExtractedField<T> b) {
      if (a.isPresent && !b.isPresent) return a;
      if (!a.isPresent && b.isPresent) return b;
      return b.confidence > a.confidence ? b : a;
    }

    final mergedBatch = pickBest(primary.batchNumber, secondary.batchNumber);
    final mergedMfg = pickBest(primary.mfgDate, secondary.mfgDate);
    final mergedExp = pickBest(primary.expDate, secondary.expDate);
    final mergedName = pickBest(primary.medicineName, secondary.medicineName);
    final mergedManufacturer =
        pickBest(primary.manufacturer, secondary.manufacturer);

    // Choose whichever raw OCR transcript captured more useful text.
    final useSecondaryRaw =
        secondary.rawText.trim().length > primary.rawText.trim().length;
    final rawText = useSecondaryRaw ? secondary.rawText : primary.rawText;
    final rotation = useSecondaryRaw
        ? secondary.appliedRotationDegrees
        : primary.appliedRotationDegrees;

    // Recompute concise warnings based on merged final fields.
    final warnings = <String>{
      ...primary.warnings.where((w) => !w.contains('could not be read') && !w.contains('No readable text')),
      ...secondary.warnings.where((w) => !w.contains('could not be read') && !w.contains('No readable text')),
    };

    if (!mergedBatch.isPresent) {
      warnings.add(
        'Batch number could not be read reliably. Please enter it manually.',
      );
    }
    if (!mergedExp.isPresent) {
      warnings.add(
        'Expiry date could not be read reliably. Please enter it manually.',
      );
    }

    return OcrExtractedData(
      medicineName: mergedName,
      batchNumber: mergedBatch,
      mfgDate: mergedMfg,
      expDate: mergedExp,
      manufacturer: mergedManufacturer,
      rawText: rawText,
      warnings: warnings.toList(),
      packagingFormat: primary.packagingFormat,
      appliedRotationDegrees: rotation,
    );
  }

  Future<void> dispose() async {
    _isClosed = true;
    final recognizer = _recognizer;
    _recognizer = null;
    if (recognizer != null) {
      try {
        await recognizer.close();
      } catch (_) {
        // Safe cleanup.
      }
    }
  }
}
