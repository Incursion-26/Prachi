import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/app_database.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../shopkeeper/data/shopkeeper_sample_data.dart';
import '../domain/batch_verification_engine.dart';
import '../domain/verification_models.dart';
import 'alert_data_importer.dart';
import 'alert_update_service.dart';
import 'cdsco_pdf_alert_parser.dart';

/// Summary returned after committing a CSV or JSON alert import into SQLite.
class AlertImportCommitReport {
  const AlertImportCommitReport({
    required this.version,
    required this.insertedCount,
    required this.updatedCount,
    required this.duplicateCount,
    required this.skippedInvalidCount,
    required this.errors,
    required this.warnings,
    required this.isOfficial,
    this.totalDetected = 0,
    this.needsReviewCount = 0,
    this.sourceDocument = '',
    this.sourceOrganisation = '',
    this.sourceUrl,
    this.reportingMonth = '',
    this.publicationDate = '',
  });

  final String version;
  final int insertedCount;
  final int updatedCount;
  final int duplicateCount;
  final int skippedInvalidCount;
  final List<String> errors;
  final List<String> warnings;
  final bool isOfficial;
  final int totalDetected;
  final int needsReviewCount;
  final String sourceDocument;
  final String sourceOrganisation;
  final String? sourceUrl;
  final String reportingMonth;
  final String publicationDate;
}

/// Repository managing offline SQLite storage, CSV/JSON imports, coverage
/// tracking, and atomic transactional updates for medicine alert records.
class AlertDatabaseRepository {
  AlertDatabaseRepository({
    required AppDatabase database,
    this._importer = const AlertDataImporter(),
    DateTime Function()? clock,
  })  : _db = database,
        _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final AlertDataImporter _importer;
  final DateTime Function() _clock;

  static const String sampleDatasetVersion =
      'sample-${ShopkeeperSampleData.latestAlertListVersion}';
  static const String sampleSourceLabel =
      'MediGuard bundled sample data (NOT official CDSCO alert list)';
  static const int outdatedThresholdDays = 45;

  bool _seedChecked = false;

  /// Seeds the existing 4 prototype rows from [ShopkeeperSampleData] once if
  /// the SQLite alert table is completely empty.
  ///
  /// Every seeded row is explicitly flagged `isSampleData: true` so the UI
  /// clearly distinguishes prototype entries from official CDSCO records.
  Future<void> ensureInitialized() async {
    if (_seedChecked) return;
    final existingCount = await _db.countMedicineAlerts();
    if (existingCount == 0) {
      final companions = ShopkeeperSampleData.governmentAlertRows.map((row) {
        final normMed =
            BatchVerificationEngine.normalizeMedicineName(row.medicine);
        final normBatch =
            BatchVerificationEngine.normalizeIdentifier(row.batch);
        final key = 'SAMPLE|$normBatch|${MedicineAlertRecord.normalizeKeyPart(normMed)}';
        return MedicineAlertsCompanion.insert(
          alertKey: key,
          medicineName: row.medicine,
          normalizedMedicineName: Value(normMed),
          manufacturer: const Value(''),
          normalizedManufacturer: const Value(''),
          batchNumber: row.batch.toUpperCase(),
          normalizedBatchNumber: Value(normBatch),
          expiryDate: const Value(null),
          alertType: 'NSQ (Sample)',
          alertDate: ShopkeeperSampleData.latestAlertListVersion,
          datasetMonth: const Value(ShopkeeperSampleData.latestAlertListVersion),
          sourceDocument: sampleSourceLabel,
          sourceDocumentUrl: const Value(null),
          sourceOrganisation: const Value('MediGuard Sample (NOT Official)'),
          state: const Value(null),
          additionalInfo: Value(
            'Sample failure reason: ${row.reason}. Bundled for testing only — NOT an official CDSCO publication.',
          ),
          allergyFlag: Value(row.allergyFlag),
          datasetVersion: sampleDatasetVersion,
          recordStatus: const Value('sample'),
          isSampleData: const Value(true),
        );
      }).toList();

      await _db.importAlertDatasetAtomic(
        version: sampleDatasetVersion,
        sourceLabel: sampleSourceLabel,
        datasetMonth: ShopkeeperSampleData.latestAlertListVersion,
        records: companions,
        isOfficial: false,
        notes:
            'Prototype records migrated from existing sample list. Import an official monthly CDSCO alert bundle (CSV or JSON) to replace or supplement them.',
      );
    }
    _seedChecked = true;
  }

