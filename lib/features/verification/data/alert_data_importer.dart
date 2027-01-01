import 'dart:convert';

import 'package:drift/drift.dart';

import '../../auth/data/app_database.dart';
import '../domain/batch_verification_engine.dart';
import '../domain/verification_models.dart';

/// Structured validation & normalization report produced by [AlertDataImporter].
class AlertImportParseResult {
  const AlertImportParseResult({
    required this.version,
    required this.sourceLabel,
    required this.sourceOrganisation,
    required this.datasetMonth,
    required this.isOfficial,
    required this.records,
    required this.duplicateCount,
    required this.skippedInvalidCount,
    required this.errors,
    required this.warnings,
    this.sourceUrl,
    this.notes,
  });

  final String version;
  final String sourceLabel;
  final String sourceOrganisation;
  final String datasetMonth;
  final bool isOfficial;
  final List<MedicineAlertsCompanion> records;
  final int duplicateCount;
  final int skippedInvalidCount;
  final List<String> errors;
  final List<String> warnings;
  final String? sourceUrl;
  final String? notes;

  bool get hasValidRecords => records.isNotEmpty;
}

/// Validates, normalizes, and deduplicates CSV and JSON alert datasets before
/// committing them to SQLite.
///
/// Security rules:
/// - Rejects non-HTTPS source URLs (`http://`, `file://`, etc.).
/// - Rejects `isOfficial: true` bundles missing a valid `sourceOrganisation`.
/// - Preserves original raw medicine/manufacturer/source text while computing
///   normalized keys for deduplication and matching.
class AlertDataImporter {
  const AlertDataImporter();

  /// Parses and validates a monthly JSON alert bundle.
  ///
  /// Expected top-level structure:
  /// ```json
  /// {
  ///   "version": "cdsco-2026-12",
  ///   "sourceLabel": "CDSCO NSQ & Spurious Alert List (Dec 2026)",
  ///   "sourceOrganisation": "CDSCO",
  ///   "sourceUrl": "https://cdsco.gov.in/...",
  ///   "datasetMonth": "2026-12",
  ///   "isOfficial": true,
  ///   "notes": "Optional notes",
  ///   "alerts": [ ... ]
  /// }
  /// ```
  AlertImportParseResult parseJsonBundle(String rawJson) {
    final cleaned = rawJson.replaceFirst('\uFEFF', '').trim();
    if (cleaned.isEmpty) {
      throw const FormatException('JSON alert bundle is empty.');
    }

    final decoded = jsonDecode(cleaned);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Alert bundle JSON must be an object.');
    }

    final version = _readRequiredString(decoded, 'version');
    final sourceLabel = _readRequiredString(decoded, 'sourceLabel');
    final alertsRaw = decoded['alerts'];
    if (alertsRaw is! List) {
      throw const FormatException('Alert bundle missing "alerts" array.');
    }

    final isOfficial = decoded['isOfficial'] == true;
    final sourceOrg = _readOptionalString(
      decoded,
      ['sourceOrganisation', 'sourceOrganization'],
      fallback: isOfficial ? '' : 'Sample / Unverified',
    );
    if (isOfficial && sourceOrg.isEmpty) {
      throw const FormatException(
        'Official alert bundle must specify "sourceOrganisation".',
      );
    }

    final rawBundleUrl = _readOptionalString(decoded, ['sourceUrl', 'sourceDocumentUrl']);
    final validatedBundleUrl = rawBundleUrl.isEmpty
        ? null
        : _validateHttpsUrl(rawBundleUrl, fieldName: 'sourceUrl');

    final defaultMonth = _readOptionalString(decoded, ['datasetMonth']);
    if (defaultMonth.isNotEmpty && !_isValidYearMonth(defaultMonth)) {
      throw FormatException(
        'Invalid "datasetMonth" format "$defaultMonth". Expected YYYY-MM.',
      );
    }

    final notes = _readOptionalString(decoded, ['notes']);

    final errors = <String>[];
    final warnings = <String>[];
    final seenKeys = <String>{};
    final validCompanions = <MedicineAlertsCompanion>[];
    var duplicateCount = 0;
    var skippedInvalidCount = 0;

