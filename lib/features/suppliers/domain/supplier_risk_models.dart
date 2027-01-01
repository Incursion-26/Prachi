import '../../auth/data/app_database.dart';
import '../../verification/domain/batch_verification_engine.dart';
import '../../verification/domain/verification_models.dart';

/// Transparent, evidence-only supplier monitoring indicator.
///
/// Rules:
/// - Never labels a supplier fraudulent or unsafe.
/// - Never computes fake risk scores or percentages.
/// - [noOfficialAlertsFound] explicitly does NOT guarantee reliability.
enum SupplierIndicatorStatus {
  alertMatchFound,
  noOfficialAlertsFound,
  insufficientInformation,
}

/// Filter tabs for the Supplier Risk Monitoring dashboard.
enum SupplierFilter {
  all,
  alertMatches,
  noAlertsFound,
  insufficientInfo,
}

/// Links a specific supplied medicine batch to a matching official alert record.
class SupplierAlertMatch {
  const SupplierAlertMatch({
    required this.medicine,
    required this.alertRecord,
  });

  final Purchase medicine;
  final MedicineAlertRecord alertRecord;

  String get normalizedBatch =>
      BatchVerificationEngine.normalizeIdentifier(medicine.batchNumber);
}

/// Complete transparent assessment for one registered supplier.
class SupplierRiskAssessment {
  const SupplierRiskAssessment({
    required this.supplier,
    required this.suppliedMedicines,
    required this.officialAlertMatches,
    required this.status,
    required this.affectedBatchCount,
  });

  final Supplier supplier;
  final List<Purchase> suppliedMedicines;
  final List<SupplierAlertMatch> officialAlertMatches;
  final SupplierIndicatorStatus status;
  final int affectedBatchCount;

  bool hasAlertForMedicine(int medicineId) =>
      officialAlertMatches.any((m) => m.medicine.id == medicineId);

  SupplierAlertMatch? alertForMedicine(int medicineId) {
    for (final m in officialAlertMatches) {
      if (m.medicine.id == medicineId) return m;
    }
    return null;
  }
}

/// Aggregate counters displayed on the Supplier Risk Monitoring dashboard.
class SupplierDashboardData {
  const SupplierDashboardData({
    required this.assessments,
    required this.unknownSupplierMedicines,
    required this.hasOfficialAlertRecords,
    required this.totalSuppliers,
    required this.suppliersWithOfficialAlerts,
    required this.affectedBatchCount,
    required this.suppliersInsufficientInfo,
  });

  final List<SupplierRiskAssessment> assessments;
  final List<Purchase> unknownSupplierMedicines;
  final bool hasOfficialAlertRecords;
  final int totalSuppliers;
  final int suppliersWithOfficialAlerts;
  final int affectedBatchCount;
  final int suppliersInsufficientInfo;
}

/// Deterministic, offline evaluator linking SQLite suppliers, supplied medicine
/// batches, and **official** government alert records via
/// [BatchVerificationEngine].
class SupplierRiskEvaluator {
  const SupplierRiskEvaluator({
    this._engine = const BatchVerificationEngine(),
  });

  final BatchVerificationEngine _engine;