  Future<List<MedicineAlertRecord>> getAllAlerts() async {
    await ensureInitialized();
    final rows = await _db.getAllMedicineAlerts();
    return rows.map(_mapRow).toList();
  }

  /// Returns canonical keys currently stored in SQLite for duplicate detection.
  Future<Set<String>> getExistingAlertKeys() async {
    await ensureInitialized();
    final rows = await _db.getAllMedicineAlerts();
    return rows.map((r) => r.alertKey).toSet();
  }

  /// Offline search & filtering across medicine name, manufacturer, batch
  /// number, alert category, state, and reporting month.
  Future<List<MedicineAlertRecord>> searchAlerts({
    String query = '',
    String? categoryFilter,
    String? monthFilter,
  }) async {
    final rows = await getAllAlerts();
    final q = query.trim().toLowerCase();
    final cat = (categoryFilter ?? '').trim().toLowerCase();
    final month = (monthFilter ?? '').trim();

    return rows.where((row) {
      if (month.isNotEmpty && row.datasetMonth != month) {
        return false;
      }
      if (cat.isNotEmpty && cat != 'all') {
        final matchesCat = switch (cat) {
          'nsq' => !row.isSampleData &&
              row.recordStatus != 'incomplete_review' &&
              row.alertType.toUpperCase().contains('NSQ'),
          'spurious' => !row.isSampleData &&
              row.recordStatus != 'incomplete_review' &&
              row.alertType.toUpperCase().contains('SPURIOUS'),
          'incomplete' => row.recordStatus == 'incomplete_review',
          'sample' => row.isSampleData,
          _ => row.alertType.toLowerCase().contains(cat),
        };
        if (!matchesCat) return false;
      }
      if (q.isEmpty) return true;
      return row.medicineName.toLowerCase().contains(q) ||
          row.manufacturer.toLowerCase().contains(q) ||
          row.batchNumber.toLowerCase().contains(q) ||
          row.alertType.toLowerCase().contains(q) ||
          (row.state ?? '').toLowerCase().contains(q);
    }).toList();
  }

  Future<List<AlertDatabaseUpdate>> getUpdateHistory() async {
    await ensureInitialized();
    return _db.getAllAlertDatabaseUpdates();
  }

  Future<bool> hasSuccessfulVersion(String version) async {
    final row = await _db.findAlertUpdateByVersion(version.trim());
    return row != null && row.status == 'success';
  }

  Future<AlertDatasetInfo> getDatasetInfo() async {
    await ensureInitialized();
    final rows = await _db.getAllMedicineAlerts();
    final latestSuccess = await _db.getLatestSuccessfulAlertUpdate();
    final latestAttempt = await _db.getLatestAlertUpdateAttempt();

    final sampleCount = rows.where((r) => r.isSampleData).length;
    final incompleteCount = rows
        .where((r) => !r.isSampleData && r.recordStatus == 'incomplete_review')
        .length;
    final officialCount = rows
        .where((r) => !r.isSampleData && r.recordStatus != 'incomplete_review')
        .length;
    final nsqCount = rows
        .where((r) =>
            !r.isSampleData &&
            r.recordStatus != 'incomplete_review' &&
            r.alertType.toUpperCase().contains('NSQ'))
        .length;
    final spuriousCount = rows
        .where((r) =>
            !r.isSampleData &&
            r.recordStatus != 'incomplete_review' &&
            r.alertType.toUpperCase().contains('SPURIOUS'))
        .length;
    final coverageMonths = rows
        .map((r) => r.datasetMonth.isNotEmpty
            ? r.datasetMonth
            : MedicineAlertRecord.extractYearMonth(r.alertDate))
        .where((m) => m.isNotEmpty)
        .toSet()
        .toList()
      ..sort();

    final isOfficialDataset =
        officialCount > 0 && (latestSuccess?.isOfficial ?? false);
    final importedAt = latestSuccess?.importedAt;
    final isOutdated = officialCount == 0 ||
        importedAt == null ||
        _clock().difference(importedAt).inDays > outdatedThresholdDays;

    return AlertDatasetInfo(
      version: latestSuccess?.version ??
          (sampleCount > 0 ? sampleDatasetVersion : 'none'),
      sourceLabel: latestSuccess?.sourceLabel ?? sampleSourceLabel,
      recordCount: rows.length,
      officialRecordCount: officialCount,
      sampleRecordCount: sampleCount,
      nsqCount: nsqCount,
      spuriousCount: spuriousCount,
      incompleteCount: incompleteCount,
      coverageMonths: coverageMonths,
      isOfficial: isOfficialDataset,
      importedAt: importedAt,
      lastAttemptedAt: latestAttempt?.importedAt,
      lastUpdateStatus: latestAttempt?.status ?? 'none',
      lastUpdateError:
          latestAttempt != null && latestAttempt.status != 'success'
              ? latestAttempt.notes
              : null,
      isOutdated: isOutdated,
      notes: latestSuccess?.notes,
    );
  }

