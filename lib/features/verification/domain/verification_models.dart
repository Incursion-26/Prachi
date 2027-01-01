/// Outcome produced by [BatchVerificationEngine].
///
/// IMPORTANT: [notListed] strictly means no matching entry was found in the
/// locally available alert database — it MUST NEVER be presented as SAFE,
/// APPROVED, or VERIFIED.
enum VerificationStatus {
  match('MATCH'),
  nearMatch('NEAR MATCH'),
  notListed('NOT LISTED');

  const VerificationStatus(this.label);

  final String label;
}

/// Describes how closely a single scanned/entered field matches a local alert record.
enum FieldMatchQuality {
  exact('Exact match'),
  normalizedExact('Normalized match'),
  ocrConfused('OCR look-alike match'),
  fuzzy('Partial / fuzzy match'),
  mismatch('Does not match'),
  missingInput('Not provided'),
  missingRecord('Not in alert record');

  const FieldMatchQuality(this.label);

  final String label;

  bool get isStrongMatch =>
      this == FieldMatchQuality.exact ||
      this == FieldMatchQuality.normalizedExact;
}

/// Structured local medicine alert entry mapped from SQLite (`MedicineAlerts`).
class MedicineAlertRecord {
  const MedicineAlertRecord({
    required this.alertKey,
    required this.medicineName,
    required this.manufacturer,
    required this.batchNumber,
    required this.alertType,
    required this.alertDate,
    required this.sourceDocument,
    required this.datasetVersion,
    this.normalizedMedicineName = '',
    this.normalizedManufacturer = '',
    this.normalizedBatchNumber = '',
    this.datasetMonth = '',
    this.sourceDocumentUrl,
    this.sourceOrganisation = 'Unknown',
    this.state,
    this.mfgDate,
    this.expiryDate,
    this.additionalInfo,
    this.allergyFlag = 'None',
    this.recordStatus = 'sample',
    this.isSampleData = false,
  });

  final String alertKey;
  final String medicineName;
  final String normalizedMedicineName;
  final String manufacturer;
  final String normalizedManufacturer;
  final String batchNumber;
  final String normalizedBatchNumber;
  final String? mfgDate;
  final String? expiryDate;

  /// Alert category such as `NSQ`, `Spurious`, `Misbranded`, or `NSQ (Sample)`.
  final String alertType;

  /// Completeness/trust status: `official`, `incomplete_review`, or `sample`.
  final String recordStatus;

  /// Publication date string (e.g. `2026-11-15` or `2026-11`).
  final String alertDate;

  /// Month covered by the record (`YYYY-MM`).
  final String datasetMonth;
  final String sourceDocument;
  final String? sourceDocumentUrl;
  final String sourceOrganisation;
  final String? state;
  final String? additionalInfo;
  final String allergyFlag;
  final String datasetVersion;

  /// Explicitly marks prototype/demo entries so they are never confused with
  /// official CDSCO publications.
  final bool isSampleData;