  /// Evaluates all registered [suppliers] against [medicines] and [allAlerts].
  ///
  /// Strictly excludes `sample` and `incomplete_review` alert records so only
  /// verified official alert records trigger supplier alert indicators.
  SupplierDashboardData evaluate({
    required List<Supplier> suppliers,
    required List<Purchase> medicines,
    required List<MedicineAlertRecord> allAlerts,
    String datasetVersion = 'local',
  }) {
    final officialAlerts = allAlerts
        .where((r) => !r.isSampleData && r.recordStatus != 'incomplete_review')
        .toList(growable: false);
    final hasOfficialAlerts = officialAlerts.isNotEmpty;

    final supplierById = {for (final s in suppliers) s.id: s};
    final supplierByNormName = {
      for (final s in suppliers) s.name.trim().toLowerCase(): s,
    };

    final grouped = <int, List<Purchase>>{
      for (final s in suppliers) s.id: <Purchase>[],
    };
    final unknownSupplierMedicines = <Purchase>[];

    for (final med in medicines) {
      Supplier? matched;
      if (med.supplierId != null && supplierById.containsKey(med.supplierId)) {
        matched = supplierById[med.supplierId];
      } else {
        final normName = med.supplier.trim().toLowerCase();
        if (normName.isNotEmpty && supplierByNormName.containsKey(normName)) {
          matched = supplierByNormName[normName];
        }
      }

      if (matched != null) {
        grouped[matched.id]!.add(med);
      } else {
        unknownSupplierMedicines.add(med);
      }
    }

    final assessments = <SupplierRiskAssessment>[];
    final globalAffectedBatches = <String>{};
    var suppliersWithAlerts = 0;
    var suppliersInsufficient = 0;

    for (final supplier in suppliers) {
      final meds = grouped[supplier.id] ?? const [];
      final matches = <SupplierAlertMatch>[];
      final supplierAffectedBatches = <String>{};

      if (hasOfficialAlerts) {
        for (final med in meds) {
          if (med.batchNumber.trim().isEmpty) continue;
          final result = _engine.verify(
            query: MedicineVerificationQuery(
              batchNumber: med.batchNumber,
              medicineName: med.medicineName,
              manufacturer: med.manufacturer,
              expiryDate: med.expiryDate,
            ),
            records: officialAlerts,
            datasetVersion: datasetVersion,
            isSampleDataset: false,
          );
          if (result.status == VerificationStatus.match &&
              result.primaryCandidate != null) {
            final record = result.primaryCandidate!.record;
            matches.add(
              SupplierAlertMatch(medicine: med, alertRecord: record),
            );
            final normBatch =
                BatchVerificationEngine.normalizeIdentifier(med.batchNumber);
            if (normBatch.isNotEmpty) {
              supplierAffectedBatches.add(normBatch);
              globalAffectedBatches.add(normBatch);
            }
          }
        }
      }

      final hasAnyBatch = meds.any((m) => m.batchNumber.trim().isNotEmpty);
      final SupplierIndicatorStatus status;
      if (matches.isNotEmpty) {
        status = SupplierIndicatorStatus.alertMatchFound;
        suppliersWithAlerts++;
      } else if (!hasOfficialAlerts || meds.isEmpty || !hasAnyBatch) {
        status = SupplierIndicatorStatus.insufficientInformation;
        suppliersInsufficient++;
      } else {
        status = SupplierIndicatorStatus.noOfficialAlertsFound;
      }

      assessments.add(
        SupplierRiskAssessment(
          supplier: supplier,
          suppliedMedicines: meds,
          officialAlertMatches: matches,
          status: status,
          affectedBatchCount: supplierAffectedBatches.length,
        ),
      );
    }

    // Surface suppliers with matching official alerts first, then alphabetical.
    assessments.sort((a, b) {
      final rankA = switch (a.status) {
        SupplierIndicatorStatus.alertMatchFound => 0,
        SupplierIndicatorStatus.noOfficialAlertsFound => 1,
        SupplierIndicatorStatus.insufficientInformation => 2,
      };
      final rankB = switch (b.status) {
        SupplierIndicatorStatus.alertMatchFound => 0,
        SupplierIndicatorStatus.noOfficialAlertsFound => 1,
        SupplierIndicatorStatus.insufficientInformation => 2,
      };
      final cmp = rankA.compareTo(rankB);
      if (cmp != 0) return cmp;
      return a.supplier.name
          .toLowerCase()
          .compareTo(b.supplier.name.toLowerCase());
    });

    return SupplierDashboardData(
      assessments: assessments,
      unknownSupplierMedicines: unknownSupplierMedicines,
      hasOfficialAlertRecords: hasOfficialAlerts,
      totalSuppliers: suppliers.length,
      suppliersWithOfficialAlerts: suppliersWithAlerts,
      affectedBatchCount: globalAffectedBatches.length,
      suppliersInsufficientInfo: suppliersInsufficient,
    );
  }
}