  /// Validates and atomically imports a structured monthly JSON alert bundle.
  ///
  /// Existing valid records are preserved if parsing fails, if zero valid
  /// records are present, or if SQLite throws inside the transaction.
  Future<AlertImportCommitReport> importMonthlyJsonBundleReport(
    String rawJson, {
    bool replaceSampleData = false,
    String? sourceUrlOverride,
    String? checksumSha256,
  }) async {
    final parsed = _importer.parseJsonBundle(rawJson);
    return _commitParsedImport(
      parsed,
      replaceSampleData: replaceSampleData,
      sourceUrlOverride: sourceUrlOverride,
      checksumSha256: checksumSha256,
    );
  }

  /// Backward-compatible helper returning total valid records committed.
  Future<int> importMonthlyJsonBundle(
    String rawJson, {
    bool replaceSampleData = false,
  }) async {
    final report = await importMonthlyJsonBundleReport(
      rawJson,
      replaceSampleData: replaceSampleData,
    );
    return report.insertedCount + report.updatedCount;
  }

  /// Validates and atomically imports a CSV dataset of medicine alerts.
  Future<AlertImportCommitReport> importCsvDatasetReport({
    required String rawCsv,
    required String version,
    required String sourceLabel,
    required String sourceOrganisation,
    String? datasetMonth,
    String? sourceUrl,
    bool isOfficial = false,
    bool replaceSampleData = false,
    String? checksumSha256,
    String? notes,
  }) async {
    final parsed = _importer.parseCsvDataset(
      rawCsv: rawCsv,
      version: version,
      sourceLabel: sourceLabel,
      sourceOrganisation: sourceOrganisation,
      datasetMonth: datasetMonth,
      sourceUrl: sourceUrl,
      isOfficial: isOfficial,
      notes: notes,
    );
    return _commitParsedImport(
      parsed,
      replaceSampleData: replaceSampleData,
      sourceUrlOverride: sourceUrl,
      checksumSha256: checksumSha256,
    );
  }

  Future<AlertImportCommitReport> _commitParsedImport(
    AlertImportParseResult parsed, {
    required bool replaceSampleData,
    String? sourceUrlOverride,
    String? checksumSha256,
  }) async {
    if (!parsed.hasValidRecords) {
      final errorSummary = parsed.errors.isEmpty
          ? 'No valid alert records found in imported dataset.'
          : 'Import rejected — 0 valid records. First error: ${parsed.errors.first}';
      await _db.recordFailedUpdateAttempt(
        version: parsed.version,
        sourceLabel: parsed.sourceLabel,
        sourceUrl: sourceUrlOverride ?? parsed.sourceUrl,
        reason: errorSummary,
        status: 'failed',
      );
      throw FormatException(errorSummary);
    }

    try {
      final counts = await _db.importAlertDatasetAtomic(
        version: parsed.version,
        sourceLabel: parsed.sourceLabel,
        sourceUrl: sourceUrlOverride ?? parsed.sourceUrl,
        datasetMonth: parsed.datasetMonth.isEmpty ? null : parsed.datasetMonth,
        checksumSha256: checksumSha256,
        records: parsed.records,
        isOfficial: parsed.isOfficial,
        replaceSampleData: replaceSampleData && parsed.records.isNotEmpty,
        duplicateCount: parsed.duplicateCount,
        skippedCount: parsed.skippedInvalidCount,
        notes: parsed.notes,
      );
      _seedChecked = true;

      return AlertImportCommitReport(
        version: parsed.version,
        insertedCount: counts.inserted,
        updatedCount: counts.updated,
        duplicateCount: parsed.duplicateCount,
        skippedInvalidCount: parsed.skippedInvalidCount,
        errors: parsed.errors,
        warnings: parsed.warnings,
        isOfficial: parsed.isOfficial,
      );
    } catch (e) {
      await _db.recordFailedUpdateAttempt(
        version: parsed.version,
        sourceLabel: parsed.sourceLabel,
        sourceUrl: sourceUrlOverride ?? parsed.sourceUrl,
        reason: 'Database transaction rolled back: $e',
        status: 'rolled_back',
      );
      rethrow;
    }
  }