  /// Parses an entry from a monthly offline JSON alert bundle.
  factory MedicineAlertRecord.fromBundleJson(
    Map<String, dynamic> json, {
    required String datasetVersion,
    String? defaultSourceOrganisation,
    String? defaultSourceDocument,
    String? defaultSourceDocumentUrl,
    String? defaultDatasetMonth,
    bool isSampleData = false,
  }) {
    String req(String key) {
      final v = json[key];
      if (v is! String || v.trim().isEmpty) {
        throw FormatException('Missing required alert field "$key".');
      }
      return v.trim();
    }

    String opt(List<String> keys, [String fallback = '']) {
      for (final key in keys) {
        final v = json[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
      return fallback;
    }

    final batch = req('batchNumber');
    final medicine = req('medicineName');
    final manufacturer = opt(['manufacturer', 'manufacturerName']);
    final alertType = opt(
      ['alertCategory', 'alertType'],
      '',
    );
    if (alertType.isEmpty) {
      throw const FormatException(
        'Missing required alert field "alertCategory" / "alertType".',
      );
    }
    final alertDate = opt(['alertDate', 'publicationDate']);
    if (alertDate.isEmpty) {
      throw const FormatException(
        'Missing required alert field "alertDate" / "publicationDate".',
      );
    }

    final sourceDoc = opt(
      ['sourceDocument'],
      defaultSourceDocument ?? '',
    );
    if (sourceDoc.isEmpty) {
      throw const FormatException('Missing required alert field "sourceDocument".');
    }

    final sourceOrg = opt(
      ['sourceOrganisation', 'sourceOrganization'],
      defaultSourceOrganisation ?? 'Unknown',
    );
    final sourceUrl = opt(
      ['sourceDocumentUrl', 'sourceUrl'],
      defaultSourceDocumentUrl ?? '',
    );
    final state = opt(['state']);
    final datasetMonth = opt(
      ['datasetMonth'],
      defaultDatasetMonth ?? extractYearMonth(alertDate),
    );
    final expiry = opt(['expiryDate']);
    final extra = opt(['additionalInfo', 'remarks', 'reason']);
    final allergy = opt(['allergyFlag'], 'None');
    final providedKey = opt(['alertKey']);

    final normBatch = normalizeKeyPart(batch);
    final normMed = normalizeKeyPart(medicine);
    final normMfg = normalizeKeyPart(manufacturer);
    final canonicalKey = providedKey.isNotEmpty
        ? providedKey
        : '$normBatch|$normMed|$normMfg|${normalizeKeyPart(alertType)}|$datasetMonth';

    return MedicineAlertRecord(
      alertKey: canonicalKey,
      medicineName: medicine,
      normalizedMedicineName: normMed,
      manufacturer: manufacturer,
      normalizedManufacturer: normMfg,
      batchNumber: batch.toUpperCase(),
      normalizedBatchNumber: normBatch,
      expiryDate: expiry.isEmpty ? null : expiry,
      alertType: alertType,
      alertDate: alertDate,
      datasetMonth: datasetMonth,
      sourceDocument: sourceDoc,
      sourceDocumentUrl: sourceUrl.isEmpty ? null : sourceUrl,
      sourceOrganisation: sourceOrg,
      state: state.isEmpty ? null : state,
      additionalInfo: extra.isEmpty ? null : extra,
      allergyFlag: allergy,
      datasetVersion: datasetVersion,
      isSampleData: isSampleData,
    );
  }

  static String normalizeKeyPart(String raw) {
    return raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '');
  }

  static String extractYearMonth(String dateText) {
    final match = RegExp(r'(20\d{2})[/\-.](0[1-9]|1[0-2])').firstMatch(dateText);
    if (match != null) return '${match.group(1)}-${match.group(2)}';
    final rev = RegExp(r'(0[1-9]|1[0-2])[/\-.](20\d{2})').firstMatch(dateText);
    if (rev != null) return '${rev.group(2)}-${rev.group(1)}';
    return '';
  }
}

/// Information passed from OCR/review screen (or manual entry) into verification.
class MedicineVerificationQuery {
  const MedicineVerificationQuery({
    required this.batchNumber,
    this.medicineName = '',
    this.manufacturer = '',
    this.mfgDateText = '',
    this.expiryDateText = '',
    this.expiryDate,
  });

  final String batchNumber;
  final String medicineName;
  final String manufacturer;
  final String mfgDateText;
  final String expiryDateText;
  final DateTime? expiryDate;
}

/// Comparison result for one medicine attribute against an alert record.
class FieldMatchDetail {
  const FieldMatchDetail({
    required this.fieldName,
    required this.inputValue,
    required this.recordValue,
    required this.quality,
    required this.similarity,
    required this.explanation,
  });

  final String fieldName;
  final String inputValue;
  final String recordValue;
  final FieldMatchQuality quality;

