import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/ocr_scan_result.dart';

/// Processing profile selected by the multi-pass OCR pipeline.
enum PreprocessProfile {
  /// Fast orientation fix, optional ROI crop, resize, and gentle contrast boost
  /// only when the frame is noticeably dark or low-contrast.
  fast,

  /// Stronger luminance stretch, mild noise reduction, and sharpening tuned
  /// for faint dot-matrix printing and reflective foil blister strips.
  dotMatrixEnhanced,
}

/// Pure-Dart preprocessing configuration passed cleanly across isolates.
class PreprocessRequest {
  const PreprocessRequest({
    required this.bytes,
    required this.profile,
    this.cropToViewfinder = false,
    this.cropWidthFraction = 0.90,
    this.cropHeightFraction = 0.56,
    this.rotationDegrees = 0,
    this.maxDimension = 1600,
    this.minWidthForSmallText = 720,
  });

  final Uint8List bytes;
  final PreprocessProfile profile;
  final bool cropToViewfinder;
  final double cropWidthFraction;
  final double cropHeightFraction;
  final int rotationDegrees;
  final int maxDimension;
  final int minWidthForSmallText;
}

/// Metadata summarizing what preprocessing actually ran on a frame.
class PreprocessStats {
  const PreprocessStats({
    required this.originalWidth,
    required this.originalHeight,
    required this.processedWidth,
    required this.processedHeight,
    required this.meanLuminance,
    required this.contrastRange,
    required this.appliedContrastStretch,
    required this.appliedUpscale,
    required this.appliedDenoiseAndSharpen,
    required this.appliedRotationDegrees,
  });

  final int originalWidth;
  final int originalHeight;
  final int processedWidth;
  final int processedHeight;
  final double meanLuminance;
  final int contrastRange;
  final bool appliedContrastStretch;
  final bool appliedUpscale;
  final bool appliedDenoiseAndSharpen;
  final int appliedRotationDegrees;
}

class PreprocessedImageBytes {
  const PreprocessedImageBytes({
    required this.bytes,
    required this.stats,
  });

  final Uint8List bytes;
  final PreprocessStats stats;
}

/// Fast on-device image preprocessor running inside a background isolate so
/// camera capture and verification UI remain smooth.
class ImagePreprocessor {
  const ImagePreprocessor();