  /// Atomically commits reviewed records parsed from a local government PDF.
  ///
  /// Preserves all existing records across previous months by default
  /// ([replaceSampleData] defaults to `false`). Missing batch numbers are
  /// never invented — incomplete rows are saved with `recordStatus` set to
  /// `incomplete_review`.
  Future<AlertImportCommitReport> commitPdfImportRecords({
    required List<ParsedPdfAlertRow> records,
    required String fileName,
    required String checksumSha256,
    required String reportingMonth,
    required String publicationDate,
    required String sourceOrganisation,
    required String sourceLabel,
    required String defaultCategory,
    required bool isOfficial,
    int duplicateCount = 0,
    int failedCount = 0,
    int totalDetected = 0,
    int needsReviewCount = 0,
    String? sourceUrl,
    String? notes,
    bool replaceSampleData = false,
  }) async {
    await ensureInitialized();

    final existingKeys = await getExistingAlertKeys();
    final seenInBatch = <String>{};
    final companions = <MedicineAlertsCompanion>[];
    final warnings = <String>[];
    final errors = <String>[];
    var totalDuplicates = duplicateCount;
    var skippedEmpty = 0;

    final cleanMonth = reportingMonth.trim();
    final cleanPubDate = publicationDate.trim().isNotEmpty
        ? publicationDate.trim()
        : cleanMonth;
    final cleanOrg = sourceOrganisation.trim().isNotEmpty
        ? sourceOrganisation.trim()
        : (isOfficial ? 'CDSCO' : 'Unverified local PDF');
    final cleanSourceDoc = sourceLabel.trim().isNotEmpty
        ? sourceLabel.trim()
        : fileName;
    final shortHash =
        checksumSha256.length >= 8 ? checksumSha256.substring(0, 8) : checksumSha256;
    final versionTag = cleanMonth.isNotEmpty
        ? 'pdf-$cleanMonth-$shortHash'
        : 'pdf-$shortHash';

    for (final row in records) {
      final med = row.medicineName.replaceAll(RegExp(r'\s+'), ' ').trim();
      final mfg = row.manufacturer.replaceAll(RegExp(r'\s+'), ' ').trim();
      final batch = row.batchNumber.trim().toUpperCase();
      final category = row.alertCategory.trim().isNotEmpty
          ? row.alertCategory.trim()
          : defaultCategory;
      final rowMonth =
          cleanMonth.isNotEmpty ? cleanMonth : row.reportingMonth.trim();
      final rowPubDate =
          cleanPubDate.isNotEmpty ? cleanPubDate : row.publicationDate.trim();

      if (med.isEmpty && batch.isEmpty) {
        skippedEmpty++;
        errors.add(
          'Skipped page ${row.pageNumber} row with neither medicine name nor batch number.',
        );
        continue;
      }

      final hasCompleteBatchAndMed = med.isNotEmpty && batch.length >= 2;
      final normMed =
          med.isEmpty ? '' : BatchVerificationEngine.normalizeMedicineName(med);
      final normMfg =
          mfg.isEmpty ? '' : BatchVerificationEngine.normalizeManufacturer(mfg);
      final normBatch =
          batch.isEmpty ? '' : BatchVerificationEngine.normalizeIdentifier(batch);

      final String key;
      if (hasCompleteBatchAndMed) {
        key =
            '$normBatch|${MedicineAlertRecord.normalizeKeyPart(normMed)}|${MedicineAlertRecord.normalizeKeyPart(normMfg)}|${MedicineAlertRecord.normalizeKeyPart(category)}|$rowMonth';
      } else {
        final rawDigest = sha256
            .convert(utf8.encode('${row.pageNumber}|$med|$mfg|$batch|${row.rawText}'))
            .toString()
            .substring(0, 12);
        key = 'INCOMPLETE|$rawDigest|$rowMonth';
      }

      if (!seenInBatch.add(key) || existingKeys.contains(key)) {
        totalDuplicates++;
        continue;
      }

      final batchIssue = CdscoPdfAlertParser.validateBatchNumber(batch);
      final hasIssues = !hasCompleteBatchAndMed ||
          batchIssue != null ||
          row.issues.any((i) => i.startsWith('Unrecognized'));
      final recordStatus = !isOfficial
          ? 'sample'
          : (hasIssues ? 'incomplete_review' : 'official');

      final issueNote = row.issues.isNotEmpty
          ? 'Review notes: ${row.issues.join('; ')}'
          : '';
      final infoParts = <String>[
        if (row.additionalInfo.trim().isNotEmpty) row.additionalInfo.trim(),
        if (issueNote.isNotEmpty) issueNote,
        'Imported from PDF: $fileName (p.${row.pageNumber})',
      ];

      if (recordStatus == 'incomplete_review') {
        warnings.add(
          'Page ${row.pageNumber} "${med.isEmpty ? '(unnamed)' : med}" saved as incomplete/review.',
        );
      }

      companions.add(
        MedicineAlertsCompanion.insert(
          alertKey: key,
          medicineName: med.isEmpty ? '(Medicine name missing)' : med,
          normalizedMedicineName: Value(normMed),
          manufacturer: Value(mfg),
          normalizedManufacturer: Value(normMfg),
          batchNumber: batch,
          normalizedBatchNumber: Value(normBatch),
          mfgDate: Value(row.mfgDate.trim().isEmpty ? null : row.mfgDate.trim()),
          expiryDate:
              Value(row.expiryDate.trim().isEmpty ? null : row.expiryDate.trim()),
          alertType: category,
          recordStatus: Value(recordStatus),
          alertDate: rowPubDate.isNotEmpty ? rowPubDate : 'Unspecified',
          datasetMonth: Value(rowMonth),
          sourceDocument: cleanSourceDoc,
          sourceDocumentUrl: Value(
            (sourceUrl ?? '').trim().isEmpty ? null : sourceUrl!.trim(),
          ),
          sourceOrganisation: Value(cleanOrg),
          state: Value(row.state.trim().isEmpty ? null : row.state.trim()),
          additionalInfo: Value(infoParts.join(' · ')),
          allergyFlag: const Value('None'),
          datasetVersion: versionTag,
          isSampleData: Value(!isOfficial),
          updatedAt: Value(_clock()),
        ),
      );
    }

    if (companions.isEmpty) {
      if (totalDuplicates > 0) {
        return AlertImportCommitReport(
          version: versionTag,
          insertedCount: 0,
          updatedCount: 0,
          duplicateCount: totalDuplicates,
          skippedInvalidCount: failedCount + skippedEmpty,
          errors: errors,
          warnings: [
            ...warnings,
            'All detected records already exist in the local database.',
          ],
          isOfficial: isOfficial,
          totalDetected: totalDetected,
          needsReviewCount: needsReviewCount,
          sourceDocument: cleanSourceDoc,
          sourceOrganisation: cleanOrg,
          sourceUrl: sourceUrl,
          reportingMonth: cleanMonth,
          publicationDate: cleanPubDate,
        );
      }
      final reason =
          'No importable records found in PDF "$fileName". Existing offline records were preserved.';
      await _db.recordFailedUpdateAttempt(
        version: versionTag,
        sourceLabel: cleanSourceDoc,
        sourceUrl: sourceUrl,
        reason: reason,
        status: 'failed',
      );
      throw FormatException(reason);
    }

    try {
      final counts = await _db.importAlertDatasetAtomic(
        version: versionTag,
        sourceLabel: cleanSourceDoc,
        sourceUrl: sourceUrl,
        datasetMonth: cleanMonth.isEmpty ? null : cleanMonth,
        checksumSha256: checksumSha256,
        records: companions,
        isOfficial: isOfficial,
        replaceSampleData: replaceSampleData,
        duplicateCount: totalDuplicates,
        skippedCount: failedCount + skippedEmpty,
        notes: notes ?? 'Imported locally from PDF "$fileName".',
      );
      _seedChecked = true;

      return AlertImportCommitReport(
        version: versionTag,
        insertedCount: counts.inserted,
        updatedCount: counts.updated,
        duplicateCount: totalDuplicates,
        skippedInvalidCount: failedCount + skippedEmpty,
        errors: errors,
        warnings: warnings,
        isOfficial: isOfficial,
        totalDetected: totalDetected,
        needsReviewCount: needsReviewCount,
        sourceDocument: cleanSourceDoc,
        sourceOrganisation: cleanOrg,
        sourceUrl: sourceUrl,
        reportingMonth: cleanMonth,
        publicationDate: cleanPubDate,
      );
    } catch (e) {
      await _db.recordFailedUpdateAttempt(
        version: versionTag,
        sourceLabel: cleanSourceDoc,
        sourceUrl: sourceUrl,
        reason: 'PDF database transaction rolled back: $e',
        status: 'rolled_back',
      );
      rethrow;
    }
  }

