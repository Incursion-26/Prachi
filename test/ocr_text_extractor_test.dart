import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:medicine_verification_system/features/ocr/data/image_preprocessor.dart';
import 'package:medicine_verification_system/features/ocr/domain/medicine_text_extractor.dart';
import 'package:medicine_verification_system/features/ocr/domain/ocr_scan_result.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 31);
  late MedicineTextExtractor extractor;

  setUp(() {
    extractor = MedicineTextExtractor(referenceDate: referenceDate);
  });

  group('Batch number extraction', () {
    test('extracts standard BATCH NO / B.NO / LOT NO variations', () {
      const cases = <String, String>{
        'BATCH NO: ABC123': 'ABC123',
        'B.NO: ABC123': 'ABC123',
        'LOT NO: ABC123': 'ABC123',
        'B.No. KVR-2409A': 'KVR-2409A',
        'Batch Number : VNDOB12': 'VNDOB12',
        'LOT # SMP-114': 'SMP-114',
        'B / NO: AMX-331K': 'AMX-331K',
        'B . No . DLR-709P': 'DLR-709P',
      };

      for (final entry in cases.entries) {
        final result = extractor.extractFromText(entry.key);
        expect(
          result.batchNumber.value,
          entry.value,
          reason: 'Failed for input "${entry.key}"',
        );
        expect(result.batchNumber.isPresent, isTrue);
      }
    });

    test('handles inline batch followed tightly by MFG/EXP/MRP', () {
      const text = 'B.No. KVR-2409A MFG 04/2025 EXP 03/2027 MRP Rs. 85.00';
      final result = extractor.extractFromText(text);
      expect(result.batchNumber.value, 'KVR-2409A');
      expect(result.mfgDate.value?.displayText, '04/2025');
      expect(result.expDate.value?.displayText, '03/2027');
    });

    test('handles batch label on one line and code on the next line', () {
      const text = '''
Paratab Plus
BATCH NO:
VND0812
MFG: 02/2025
EXP: 01/2028
''';
      final result = extractor.extractFromText(text);
      expect(result.batchNumber.value, 'VND0812');
      expect(result.expDate.value?.displayText, '01/2028');
    });

    test('rejects license numbers, MRP, dates, years, phones, and barcodes', () {
      const nonBatchText = '''
Ceftrilax 250
M.L. No. 123456
D.L. No. DL-99887
MRP Rs. 145.50
500MG TABLETS
Toll Free: 1800123456
EAN: 8901234567890
2027
05/2027
''';
      final result = extractor.extractFromText(nonBatchText);
      expect(result.batchNumber.value, isNull);
      expect(result.batchNumber.needsManualVerification, isTrue);
      expect(
        result.warnings.any((w) => w.toLowerCase().contains('batch')),
        isTrue,
      );
    });

    test('never invents a batch number when completely missing', () {
      const text = '''
Gastromint Gel
Keep out of reach of children
EXP 09/2027
''';
      final result = extractor.extractFromText(text);
      expect(result.batchNumber.isPresent, isFalse);
      expect(result.batchNumber.value, isNull);
      expect(result.batchNumber.level, OcrConfidenceLevel.missing);
    });
  });

  group('Expiry and manufacturing date extraction', () {
    test('extracts common EXP date formats accurately', () {
      const cases = <String, String>{
        'EXP 05/2027': '05/2027',
        'EXP DATE: 05-2027': '05/2027',
        'EXP: 15/05/2027': '15/05/2027',
        'EXP.DT. MAY 2027': '05/2027',
        'EXPIRY: 15-MAY-2027': '15/05/2027',
        'USE BEFORE 08/27': '08/2027',
        "B.B. DEC'27": '12/2027',
        'VALID UPTO: 2027-05-31': '31/05/2027',
      };

      for (final entry in cases.entries) {
        final result = extractor.extractFromText(entry.key);
        expect(
          result.expDate.value?.displayText,
          entry.value,
          reason: 'Failed for EXP input "${entry.key}"',
        );
        expect(result.expDate.needsManualVerification, isFalse);
      }
    });

    test('distinguishes MFG from EXP on same line and ignores MFG BY', () {
      const text = '''
Amoxiliv 500
B.No: AMX-331K
MFG BY: Kaveri Formulations Pvt. Ltd.
MFG: 04/2025   EXP: 03/2028
''';
      final result = extractor.extractFromText(text);
      expect(result.mfgDate.value?.displayText, '04/2025');
      expect(result.expDate.value?.displayText, '03/2028');
      expect(result.manufacturer.value, 'Kaveri Formulations Pvt. Ltd');
      expect(result.expDate.value!.date.isAfter(result.mfgDate.value!.date), isTrue);
    });

    test('supports PKD, MFD, and DOM as manufacturing date labels', () {
      expect(
        extractor.extractFromText('PKD 01/26').mfgDate.value?.displayText,
        '01/2026',
      );
      expect(
        extractor.extractFromText('MFD: 12-03-2025').mfgDate.value?.displayText,
        '12/03/2025',
      );
      expect(
        extractor.extractFromText('DOM: APR 2025').mfgDate.value?.displayText,
        '04/2025',
      );
    });

    test('handles dual-column blister strip header and values', () {
      const text = '''
MFG.DT.   EXP.DT.
04/2025   03/2028
''';
      final result = extractor.extractFromText(text);
      expect(result.mfgDate.value?.displayText, '04/2025');
      expect(result.expDate.value?.displayText, '03/2028');
    });

    test('rejects impossible calendar dates', () {
      expect(extractor.extractFromText('EXP 32/05/2027').expDate.value, isNull);
      expect(extractor.extractFromText('EXP 31/02/2027').expDate.value, isNull);
      expect(extractor.extractFromText('EXP 13/2027').expDate.value, isNull);
    });

    test('warns and lowers confidence when EXP is not after MFG', () {
      const text = '''
B.No: KVR-100A
MFG: 08/2027
EXP: 05/2027
''';
      final result = extractor.extractFromText(text);
      expect(result.mfgDate.needsManualVerification, isTrue);
      expect(result.expDate.needsManualVerification, isTrue);
      expect(
        result.warnings.any((w) => w.contains('not after manufacturing date')),
        isTrue,
      );
    });

    test('flags expired medicine clearly', () {
      final result = extractor.extractFromText('EXP 05/2025');
      expect(result.expDate.value?.displayText, '05/2025');
      expect(
        result.warnings.any((w) => w.contains('EXPIRED')),
        isTrue,
      );
    });

    test('marks missing expiry date for manual entry', () {
      final result = extractor.extractFromText('BATCH NO: ABC123');
      expect(result.batchNumber.value, 'ABC123');
      expect(result.expDate.isPresent, isFalse);
      expect(result.expDate.level, OcrConfidenceLevel.missing);
    });

    test('flags unlabeled dates as low confidence instead of guessing silently', () {
      const text = '''
Kavecold Relief
04/2025   03/2028
''';
      final result = extractor.extractFromText(text);
      expect(result.mfgDate.value?.displayText, '04/2025');
      expect(result.expDate.value?.displayText, '03/2028');
      expect(result.mfgDate.needsManualVerification, isTrue);
      expect(result.expDate.needsManualVerification, isTrue);
    });
  });

  group('Dot-matrix OCR repair and confidence scoring', () {
    test('repairs common OCR look-alike characters inside date slots', () {
      const text = 'EXP: O5/2O27';
      final result = extractor.extractFromText(text);
      expect(result.expDate.value?.displayText, '05/2027');
      expect(result.expDate.hadOcrCorrection, isTrue);
    });

    test('repairs OCR typos in abbreviated month names', () {
      expect(
        extractor.extractFromText('EXP 0CT 2027').expDate.value?.displayText,
        '10/2027',
      );
      expect(
        extractor.extractFromText('EXP N0V-27').expDate.value?.displayText,
        '11/2027',
      );
    });

    test('flags low-confidence engine observations for manual verification', () {
      final result = extractor.extract(
        const [
          OcrLineObservation(text: 'B.No: KVR-2409A', confidence: 0.41),
          OcrLineObservation(text: 'EXP: 05/2027', confidence: 0.38),
        ],
      );
      expect(result.batchNumber.value, 'KVR-2409A');
      expect(result.batchNumber.needsManualVerification, isTrue);
      expect(result.expDate.value?.displayText, '05/2027');
      expect(result.expDate.needsManualVerification, isTrue);
    });

    test('uses bounding box height to pick prominent medicine name', () {
      final result = extractor.extract(
        const [
          OcrLineObservation(
            text: 'Rx Oral Tablet',
            confidence: 0.90,
            boundingBox: OcrBoundingBox(left: 10, top: 10, right: 180, bottom: 26),
          ),
          OcrLineObservation(
            text: 'Ceftrilax 250',
            confidence: 0.95,
            boundingBox: OcrBoundingBox(left: 10, top: 40, right: 260, bottom: 88),
          ),
          OcrLineObservation(
            text: 'B.No: KVR-2409A',
            confidence: 0.92,
            boundingBox: OcrBoundingBox(left: 10, top: 100, right: 200, bottom: 120),
          ),
          OcrLineObservation(
            text: 'Manufactured by: Kaveri Formulations',
            confidence: 0.90,
            boundingBox: OcrBoundingBox(left: 10, top: 140, right: 320, bottom: 158),
          ),
        ],
        packagingFormat: MedicinePackagingFormat.carton,
      );

      expect(result.medicineName.value, 'Ceftrilax 250');
      expect(result.batchNumber.value, 'KVR-2409A');
      expect(result.manufacturer.value, 'Kaveri Formulations');
    });
  });

  group('Synthetic image preprocessing pipeline', () {
    Uint8List buildLowContrastStripImage({int width = 500, int height = 260}) {
      final image = img.Image(width: width, height: height);
      // Flat metallic-gray background with faint darker bar mimicking dot-matrix foil.
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final isStripe = y > 95 && y < 165 && x > 60 && x < width - 60;
          final v = isStripe ? 128 : 165;
          image.setPixelRgb(x, y, v, v, v);
        }
      }
      return Uint8List.fromList(img.encodePng(image));
    }

    test('fast profile upscales small strip and stretches low contrast', () {
      final png = buildLowContrastStripImage(width: 480, height: 220);
      final out = ImagePreprocessor.preprocessBytes(
        PreprocessRequest(
          bytes: png,
          profile: PreprocessProfile.fast,
          cropToViewfinder: true,
          cropWidthFraction: MedicinePackagingFormat.strip.cropWidthFraction,
          cropHeightFraction: MedicinePackagingFormat.strip.cropHeightFraction,
        ),
      );

      expect(out.bytes, isNotEmpty);
      expect(out.stats.appliedUpscale, isTrue);
      expect(out.stats.appliedContrastStretch, isTrue);
      expect(out.stats.processedWidth, greaterThanOrEqualTo(720));
    });

    test('dot-matrix profile applies grayscale denoise, stretch, and sharpen', () {
      final png = buildLowContrastStripImage(width: 1000, height: 600);
      final out = ImagePreprocessor.preprocessBytes(
        PreprocessRequest(
          bytes: png,
          profile: PreprocessProfile.dotMatrixEnhanced,
          rotationDegrees: 90,
        ),
      );

      expect(out.bytes, isNotEmpty);
      expect(out.stats.appliedDenoiseAndSharpen, isTrue);
      expect(out.stats.appliedContrastStretch, isTrue);
      expect(out.stats.appliedRotationDegrees, 90);
      // Rotation swaps 1000x600 -> 600x1000, then small-text upscale lifts width to 720.
      expect(out.stats.appliedUpscale, isTrue);
      expect(out.stats.processedWidth, 720);
      expect(out.stats.processedHeight, 1200);
    });
  });
}