  /// Loads [sourcePath], preprocesses it in a background isolate, and writes a
  /// temporary JPEG suitable for [InputImage.fromFilePath].
  ///
  /// Callers are responsible for deleting the returned file once OCR finishes.
  Future<({File file, PreprocessStats stats})> preprocessFile({
    required String sourcePath,
    required PreprocessProfile profile,
    MedicinePackagingFormat packagingFormat = MedicinePackagingFormat.auto,
    bool cropToViewfinder = false,
    int rotationDegrees = 0,
  }) async {
    final rawBytes = await File(sourcePath).readAsBytes();
    final request = PreprocessRequest(
      bytes: rawBytes,
      profile: profile,
      cropToViewfinder: cropToViewfinder,
      cropWidthFraction: packagingFormat.cropWidthFraction,
      cropHeightFraction: packagingFormat.cropHeightFraction,
      rotationDegrees: rotationDegrees,
    );

    final processed = await Isolate.run(() => preprocessBytes(request));
    final tempDir = await getTemporaryDirectory();
    final outPath = p.join(
      tempDir.path,
      'mediguard_ocr_${profile.name}_${rotationDegrees}_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    final outFile = File(outPath);
    await outFile.writeAsBytes(processed.bytes, flush: true);
    return (file: outFile, stats: processed.stats);
  }

  /// Pure-Dart image preprocessing entrypoint (also used directly by tests).
  static PreprocessedImageBytes preprocessBytes(PreprocessRequest request) {
    final decoded = img.decodeImage(request.bytes);
    if (decoded == null) {
      throw const FormatException('Could not decode captured medicine image.');
    }

    final originalWidth = decoded.width;
    final originalHeight = decoded.height;

    // 1. Bake EXIF orientation (critical for Samsung/Android camera captures).
    var working = img.bakeOrientation(decoded);

    // 2. Optional manual rotation pass for sideways strips/bottles/cartons.
    final normalizedRotation = ((request.rotationDegrees % 360) + 360) % 360;
    if (normalizedRotation != 0) {
      working = img.copyRotate(working, angle: normalizedRotation);
    }

    // 3. Optional ROI crop matching the viewfinder overlay frame.
    if (request.cropToViewfinder) {
      final wf = request.cropWidthFraction.clamp(0.40, 1.0);
      final hf = request.cropHeightFraction.clamp(0.30, 1.0);
      final cropW = (working.width * wf).round().clamp(1, working.width);
      final cropH = (working.height * hf).round().clamp(1, working.height);
      final cropX = ((working.width - cropW) / 2).round();
      final cropY = ((working.height - cropH) / 2).round();
      working = img.copyCrop(
        working,
        x: cropX,
        y: cropY,
        width: cropW,
        height: cropH,
      );
    }

    // 4. Smart resizing: cap oversized camera shots to keep OCR fast while
    //    gently upscaling small cropped strips so tiny batch digits sharpen.
    var appliedUpscale = false;
    final maxDim = math.max(working.width, working.height);
    if (maxDim > request.maxDimension) {
      final scale = request.maxDimension / maxDim;
      working = img.copyResize(
        working,
        width: math.max(1, (working.width * scale).round()),
        height: math.max(1, (working.height * scale).round()),
        interpolation: img.Interpolation.linear,
      );
    } else if (working.width < request.minWidthForSmallText &&
        working.width > 0) {
      final scale = math.min(2.0, request.minWidthForSmallText / working.width);
      working = img.copyResize(
        working,
        width: (working.width * scale).round(),
        height: (working.height * scale).round(),
        interpolation: img.Interpolation.cubic,
      );
      appliedUpscale = true;
    }

    // 5. Measure luminance histogram to skip unnecessary pixel transforms.
    final stats = _computeLuminanceStats(working);
    final isLowContrast = stats.contrastRange < 155;
    final isTooDarkOrBright = stats.meanLuminance < 85 || stats.meanLuminance > 205;

    var appliedContrast = false;
    var appliedDenoiseAndSharpen = false;

    if (request.profile == PreprocessProfile.fast) {
      if (isLowContrast || isTooDarkOrBright) {
        working = _applyContrastAndBrightness(
          working,
          lowPct: stats.p2,
          highPct: stats.p98,
          meanLuminance: stats.meanLuminance,
          strength: 0.72,
          toGrayscale: false,
        );
        appliedContrast = true;
      }
    } else {
      // Dot-matrix / faint foil pass: convert to grayscale, gently denoise to
      // reduce metallic specular speckle, apply stronger percentile contrast
      // stretch + brightness correction, then mild unsharp masking.
      working = img.grayscale(working);
      working = _applyBoxBlur3x3(working, blendOriginal: 0.35);
      final grayStats = _computeLuminanceStats(working);
      working = _applyContrastAndBrightness(
        working,
        lowPct: grayStats.p2,
        highPct: grayStats.p98,
        meanLuminance: grayStats.meanLuminance,
        strength: 0.96,
        toGrayscale: true,
      );
      working = _applyUnsharpMask(working, amount: 0.85);
      appliedContrast = true;
      appliedDenoiseAndSharpen = true;
    }

    final encoded = Uint8List.fromList(img.encodeJpg(working, quality: 92));
    return PreprocessedImageBytes(
      bytes: encoded,
      stats: PreprocessStats(
        originalWidth: originalWidth,
        originalHeight: originalHeight,
        processedWidth: working.width,
        processedHeight: working.height,
        meanLuminance: stats.meanLuminance,
        contrastRange: stats.contrastRange,
        appliedContrastStretch: appliedContrast,
        appliedUpscale: appliedUpscale,
        appliedDenoiseAndSharpen: appliedDenoiseAndSharpen,
        appliedRotationDegrees: normalizedRotation,
      ),
    );
  }

  static _LuminanceStats _computeLuminanceStats(img.Image image) {
    final hist = List<int>.filled(256, 0);
    // Stride sampling keeps statistics computation under ~2ms on high-res photos.
    final stepX = math.max(1, image.width ~/ 180);
    final stepY = math.max(1, image.height ~/ 180);
    var totalSamples = 0;
    var sumLum = 0.0;

    for (var y = 0; y < image.height; y += stepY) {
      for (var x = 0; x < image.width; x += stepX) {
        final px = image.getPixel(x, y);
        final lum = (0.299 * px.r + 0.587 * px.g + 0.114 * px.b)
            .round()
            .clamp(0, 255);
        hist[lum]++;
        sumLum += lum;
        totalSamples++;
      }
    }

    if (totalSamples == 0) {
      return const _LuminanceStats(
        meanLuminance: 128,
        p2: 0,
        p98: 255,
      );
    }

    final targetLow = (totalSamples * 0.02).round();
    final targetHigh = (totalSamples * 0.98).round();
    var cumulative = 0;
    var p2 = 0;
    var p98 = 255;
    var foundLow = false;

    for (var i = 0; i < 256; i++) {
      cumulative += hist[i];
      if (!foundLow && cumulative >= targetLow) {
        p2 = i;
        foundLow = true;
      }
      if (cumulative >= targetHigh) {
        p98 = i;
        break;
      }
    }

    return _LuminanceStats(
      meanLuminance: sumLum / totalSamples,
      p2: p2,
      p98: p98,
    );
  }

  static img.Image _applyContrastAndBrightness(
    img.Image src, {
    required int lowPct,
    required int highPct,
    required double meanLuminance,
    required double strength,
    required bool toGrayscale,
  }) {
    final range = math.max(24, highPct - lowPct);

    // Compute mild gamma correction when image is noticeably dark or bright.
    var gamma = 1.0;
    if (meanLuminance < 95) {
      gamma = 0.78;
    } else if (meanLuminance > 195) {
      gamma = 1.22;
    }

    // Precompute LUT for blazing-fast pixel mapping.
    final lut = List<int>.filled(256, 0);
    for (var i = 0; i < 256; i++) {
      final stretched = (((i - lowPct) / range) * 255.0).clamp(0.0, 255.0);
      final gammaAdjusted =
          (math.pow(stretched / 255.0, gamma) * 255.0).clamp(0.0, 255.0);
      final blended = i * (1.0 - strength) + gammaAdjusted * strength;
      lut[i] = blended.round().clamp(0, 255);
    }

    final out = src.clone();
    for (var y = 0; y < out.height; y++) {
      for (var x = 0; x < out.width; x++) {
        final px = out.getPixel(x, y);
        if (toGrayscale) {
          final v = lut[px.r.round().clamp(0, 255)];
          out.setPixelRgb(x, y, v, v, v);
        } else {
          out.setPixelRgb(
            x,
            y,
            lut[px.r.round().clamp(0, 255)],
            lut[px.g.round().clamp(0, 255)],
            lut[px.b.round().clamp(0, 255)],
          );
        }
      }
    }
    return out;
  }

  /// Fast 3x3 smoothing blended with original to calm foil noise without
  /// erasing dot-matrix ink dots.
  static img.Image _applyBoxBlur3x3(
    img.Image src, {
    required double blendOriginal,
  }) {
    final out = src.clone();
    final w = src.width;
    final h = src.height;
    final inv = 1.0 - blendOriginal;

    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        var sum = 0.0;
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            sum += src.getPixel(x + dx, y + dy).r;
          }
        }
        final orig = src.getPixel(x, y).r;
        final val = (orig * blendOriginal + (sum / 9.0) * inv)
            .round()
            .clamp(0, 255);
        out.setPixelRgb(x, y, val, val, val);
      }
    }
    return out;
  }

  /// Mild unsharp mask to crisp faint embossed/dot-matrix characters.
  static img.Image _applyUnsharpMask(
    img.Image src, {
    required double amount,
  }) {
    final blurred = _applyBoxBlur3x3(src, blendOriginal: 0.0);
    final out = src.clone();
    for (var y = 0; y < out.height; y++) {
      for (var x = 0; x < out.width; x++) {
        final orig = src.getPixel(x, y).r;
        final blur = blurred.getPixel(x, y).r;
        final sharpened = (orig + (orig - blur) * amount).round().clamp(0, 255);
        out.setPixelRgb(x, y, sharpened, sharpened, sharpened);
      }
    }
    return out;
  }
}

class _LuminanceStats {
  const _LuminanceStats({
    required this.meanLuminance,
    required this.p2,
    required this.p98,
  });

  final double meanLuminance;
  final int p2;
  final int p98;

  int get contrastRange => p98 - p2;
}