    for (var i = 0; i < alertsRaw.length; i++) {
      final rowNumber = i + 1;
      final entry = alertsRaw[i];
      if (entry is! Map<String, dynamic>) {
        skippedInvalidCount++;
        errors.add('JSON item #$rowNumber is not an object.');
        continue;
      }

      try {
        final mapped = _validateAndBuildCompanion(
          medicineName: _readOptionalString(
            entry,
            ['medicineName', 'productName', 'drugName'],
          ),
          manufacturer: _readOptionalString(
            entry,
            ['manufacturer', 'manufacturerName'],
          ),
          batchNumber: _readOptionalString(
            entry,
            ['batchNumber', 'batchNo', 'batch'],
          ),
          expiryDate: _readOptionalString(entry, ['expiryDate', 'expDate']),
          alertCategory: _readOptionalString(
            entry,
            ['alertCategory', 'alertType', 'category'],
          ),
          alertDate: _readOptionalString(
            entry,
            ['alertDate', 'publicationDate', 'date'],
          ),
          datasetMonth: _readOptionalString(
            entry,
            ['datasetMonth'],
            fallback: defaultMonth,
          ),
          sourceDocument: _readOptionalString(
            entry,
            ['sourceDocument'],
            fallback: sourceLabel,
          ),
          sourceDocumentUrl: _readOptionalString(
            entry,
            ['sourceDocumentUrl', 'sourceUrl'],
            fallback: validatedBundleUrl ?? '',
          ),
          sourceOrganisation: _readOptionalString(
            entry,
            ['sourceOrganisation', 'sourceOrganization'],
            fallback: sourceOrg,
          ),
          state: _readOptionalString(entry, ['state']),
          additionalInfo: _readOptionalString(
            entry,
            ['additionalInfo', 'remarks', 'reason'],
          ),
          allergyFlag: _readOptionalString(entry, ['allergyFlag'], fallback: 'None'),
          explicitAlertKey: _readOptionalString(entry, ['alertKey']),
          datasetVersion: version,
          isSampleData: !isOfficial,
          warnings: warnings,
          rowLabel: 'JSON item #$rowNumber',
        );

        if (!seenKeys.add(mapped.alertKey.value)) {
          duplicateCount++;
          warnings.add('Skipped duplicate record at JSON item #$rowNumber.');
          continue;
        }
        validCompanions.add(mapped);
      } on FormatException catch (e) {
        skippedInvalidCount++;
        errors.add('JSON item #$rowNumber skipped: ${e.message}');
      }
    }

