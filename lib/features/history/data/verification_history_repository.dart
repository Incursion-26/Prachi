import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/app_database.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../verification/domain/verification_models.dart';

/// Persists and queries offline verification history entries in SQLite.
class VerificationHistoryRepository {
  const VerificationHistoryRepository({required AppDatabase database})
      : _db = database;

  final AppDatabase _db;

  /// Records a completed [MedicineVerificationResult] into SQLite while
  /// preventing accidental duplicates within a 60-second window.
  Future<int> recordVerificationResult(
    MedicineVerificationResult result, {
    String ocrRawText = '',
    DateTime? alertLastUpdatedAt,
    Duration dedupeWindow = const Duration(seconds: 60),
  }) {
    final record = result.primaryCandidate?.record;
    final medicineName = result.query.medicineName.trim().isNotEmpty
        ? result.query.medicineName.trim()
        : (record?.medicineName ?? '');
    final manufacturer = result.query.manufacturer.trim().isNotEmpty
        ? result.query.manufacturer.trim()
        : (record?.manufacturer ?? '');

    return _db.insertVerificationHistoryIfNotDuplicate(
      batchNumber: result.query.batchNumber,
      medicineName: medicineName,
      manufacturer: manufacturer,
      mfgDate: result.query.mfgDateText,
      expiryDate: result.query.expiryDateText,
      status: result.status.label,
      explanation: result.explanation,
      ocrRawText: ocrRawText,
      alertType: record?.alertType,
      alertDate: record?.alertDate,
      sourceDocument: record?.sourceDocument,
      sourceOrganisation: record?.sourceOrganisation,
      sourceDocumentUrl: record?.sourceDocumentUrl,
      alertDatasetVersion: result.datasetVersion,
      alertLastUpdatedAt: alertLastUpdatedAt,
      isSampleAlert: record?.isSampleData ?? result.isSampleDataset,
      verifiedAt: result.checkedAt,
      dedupeWindow: dedupeWindow,
    );
  }

  Future<List<VerificationHistoryData>> getAll({bool newestFirst = true}) {
    return _db.getAllVerificationHistory(newestFirst: newestFirst);
  }

  Future<VerificationHistoryData?> getById(int id) {
    return _db.getVerificationHistoryById(id);
  }

  Future<int> deleteById(int id) {
    return _db.deleteVerificationHistory(id);
  }
}

final verificationHistoryRepositoryProvider =
    Provider<VerificationHistoryRepository>((ref) {
  return VerificationHistoryRepository(
    database: ref.watch(appDatabaseProvider),
  );
});

final verificationHistoryProvider =
    FutureProvider<List<VerificationHistoryData>>((ref) {
  return ref.watch(verificationHistoryRepositoryProvider).getAll();
});