  Future<void> recordUpdateFailure({
    required String version,
    required String sourceLabel,
    required String reason,
    String? sourceUrl,
  }) {
    return _db.recordFailedUpdateAttempt(
      version: version,
      sourceLabel: sourceLabel,
      sourceUrl: sourceUrl,
      reason: reason,
    );
  }

  MedicineAlertRecord _mapRow(MedicineAlert row) {
    return MedicineAlertRecord(
      alertKey: row.alertKey,
      medicineName: row.medicineName,
      normalizedMedicineName: row.normalizedMedicineName,
      manufacturer: row.manufacturer,
      normalizedManufacturer: row.normalizedManufacturer,
      batchNumber: row.batchNumber,
      normalizedBatchNumber: row.normalizedBatchNumber,
      mfgDate: row.mfgDate,
      expiryDate: row.expiryDate,
      alertType: row.alertType,
      recordStatus: row.recordStatus,
      alertDate: row.alertDate,
      datasetMonth: row.datasetMonth,
      sourceDocument: row.sourceDocument,
      sourceDocumentUrl: row.sourceDocumentUrl,
      sourceOrganisation: row.sourceOrganisation,
      state: row.state,
      additionalInfo: row.additionalInfo,
      allergyFlag: row.allergyFlag,
      datasetVersion: row.datasetVersion,
      isSampleData: row.isSampleData,
    );
  }
}