    return AlertImportParseResult(
      version: version,
      sourceLabel: sourceLabel,
      sourceOrganisation: sourceOrg.isEmpty ? 'Unknown' : sourceOrg,
      datasetMonth: defaultMonth.isNotEmpty
          ? defaultMonth
          : _inferMonthFromCompanions(validCompanions),
      isOfficial: isOfficial,
      records: validCompanions,
      duplicateCount: duplicateCount,
      skippedInvalidCount: skippedInvalidCount,
      errors: errors,
      warnings: warnings,
      sourceUrl: validatedBundleUrl,
      notes: notes.isEmpty ? null : notes,
    );
  }

  /// Parses and validates an RFC-4180 CSV dataset of medicine alerts.
  ///
  /// Flexible header aliases support CDSCO-style spreadsheets exported to CSV.
  AlertImportParseResult parseCsvDataset({
    required String rawCsv,
    required String version,
    required String sourceLabel,
    required String sourceOrganisation,
    String? datasetMonth,
    String? sourceUrl,
    bool isOfficial = false,
    String? notes,
  }) {
    final trimmedVersion = version.trim();
    final trimmedLabel = sourceLabel.trim();
    final trimmedOrg = sourceOrganisation.trim();

    if (trimmedVersion.isEmpty) {
      throw const FormatException('CSV import requires a non-empty version.');
    }
    if (trimmedLabel.isEmpty) {
      throw const FormatException('CSV import requires a non-empty sourceLabel.');
    }
    if (isOfficial && trimmedOrg.isEmpty) {
      throw const FormatException(
        'Official CSV import requires a valid sourceOrganisation.',
      );
    }

    final validatedUrl = (sourceUrl != null && sourceUrl.trim().isNotEmpty)
        ? _validateHttpsUrl(sourceUrl.trim(), fieldName: 'sourceUrl')
        : null;

    final defaultMonth = (datasetMonth ?? '').trim();
    if (defaultMonth.isNotEmpty && !_isValidYearMonth(defaultMonth)) {
      throw FormatException(
        'Invalid datasetMonth "$defaultMonth". Expected YYYY-MM.',
      );
    }

    final rows = parseCsvRows(rawCsv);
    if (rows.isEmpty) {
      throw const FormatException('CSV alert dataset is empty.');
    }

    final headers = rows.first.map(_normalizeHeader).toList();
    final hasMedCol = _findColumn(headers, _medicineAliases) != null;
    final hasBatchCol = _findColumn(headers, _batchAliases) != null;
    if (!hasMedCol || !hasBatchCol) {
      throw const FormatException(
        'CSV header must include medicine/product name and batch number columns.',
      );
    }

    final errors = <String>[];
    final warnings = <String>[];
    final seenKeys = <String>{};
    final validCompanions = <MedicineAlertsCompanion>[];
    var duplicateCount = 0;
    var skippedInvalidCount = 0;

    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((cell) => cell.trim().isEmpty)) continue;

      final rowNumber = i + 1;
      String cellFor(List<String> aliases, [String fallback = '']) {
        final idx = _findColumn(headers, aliases);
        if (idx == null || idx >= row.length) return fallback;
        final v = row[idx].trim();
        return v.isEmpty ? fallback : v;
      }

      try {
        final mapped = _validateAndBuildCompanion(
          medicineName: cellFor(_medicineAliases),
          manufacturer: cellFor(_manufacturerAliases),
          batchNumber: cellFor(_batchAliases),
          expiryDate: cellFor(_expiryAliases),
          alertCategory: cellFor(_categoryAliases, 'NSQ'),
          alertDate: cellFor(_dateAliases, defaultMonth),
          datasetMonth: cellFor(_monthAliases, defaultMonth),
          sourceDocument: cellFor(_sourceDocAliases, trimmedLabel),
          sourceDocumentUrl: cellFor(_sourceUrlAliases, validatedUrl ?? ''),
          sourceOrganisation: cellFor(_sourceOrgAliases, trimmedOrg),
          state: cellFor(_stateAliases),
          additionalInfo: cellFor(_infoAliases),
          allergyFlag: cellFor(_allergyAliases, 'None'),
          explicitAlertKey: cellFor(_keyAliases),
          datasetVersion: trimmedVersion,
          isSampleData: !isOfficial,
          warnings: warnings,
          rowLabel: 'CSV row #$rowNumber',
        );

        if (!seenKeys.add(mapped.alertKey.value)) {
          duplicateCount++;
          warnings.add('Skipped duplicate record at CSV row #$rowNumber.');
          continue;
        }
        validCompanions.add(mapped);
      } on FormatException catch (e) {
        skippedInvalidCount++;
        errors.add('CSV row #$rowNumber skipped: ${e.message}');
      }
    }

    return AlertImportParseResult(
      version: trimmedVersion,
      sourceLabel: trimmedLabel,
      sourceOrganisation: trimmedOrg.isEmpty ? 'Unknown' : trimmedOrg,
      datasetMonth: defaultMonth.isNotEmpty
          ? defaultMonth
          : _inferMonthFromCompanions(validCompanions),
      isOfficial: isOfficial,
      records: validCompanions,
      duplicateCount: duplicateCount,
      skippedInvalidCount: skippedInvalidCount,
      errors: errors,
      warnings: warnings,
      sourceUrl: validatedUrl,
      notes: notes,
    );
  }

  /// RFC-4180-compliant CSV parser handling quoted fields, embedded commas,
  /// escaped double quotes (`""`), CRLF/LF newlines, and UTF-8 BOM.
  static List<List<String>> parseCsvRows(String input) {
    final source = input.replaceFirst('\uFEFF', '');
    if (source.trim().isEmpty) return const [];

    final rows = <List<String>>[];
    var currentRow = <String>[];
    final currentCell = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < source.length; i++) {
      final ch = source[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < source.length && source[i + 1] == '"') {
            currentCell.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          currentCell.write(ch);
        }
      } else {
        if (ch == '"') {
          inQuotes = true;
        } else if (ch == ',') {
          currentRow.add(currentCell.toString());
          currentCell.clear();
        } else if (ch == '\r') {
          currentRow.add(currentCell.toString());
          currentCell.clear();
          rows.add(currentRow);
          currentRow = <String>[];
          if (i + 1 < source.length && source[i + 1] == '\n') {
            i++;
          }
        } else if (ch == '\n') {
          currentRow.add(currentCell.toString());
          currentCell.clear();
          rows.add(currentRow);
          currentRow = <String>[];
        } else {
          currentCell.write(ch);
        }
      }
    }

    if (inQuotes) {
      throw const FormatException('Malformed CSV: unclosed quoted field.');
    }

    if (currentCell.isNotEmpty || currentRow.isNotEmpty) {
      currentRow.add(currentCell.toString());
      rows.add(currentRow);
    }

    return rows;
  }

  MedicineAlertsCompanion _validateAndBuildCompanion({
    required String medicineName,
    required String manufacturer,
    required String batchNumber,
    required String expiryDate,
    required String alertCategory,
    required String alertDate,
    required String datasetMonth,
    required String sourceDocument,
    required String sourceDocumentUrl,
    required String sourceOrganisation,
    required String state,
    required String additionalInfo,
    required String allergyFlag,
    required String explicitAlertKey,
    required String datasetVersion,
    required bool isSampleData,
    required List<String> warnings,
    required String rowLabel,
  }) {
    final cleanMed = medicineName.replaceAll(RegExp(r'\s+'), ' ').trim();
    final cleanMfg = manufacturer.replaceAll(RegExp(r'\s+'), ' ').trim();
    final cleanBatch = batchNumber.trim().toUpperCase();

    if (cleanMed.isEmpty) {
      throw const FormatException('Missing medicine/product name.');
    }
    if (cleanBatch.isEmpty || cleanBatch.length < 2) {
      throw const FormatException('Missing or invalid batch number.');
    }

    final cleanCategory = _normalizeAlertCategory(alertCategory);
    if (cleanCategory.isEmpty) {
      throw const FormatException('Missing alert category (NSQ / Spurious).');
    }

    final cleanDate = alertDate.trim();
    if (cleanDate.isEmpty || !_looksLikeValidPublicationDate(cleanDate)) {
      throw FormatException('Missing or invalid alert date "$cleanDate".');
    }

    final cleanMonth = datasetMonth.trim().isNotEmpty
        ? datasetMonth.trim()
        : MedicineAlertRecord.extractYearMonth(cleanDate);
    if (cleanMonth.isNotEmpty && !_isValidYearMonth(cleanMonth)) {
      throw FormatException('Invalid dataset month "$cleanMonth".');
    }

    final cleanSourceDoc = sourceDocument.trim();
    if (cleanSourceDoc.isEmpty) {
      throw const FormatException('Missing source document.');
    }

    String? validatedUrl;
    if (sourceDocumentUrl.trim().isNotEmpty) {
      validatedUrl = _validateHttpsUrl(
        sourceDocumentUrl.trim(),
        fieldName: 'sourceDocumentUrl',
      );
    }

    if (cleanMfg.isEmpty) {
      warnings.add('$rowLabel has no manufacturer name recorded.');
    }

    final normMed = BatchVerificationEngine.normalizeMedicineName(cleanMed);
    final normMfg = cleanMfg.isEmpty
        ? ''
        : BatchVerificationEngine.normalizeManufacturer(cleanMfg);
    final normBatch = BatchVerificationEngine.normalizeIdentifier(cleanBatch);

    final alertKey = explicitAlertKey.trim().isNotEmpty
        ? explicitAlertKey.trim()
        : '$normBatch|${MedicineAlertRecord.normalizeKeyPart(normMed)}|${MedicineAlertRecord.normalizeKeyPart(normMfg)}|${MedicineAlertRecord.normalizeKeyPart(cleanCategory)}|$cleanMonth';

    return MedicineAlertsCompanion.insert(
      alertKey: alertKey,
      medicineName: cleanMed,
      normalizedMedicineName: Value(normMed),
      manufacturer: Value(cleanMfg),
      normalizedManufacturer: Value(normMfg),
      batchNumber: cleanBatch,
      normalizedBatchNumber: Value(normBatch),
      expiryDate: Value(expiryDate.trim().isEmpty ? null : expiryDate.trim()),
      alertType: cleanCategory,
      alertDate: cleanDate,
      datasetMonth: Value(cleanMonth),
      sourceDocument: cleanSourceDoc,
      sourceDocumentUrl: Value(validatedUrl),
      sourceOrganisation: Value(
        sourceOrganisation.trim().isEmpty ? 'Unknown' : sourceOrganisation.trim(),
      ),
      state: Value(state.trim().isEmpty ? null : state.trim()),
      additionalInfo: Value(
        additionalInfo.trim().isEmpty ? null : additionalInfo.trim(),
      ),
      allergyFlag: Value(allergyFlag.trim().isEmpty ? 'None' : allergyFlag.trim()),
      datasetVersion: datasetVersion,
      recordStatus: Value(isSampleData ? 'sample' : 'official'),
      isSampleData: Value(isSampleData),
      updatedAt: Value(DateTime.now()),
    );
  }

  static String _normalizeAlertCategory(String raw) {
    final upper = raw.trim().toUpperCase();
    if (upper.isEmpty) return '';
    if (upper == 'NSQ' || upper.contains('NOT OF STANDARD QUALITY')) {
      return upper.contains('SAMPLE') ? 'NSQ (Sample)' : 'NSQ';
    }
    if (upper.contains('SPURIOUS')) {
      return 'Spurious';
    }
    if (upper.contains('MISBRANDED')) {
      return 'Misbranded';
    }
    if (upper.contains('ADULTERATED')) {
      return 'Adulterated';
    }
    return raw.trim();
  }

  static bool _looksLikeValidPublicationDate(String raw) {
    return RegExp(r'^20\d{2}([/\-.](0[1-9]|1[0-2])([/\-.](0[1-9]|[12]\d|3[01]))?)?$')
            .hasMatch(raw) ||
        RegExp(r'^(0[1-9]|1[0-2])[/\-.]20\d{2}$').hasMatch(raw) ||
        RegExp(r'^(0[1-9]|[12]\d|3[01])[/\-.](0[1-9]|1[0-2])[/\-.]20\d{2}$')
            .hasMatch(raw);
  }

  static bool _isValidYearMonth(String raw) {
    return RegExp(r'^20\d{2}-(0[1-9]|1[0-2])$').hasMatch(raw);
  }

  static String _validateHttpsUrl(String raw, {required String fieldName}) {
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw FormatException('Invalid URL in "$fieldName": "$raw".');
    }
    if (uri.scheme.toLowerCase() != 'https') {
      throw FormatException(
        'Insecure URL rejected in "$fieldName". Only HTTPS is allowed.',
      );
    }
    return uri.toString();
  }

  static String _readRequiredString(Map<String, dynamic> map, String key) {
    final v = map[key];
    if (v is! String || v.trim().isEmpty) {
      throw FormatException('Alert bundle missing required "$key".');
    }
    return v.trim();
  }

  static String _readOptionalString(
    Map<String, dynamic> map,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final k in keys) {
      final v = map[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return fallback;
  }

  static String _inferMonthFromCompanions(List<MedicineAlertsCompanion> list) {
    final months = list
        .map((c) => c.datasetMonth.value)
        .where((m) => m.isNotEmpty)
        .toList()
      ..sort();
    return months.isNotEmpty ? months.last : '';
  }

  static String _normalizeHeader(String raw) {
    return raw.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '');
  }

  static int? _findColumn(List<String> headers, List<String> aliases) {
    for (final alias in aliases) {
      final normalized = _normalizeHeader(alias);
      final idx = headers.indexOf(normalized);
      if (idx != -1) return idx;
    }
    return null;
  }

  static const _medicineAliases = [
    'medicineName',
    'productName',
    'drugName',
    'nameOfDrug',
    'medicine',
    'drug',
  ];
  static const _manufacturerAliases = [
    'manufacturer',
    'manufacturerName',
    'nameOfManufacturer',
    'company',
  ];
  static const _batchAliases = [
    'batchNumber',
    'batchNo',
    'batch',
    'lotNo',
    'lotNumber',
  ];
  static const _expiryAliases = ['expiryDate', 'expDate', 'expiry'];
  static const _categoryAliases = [
    'alertCategory',
    'alertType',
    'category',
    'type',
  ];
  static const _dateAliases = [
    'alertDate',
    'publicationDate',
    'date',
    'publishedDate',
  ];
  static const _monthAliases = ['datasetMonth', 'month', 'alertMonth'];
  static const _sourceDocAliases = ['sourceDocument', 'source', 'document'];
  static const _sourceUrlAliases = [
    'sourceDocumentUrl',
    'sourceUrl',
    'url',
    'documentUrl',
  ];
  static const _sourceOrgAliases = [
    'sourceOrganisation',
    'sourceOrganization',
    'organisation',
    'organization',
  ];
  static const _stateAliases = ['state', 'region'];
  static const _infoAliases = [
    'additionalInfo',
    'remarks',
    'reason',
    'reasonForNsq',
    'failureReason',
  ];
  static const _allergyAliases = ['allergyFlag', 'allergy'];
  static const _keyAliases = ['alertKey', 'id'];
}