  /// Normalized similarity in `[0.0, 1.0]`.
  final double similarity;
  final String explanation;
}

/// Candidate alert record evaluated against a [MedicineVerificationQuery].
class AlertMatchCandidate {
  const AlertMatchCandidate({
    required this.record,
    required this.batchDetail,
    required this.medicineDetail,
    required this.manufacturerDetail,
    required this.expiryDetail,
    required this.overallScore,
    required this.isFuzzyOrOcrOnly,
    required this.summaryReason,
  });

  final MedicineAlertRecord record;
  final FieldMatchDetail batchDetail;
  final FieldMatchDetail medicineDetail;
  final FieldMatchDetail manufacturerDetail;
  final FieldMatchDetail expiryDetail;

  /// Ranking score in `[0.0, 1.0]`. Used for ordering candidates — never
  /// alone enough to trigger [VerificationStatus.match].
  final double overallScore;

  /// `true` when batch matched only via fuzzy similarity or OCR look-alike mapping.
  final bool isFuzzyOrOcrOnly;
  final String summaryReason;

  List<FieldMatchDetail> get fieldDetails => [
        batchDetail,
        medicineDetail,
        manufacturerDetail,
        expiryDetail,
      ];
}

/// Metadata summarizing the local alert database state, coverage, and freshness.
class AlertDatasetInfo {
  const AlertDatasetInfo({
    required this.version,
    required this.sourceLabel,
    required this.recordCount,
    required this.isOfficial,
    this.officialRecordCount = 0,
    this.sampleRecordCount = 0,
    this.nsqCount = 0,
    this.spuriousCount = 0,
    this.incompleteCount = 0,
    this.coverageMonths = const [],
    this.importedAt,
    this.lastAttemptedAt,
    this.lastUpdateStatus = 'none',
    this.lastUpdateError,
    this.isOutdated = false,
    this.notes,
  });

  final String version;
  final String sourceLabel;
  final int recordCount;
  final int officialRecordCount;
  final int sampleRecordCount;
  final int nsqCount;
  final int spuriousCount;
  final int incompleteCount;
  final List<String> coverageMonths;
  final bool isOfficial;
  final DateTime? importedAt;
  final DateTime? lastAttemptedAt;
  final String lastUpdateStatus;
  final String? lastUpdateError;
  final bool isOutdated;
  final String? notes;

  /// True whenever the local database contains zero verified official records.
  bool get isIncomplete => officialRecordCount == 0;

  String get coveragePeriodLabel {
    if (coverageMonths.isEmpty) return 'No coverage period recorded';
    final sorted = [...coverageMonths]..sort();
    if (sorted.length == 1) return _formatMonth(sorted.first);
    return '${_formatMonth(sorted.first)} – ${_formatMonth(sorted.last)}';
  }

  static String _formatMonth(String ym) {
    const names = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final m = RegExp(r'^(20\d{2})-(0[1-9]|1[0-2])$').firstMatch(ym);
    if (m == null) return ym;
    final monthIndex = int.parse(m.group(2)!) - 1;
    return '${names[monthIndex]} ${m.group(1)}';
  }
}

/// Complete verification outcome rendered by [VerificationResultScreen].
class MedicineVerificationResult {
  const MedicineVerificationResult({
    required this.status,
    required this.query,
    required this.explanation,
    required this.nextSteps,
    required this.datasetVersion,
    required this.totalRecordsChecked,
    required this.isSampleDataset,
    required this.checkedAt,
    this.primaryCandidate,
    this.otherCandidates = const [],
    this.isOffline = true,
  });

  final VerificationStatus status;
  final MedicineVerificationQuery query;
  final AlertMatchCandidate? primaryCandidate;
  final List<AlertMatchCandidate> otherCandidates;
  final String explanation;
  final List<String> nextSteps;
  final String datasetVersion;
  final int totalRecordsChecked;
  final bool isSampleDataset;
  final DateTime checkedAt;
  final bool isOffline;

  bool get hasPotentialMatch => primaryCandidate != null;
}
