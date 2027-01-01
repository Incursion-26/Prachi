import 'dart:math' as math;

/// Confidence bucket shown to the user during verification review.
enum OcrConfidenceLevel {
  high,
  medium,
  low,
  missing,
}

/// Hint describing the physical medicine packaging being scanned.
enum MedicinePackagingFormat {
  auto('Auto', 'Full frame', 0.90, 0.56),
  strip('Strip', 'Blister / foil strip', 0.92, 0.42),
  bottle('Bottle', 'Bottle label', 0.72, 0.62),
  carton('Carton', 'Box / carton', 0.88, 0.62);

  const MedicinePackagingFormat(
    this.label,
    this.description,
    this.cropWidthFraction,
    this.cropHeightFraction,
  );

  final String label;
  final String description;

  /// Relative width of the camera viewfinder ROI crop guide (0.0-1.0).
  final double cropWidthFraction;

  /// Relative height of the camera viewfinder ROI crop guide (0.0-1.0).
  final double cropHeightFraction;
}

/// Normalized bounding box coordinates in image pixel space.
class OcrBoundingBox {
  const OcrBoundingBox({
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  final double left;
  final double top;
  final double bottom;
  final double right;

  double get width => math.max(0, right - left);
  double get height => math.max(0, bottom - top);
  double get centerX => (left + right) / 2;
  double get centerY => (top + bottom) / 2;
}

/// Platform-independent representation of one OCR line returned by the engine.
class OcrLineObservation {
  const OcrLineObservation({
    required this.text,
    this.confidence,
    this.boundingBox,
    this.angle,
  });

  final String text;

  /// On-device engine confidence in [0.0, 1.0], if available on this platform.
  final double? confidence;

  /// Bounding box in the processed image coordinate space, if available.
  final OcrBoundingBox? boundingBox;

  /// Line rotation angle in degrees, if available.
  final double? angle;
}

/// Parsed manufacturing or expiry date preserving whether a day was printed.
class OcrDateValue {
  const OcrDateValue({
    required this.date,
    required this.displayText,
    required this.hasDay,
  });

  /// Normalized date. When only month/year is printed, expiry dates default
  /// to the last day of that month and manufacturing dates to the 1st.
  final DateTime date;

  /// Clean user-facing representation (`MM/YYYY` or `DD/MM/YYYY`).
  final String displayText;

  /// Whether a specific calendar day was present in the OCR text.
  final bool hasDay;

  @override
  String toString() => displayText;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OcrDateValue &&
        other.date.year == date.year &&
        other.date.month == date.month &&
        other.date.day == date.day &&
        other.hasDay == hasDay;
  }

  @override
  int get hashCode => Object.hash(date.year, date.month, date.day, hasDay);
}

/// Single extracted field along with confidence metadata for manual review.
class ExtractedField<T> {
  const ExtractedField({
    required this.value,
    required this.confidence,
    this.rawMatch,
    this.reason,
    this.hadOcrCorrection = false,
  });

  factory ExtractedField.missing([String reason = 'Not detected — enter manually']) {
    return ExtractedField<T>(
      value: null,
      confidence: 0.0,
      reason: reason,
    );
  }

  final T? value;

  /// Combined extraction + OCR confidence in [0.0, 1.0].
  final double confidence;

  /// Original matched text snippet prior to normalization.
  final String? rawMatch;

  /// Short human-readable explanation when confidence is reduced or missing.
  final String? reason;

  /// Whether contextual OCR character repair (e.g. `O` -> `0`) was applied.
  final bool hadOcrCorrection;

  bool get isPresent => value != null;

  OcrConfidenceLevel get level {
    if (value == null) return OcrConfidenceLevel.missing;
    if (confidence >= 0.78) return OcrConfidenceLevel.high;
    if (confidence >= 0.52) return OcrConfidenceLevel.medium;
    return OcrConfidenceLevel.low;
  }

  /// Fields missing or below 0.70 confidence are flagged for manual review.
  bool get needsManualVerification => value == null || confidence < 0.70;
}

/// Structured output produced by the offline OCR pipeline.
class OcrExtractedData {
  const OcrExtractedData({
    required this.medicineName,
    required this.batchNumber,
    required this.mfgDate,
    required this.expDate,
    required this.manufacturer,
    required this.rawText,
    required this.warnings,
    required this.packagingFormat,
    this.processingMs = 0,
    this.passesRun = 1,
    this.appliedRotationDegrees = 0,
  });

  final ExtractedField<String> medicineName;
  final ExtractedField<String> batchNumber;
  final ExtractedField<OcrDateValue> mfgDate;
  final ExtractedField<OcrDateValue> expDate;
  final ExtractedField<String> manufacturer;
  final String rawText;
  final List<String> warnings;
  final MedicinePackagingFormat packagingFormat;
  final int processingMs;
  final int passesRun;
  final int appliedRotationDegrees;

  int get fieldsNeedingReviewCount {
    var count = 0;
    if (medicineName.needsManualVerification) count++;
    if (batchNumber.needsManualVerification) count++;
    if (mfgDate.needsManualVerification) count++;
    if (expDate.needsManualVerification) count++;
    if (manufacturer.needsManualVerification) count++;
    return count;
  }

  bool get hasLowConfidenceFields => fieldsNeedingReviewCount > 0;

  bool get hasCriticalFields =>
      batchNumber.isPresent && expDate.isPresent;

  bool get hasHighConfidenceCriticalFields =>
      batchNumber.isPresent &&
      batchNumber.confidence >= 0.75 &&
      expDate.isPresent &&
      expDate.confidence >= 0.75;
}

/// Final user-reviewed values submitted from [VerifyScanScreen].
class VerifiedMedicineScan {
  const VerifiedMedicineScan({
    required this.medicineName,
    required this.batchNumber,
    required this.mfgDateText,
    required this.expDateText,
    required this.manufacturer,
    this.expDate,
    this.mfgDate,
    this.rawOcrText = '',
  });

  final String medicineName;
  final String batchNumber;
  final String mfgDateText;
  final String expDateText;
  final String manufacturer;
  final DateTime? expDate;
  final DateTime? mfgDate;
  final String rawOcrText;
}