/// High-level offline verification service combining SQLite storage with
/// [BatchVerificationEngine].
class BatchVerificationService {
  const BatchVerificationService({
    required this._repository,
    this._engine = const BatchVerificationEngine(),
  });

  final AlertDatabaseRepository _repository;
  final BatchVerificationEngine _engine;

  Future<MedicineVerificationResult> verifyOffline(
    MedicineVerificationQuery query,
  ) async {
    final records = await _repository.getAllAlerts();
    final datasetInfo = await _repository.getDatasetInfo();
    final isSampleOnly =
        records.isNotEmpty && records.every((r) => r.isSampleData);

    return _engine.verify(
      query: query,
      records: records,
      datasetVersion: datasetInfo.version,
      isSampleDataset: isSampleOnly || !datasetInfo.isOfficial,
    );
  }
}

final alertDatabaseRepositoryProvider = Provider<AlertDatabaseRepository>((ref) {
  return AlertDatabaseRepository(database: ref.watch(appDatabaseProvider));
});

final batchVerificationEngineProvider = Provider<BatchVerificationEngine>((ref) {
  return const BatchVerificationEngine();
});

final batchVerificationServiceProvider = Provider<BatchVerificationService>((ref) {
  return BatchVerificationService(
    repository: ref.watch(alertDatabaseRepositoryProvider),
    engine: ref.watch(batchVerificationEngineProvider),
  );
});

final alertUpdateServiceProvider = Provider<AlertUpdateService>((ref) {
  return AlertUpdateService(
    repository: ref.watch(alertDatabaseRepositoryProvider),
  );
});

final medicineAlertsProvider = FutureProvider<List<MedicineAlertRecord>>((ref) {
  return ref.watch(alertDatabaseRepositoryProvider).getAllAlerts();
});

final alertDatasetInfoProvider = FutureProvider<AlertDatasetInfo>((ref) {
  return ref.watch(alertDatabaseRepositoryProvider).getDatasetInfo();
});

final networkConnectivityProvider = FutureProvider<bool>((ref) {
  return ref.watch(alertUpdateServiceProvider).hasInternetConnectivity();
});
