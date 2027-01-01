import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/user_role.dart';

part 'app_database.g.dart';

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fullName => text()();
  TextColumn get phone => text()();
  TextColumn get email => text().unique()();
  TextColumn get passwordHash => text()();
  TextColumn get role => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Purchases extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get batchNumber => text()();
  TextColumn get medicineName => text()();
  TextColumn get manufacturer => text().withDefault(const Constant(''))();
  IntColumn get supplierId => integer().nullable()();
  TextColumn get supplier => text().withDefault(const Constant(''))();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  DateTimeColumn get supplyDate => dateTime().nullable()();
  DateTimeColumn get mfgDate => dateTime().nullable()();
  DateTimeColumn get expiryDate => dateTime().nullable()();
  TextColumn get alertStatus => text()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tracks scheduled local expiry reminder notifications so duplicate schedules
/// are prevented and reminders can be inspected, cancelled, or rescheduled
/// cleanly after edits, deletions, language changes, or device restarts.
class ExpiryNotificationLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get notificationId => integer().unique()();
  IntColumn get medicineId => integer()();

  /// Reminder milestone: `30_days`, `7_days`, or `expiry_day`.
  TextColumn get reminderType => text()();
  DateTimeColumn get scheduledFor => dateTime()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  TextColumn get localeCode => text().withDefault(const Constant('en'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Suppliers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get referenceId => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// Structured offline table for CDSCO NSQ / spurious medicine alert records.
///
/// Sample records carried over from earlier prototypes are explicitly marked
/// with [isSampleData] = `true` so they are never presented as official alerts.
class MedicineAlerts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get alertKey => text().unique()();
  TextColumn get medicineName => text()();
  TextColumn get normalizedMedicineName =>
      text().withDefault(const Constant(''))();
  TextColumn get manufacturer => text().withDefault(const Constant(''))();
  TextColumn get normalizedManufacturer =>
      text().withDefault(const Constant(''))();
  TextColumn get batchNumber => text()();
  TextColumn get normalizedBatchNumber =>
      text().withDefault(const Constant(''))();
  TextColumn get mfgDate => text().nullable()();
  TextColumn get expiryDate => text().nullable()();

  /// Alert category such as `NSQ`, `Spurious`, `Misbranded`, or `NSQ (Sample)`.
  TextColumn get alertType => text()();

  /// Record verification/completeness state: `official`, `incomplete_review`,
  /// or `sample`.
  TextColumn get recordStatus =>
      text().withDefault(const Constant('sample'))();

  /// Publication date string (e.g. `2026-11-15` or `2026-11`).
  TextColumn get alertDate => text()();

  /// Month covered by this alert record (`YYYY-MM`) for multi-month tracking.
  TextColumn get datasetMonth => text().withDefault(const Constant(''))();
  TextColumn get sourceDocument => text()();
  TextColumn get sourceDocumentUrl => text().nullable()();
  TextColumn get sourceOrganisation =>
      text().withDefault(const Constant('Unknown'))();
  TextColumn get state => text().nullable()();
  TextColumn get additionalInfo => text().nullable()();
  TextColumn get allergyFlag => text().withDefault(const Constant('None'))();
  TextColumn get datasetVersion => text()();
  BoolColumn get isSampleData =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Tracks offline monthly alert dataset imports, validation stats, and failures.
class AlertDatabaseUpdates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get version => text().unique()();
  TextColumn get sourceLabel => text()();
  TextColumn get sourceUrl => text().nullable()();
  TextColumn get datasetMonth => text().nullable()();
  TextColumn get checksumSha256 => text().nullable()();
  IntColumn get recordCount => integer()();
  IntColumn get duplicateCount => integer().withDefault(const Constant(0))();
  IntColumn get skippedCount => integer().withDefault(const Constant(0))();

  /// Status value: `success`, `failed`, or `rolled_back`.
  TextColumn get status => text().withDefault(const Constant('success'))();
  BoolColumn get isOfficial => boolean().withDefault(const Constant(false))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get importedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Persists completed offline medicine verifications for history and PDF
/// reporting without duplicating accidental double-taps.
class VerificationHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get medicineName => text().withDefault(const Constant(''))();
  TextColumn get manufacturer => text().withDefault(const Constant(''))();
  TextColumn get batchNumber => text()();
  TextColumn get mfgDate => text().nullable()();
  TextColumn get expiryDate => text().nullable()();

  /// Status label: `MATCH`, `NEAR MATCH`, or `NOT LISTED`.
  TextColumn get status => text()();
  TextColumn get explanation => text()();
  TextColumn get ocrRawText => text().withDefault(const Constant(''))();
  TextColumn get alertType => text().nullable()();
  TextColumn get alertDate => text().nullable()();
  TextColumn get sourceDocument => text().nullable()();
  TextColumn get sourceOrganisation => text().nullable()();
  TextColumn get sourceDocumentUrl => text().nullable()();
  TextColumn get alertDatasetVersion =>
      text().withDefault(const Constant(''))();
  DateTimeColumn get alertLastUpdatedAt => dateTime().nullable()();
  BoolColumn get isSampleAlert =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get verifiedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    Users,
    Purchases,
    Suppliers,
    MedicineAlerts,
    AlertDatabaseUpdates,
    ExpiryNotificationLogs,
    VerificationHistory,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(purchases);
          }
          if (from < 3) {
            await m.createTable(suppliers);
          }
          if (from < 4) {
            await m.createTable(medicineAlerts);
            await m.createTable(alertDatabaseUpdates);
          }
          if (from < 5 && from >= 4) {
            await m.addColumn(
              medicineAlerts,
              medicineAlerts.normalizedMedicineName,
            );
            await m.addColumn(
              medicineAlerts,
              medicineAlerts.normalizedManufacturer,
            );
            await m.addColumn(
              medicineAlerts,
              medicineAlerts.normalizedBatchNumber,
            );
            await m.addColumn(medicineAlerts, medicineAlerts.datasetMonth);
            await m.addColumn(medicineAlerts, medicineAlerts.sourceDocumentUrl);
            await m.addColumn(
              medicineAlerts,
              medicineAlerts.sourceOrganisation,
            );
            await m.addColumn(medicineAlerts, medicineAlerts.state);

            await m.addColumn(
              alertDatabaseUpdates,
              alertDatabaseUpdates.sourceUrl,
            );
            await m.addColumn(
              alertDatabaseUpdates,
              alertDatabaseUpdates.datasetMonth,
            );
            await m.addColumn(
              alertDatabaseUpdates,
              alertDatabaseUpdates.checksumSha256,
            );
            await m.addColumn(
              alertDatabaseUpdates,
              alertDatabaseUpdates.duplicateCount,
            );
            await m.addColumn(
              alertDatabaseUpdates,
              alertDatabaseUpdates.skippedCount,
            );
            await m.addColumn(
              alertDatabaseUpdates,
              alertDatabaseUpdates.status,
            );
          }
          if (from < 6 && from >= 4) {
            await m.addColumn(medicineAlerts, medicineAlerts.mfgDate);
            await m.addColumn(medicineAlerts, medicineAlerts.recordStatus);
          }
          if (from < 7) {
            if (from >= 2) {
              await m.addColumn(purchases, purchases.manufacturer);
              await m.addColumn(purchases, purchases.mfgDate);
              await m.addColumn(purchases, purchases.notes);
              // Rebuild Purchases so expiryDate becomes nullable while
              // preserving every existing row.
              await m.alterTable(TableMigration(purchases));
            }
            await m.createTable(expiryNotificationLogs);
          }
          if (from < 8) {
            if (from >= 2) {
              await m.addColumn(purchases, purchases.supplierId);
              await m.addColumn(purchases, purchases.supplyDate);
            }
            if (from >= 3) {
              await m.addColumn(suppliers, suppliers.referenceId);
            }
          }
          if (from < 9) {
            await m.createTable(verificationHistory);
          }
        },
      );

  Future<void> seedDemoAccountsIfNeeded() async {
    for (final role in UserRole.values) {
      final existing = await (select(users)
            ..where((u) => u.email.equals(role.demoEmail)))
          .getSingleOrNull();
      if (existing == null) {
        final hash = BCrypt.hashpw(role.demoPassword, BCrypt.gensalt());
        await into(users).insert(
          UsersCompanion.insert(
            fullName: role.demoName,
            phone: role.demoPhone,
            email: role.demoEmail,
            passwordHash: hash,
            role: role.id,
          ),
        );
      }
    }
  }

  Future<User?> findUserByEmail(String email) {
    return (select(users)
          ..where((u) => u.email.equals(email.trim().toLowerCase())))
        .getSingleOrNull();
  }

  Future<User?> findUserById(int id) {
    return (select(users)..where((u) => u.id.equals(id))).getSingleOrNull();
  }

  Future<int> insertUser({
    required String fullName,
    required String phone,
    required String email,
    required String passwordHash,
    required String role,
  }) {
    return into(users).insert(
      UsersCompanion.insert(
        fullName: fullName.trim(),
        phone: phone.trim(),
        email: email.trim().toLowerCase(),
        passwordHash: passwordHash,
        role: role,
      ),
    );
  }

  Future<List<Purchase>> getAllPurchases() {
    return (select(purchases)
          ..orderBy([(p) => OrderingTerm.desc(p.createdAt)]))
        .get();
  }

  Future<Purchase?> getPurchaseById(int id) {
    return (select(purchases)..where((p) => p.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertPurchase({
    required String batchNumber,
    required String medicineName,
    String supplier = '',
    int? supplierId,
    int quantity = 1,
    DateTime? supplyDate,
    DateTime? expiryDate,
    String alertStatus = 'NONE',
    String manufacturer = '',
    DateTime? mfgDate,
    String? notes,
    DateTime? createdAt,
  }) {
    return into(purchases).insert(
      PurchasesCompanion.insert(
        batchNumber: batchNumber.trim().toUpperCase(),
        medicineName: medicineName.trim(),
        manufacturer: Value(manufacturer.trim()),
        supplierId: Value(supplierId),
        supplier: Value(supplier.trim()),
        quantity: Value(quantity),
        supplyDate: Value(supplyDate),
        mfgDate: Value(mfgDate),
        expiryDate: Value(expiryDate),
        alertStatus: alertStatus,
        notes: Value(
          (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
        ),
        createdAt: createdAt != null ? Value(createdAt) : const Value.absent(),
      ),
    );
  }

  Future<bool> updatePurchase({
    required int id,
    required String batchNumber,
    required String medicineName,
    required String supplier,
    int? supplierId,
    required int quantity,
    DateTime? supplyDate,
    required DateTime? expiryDate,
    required String alertStatus,
    String manufacturer = '',
    DateTime? mfgDate,
    String? notes,
    DateTime? createdAt,
  }) async {
    final affected = await (update(purchases)..where((p) => p.id.equals(id)))
        .write(
      PurchasesCompanion(
        batchNumber: Value(batchNumber.trim().toUpperCase()),
        medicineName: Value(medicineName.trim()),
        manufacturer: Value(manufacturer.trim()),
        supplierId: Value(supplierId),
        supplier: Value(supplier.trim()),
        quantity: Value(quantity),
        supplyDate: Value(supplyDate),
        mfgDate: Value(mfgDate),
        expiryDate: Value(expiryDate),
        alertStatus: Value(alertStatus),
        notes: Value(
          (notes == null || notes.trim().isEmpty) ? null : notes.trim(),
        ),
        createdAt: createdAt != null ? Value(createdAt) : const Value.absent(),
      ),
    );
    return affected > 0;
  }

  Future<int> deletePurchase(int id) {
    return transaction(() async {
      await (delete(expiryNotificationLogs)
            ..where((l) => l.medicineId.equals(id)))
          .go();
      return (delete(purchases)..where((p) => p.id.equals(id))).go();
    });
  }

  // ---------------------------------------------------------------------------
  // Offline Expiry Notification Schedule Log Helpers
  // ---------------------------------------------------------------------------

  Future<void> upsertExpiryNotificationLog({
    required int notificationId,
    required int medicineId,
    required String reminderType,
    required DateTime scheduledFor,
    required String title,
    required String body,
    required String localeCode,
  }) {
    final companion = ExpiryNotificationLogsCompanion.insert(
      notificationId: notificationId,
      medicineId: medicineId,
      reminderType: reminderType,
      scheduledFor: scheduledFor,
      title: title,
      body: body,
      localeCode: Value(localeCode),
      createdAt: Value(DateTime.now()),
    );
    return into(expiryNotificationLogs).insert(
      companion,
      onConflict: DoUpdate(
        (_) => companion,
        target: [expiryNotificationLogs.notificationId],
      ),
    );
  }

  Future<List<ExpiryNotificationLog>> getNotificationLogsForMedicine(
    int medicineId,
  ) {
    return (select(expiryNotificationLogs)
          ..where((l) => l.medicineId.equals(medicineId))
          ..orderBy([(l) => OrderingTerm.asc(l.scheduledFor)]))
        .get();
  }

  Future<List<ExpiryNotificationLog>> getAllExpiryNotificationLogs() {
    return (select(expiryNotificationLogs)
          ..orderBy([(l) => OrderingTerm.asc(l.scheduledFor)]))
        .get();
  }

  Future<int> deleteNotificationLogsForMedicine(int medicineId) {
    return (delete(expiryNotificationLogs)
          ..where((l) => l.medicineId.equals(medicineId)))
        .go();
  }

  Future<List<Supplier>> getAllSuppliers() {
    return (select(suppliers)
          ..orderBy([(s) => OrderingTerm.asc(s.name)]))
        .get();
  }

  Future<Supplier?> getSupplierById(int id) {
    return (select(suppliers)..where((s) => s.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertSupplier({
    required String name,
    String phone = '',
    String address = '',
    String referenceId = '',
  }) {
    return into(suppliers).insert(
      SuppliersCompanion.insert(
        name: name.trim(),
        phone: Value(phone.trim()),
        address: Value(address.trim()),
        referenceId: Value(referenceId.trim()),
      ),
    );
  }

  Future<bool> updateSupplier({
    required int id,
    required String name,
    String phone = '',
    String address = '',
    String referenceId = '',
  }) async {
    final affected = await (update(suppliers)..where((s) => s.id.equals(id)))
        .write(
      SuppliersCompanion(
        name: Value(name.trim()),
        phone: Value(phone.trim()),
        address: Value(address.trim()),
        referenceId: Value(referenceId.trim()),
      ),
    );
    return affected > 0;
  }

  Future<List<Purchase>> getPurchasesForSupplier({
    required int supplierId,
    required String supplierName,
  }) async {
    final all = await getAllPurchases();
    final normName = supplierName.trim().toLowerCase();
    return all.where((p) {
      if (p.supplierId != null) return p.supplierId == supplierId;
      return normName.isNotEmpty && p.supplier.trim().toLowerCase() == normName;
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Offline Verification History Helpers (with duplicate prevention)
  // ---------------------------------------------------------------------------

  /// Inserts a completed verification record unless an identical
  /// `(batchNumber, medicineName, status)` entry was recorded within
  /// [dedupeWindow] (default 60 seconds).
  ///
  /// Returns the inserted (or existing duplicate) row ID.
  Future<int> insertVerificationHistoryIfNotDuplicate({
    required String batchNumber,
    required String status,
    required String explanation,
    String medicineName = '',
    String manufacturer = '',
    String? mfgDate,
    String? expiryDate,
    String ocrRawText = '',
    String? alertType,
    String? alertDate,
    String? sourceDocument,
    String? sourceOrganisation,
    String? sourceDocumentUrl,
    String alertDatasetVersion = '',
    DateTime? alertLastUpdatedAt,
    bool isSampleAlert = false,
    DateTime? verifiedAt,
    Duration dedupeWindow = const Duration(seconds: 60),
  }) async {
    final cleanBatch = batchNumber.trim().toUpperCase();
    final cleanMed = medicineName.trim();
    final cleanStatus = status.trim().toUpperCase();
    final timestamp = verifiedAt ?? DateTime.now();

    final recent = await (select(verificationHistory)
          ..orderBy([(h) => OrderingTerm.desc(h.verifiedAt)])
          ..limit(5))
        .get();

    for (final row in recent) {
      final sameBatch = row.batchNumber.toUpperCase() == cleanBatch;
      final sameMed =
          row.medicineName.trim().toLowerCase() == cleanMed.toLowerCase();
      final sameStatus = row.status.toUpperCase() == cleanStatus;
      final diff = timestamp.difference(row.verifiedAt).abs();
      if (sameBatch && sameMed && sameStatus && diff <= dedupeWindow) {
        return row.id;
      }
    }

    return into(verificationHistory).insert(
      VerificationHistoryCompanion.insert(
        medicineName: Value(cleanMed),
        manufacturer: Value(manufacturer.trim()),
        batchNumber: cleanBatch,
        mfgDate: Value(
          (mfgDate == null || mfgDate.trim().isEmpty) ? null : mfgDate.trim(),
        ),
        expiryDate: Value(
          (expiryDate == null || expiryDate.trim().isEmpty)
              ? null
              : expiryDate.trim(),
        ),
        status: cleanStatus,
        explanation: explanation,
        ocrRawText: Value(ocrRawText),
        alertType: Value(alertType),
        alertDate: Value(alertDate),
        sourceDocument: Value(sourceDocument),
        sourceOrganisation: Value(sourceOrganisation),
        sourceDocumentUrl: Value(sourceDocumentUrl),
        alertDatasetVersion: Value(alertDatasetVersion),
        alertLastUpdatedAt: Value(alertLastUpdatedAt),
        isSampleAlert: Value(isSampleAlert),
        verifiedAt: Value(timestamp),
      ),
    );
  }

  Future<List<VerificationHistoryData>> getAllVerificationHistory({
    bool newestFirst = true,
  }) {
    return (select(verificationHistory)
          ..orderBy([
            (h) => newestFirst
                ? OrderingTerm.desc(h.verifiedAt)
                : OrderingTerm.asc(h.verifiedAt),
            (h) => newestFirst
                ? OrderingTerm.desc(h.id)
                : OrderingTerm.asc(h.id),
          ]))
        .get();
  }

  Future<VerificationHistoryData?> getVerificationHistoryById(int id) {
    return (select(verificationHistory)..where((h) => h.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> deleteVerificationHistory(int id) {
    return (delete(verificationHistory)..where((h) => h.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Offline Medicine Alert Database Queries & Atomic Monthly Update Helpers
  // ---------------------------------------------------------------------------

  Future<List<MedicineAlert>> getAllMedicineAlerts() {
    return (select(medicineAlerts)
          ..orderBy([
            (a) => OrderingTerm.desc(a.alertDate),
            (a) => OrderingTerm.asc(a.medicineName),
          ]))
        .get();
  }

  Future<int> countMedicineAlerts() async {
    final rows = await select(medicineAlerts).get();
    return rows.length;
  }

  Future<AlertDatabaseUpdate?> getLatestSuccessfulAlertUpdate() {
    return (select(alertDatabaseUpdates)
          ..where((u) => u.status.equals('success'))
          ..orderBy([
            (u) => OrderingTerm.desc(u.importedAt),
            (u) => OrderingTerm.desc(u.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<AlertDatabaseUpdate?> getLatestAlertUpdateAttempt() {
    return (select(alertDatabaseUpdates)
          ..orderBy([
            (u) => OrderingTerm.desc(u.importedAt),
            (u) => OrderingTerm.desc(u.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<List<AlertDatabaseUpdate>> getAllAlertDatabaseUpdates() {
    return (select(alertDatabaseUpdates)
          ..orderBy([
            (u) => OrderingTerm.desc(u.importedAt),
            (u) => OrderingTerm.desc(u.id),
          ]))
        .get();
  }

  Future<AlertDatabaseUpdate?> findAlertUpdateByVersion(String version) {
    return (select(alertDatabaseUpdates)
          ..where((u) => u.version.equals(version)))
        .getSingleOrNull();
  }

  /// Inserts or updates a monthly batch of alert records atomically inside a
  /// single SQLite transaction.
  ///
  /// When [replaceSampleData] is `true`, prototype sample rows are deleted
  /// *inside the same transaction* so any failure automatically rolls back and
  /// preserves the previous database state intact.
  ///
  /// Returns the count of newly inserted records and updated existing records.
  Future<({int inserted, int updated})> importAlertDatasetAtomic({
    required String version,
    required String sourceLabel,
    required List<MedicineAlertsCompanion> records,
    bool isOfficial = false,
    bool replaceSampleData = false,
    String? sourceUrl,
    String? datasetMonth,
    String? checksumSha256,
    int duplicateCount = 0,
    int skippedCount = 0,
    String? notes,
  }) async {
    return transaction(() async {
      if (replaceSampleData) {
        await (delete(medicineAlerts)..where((a) => a.isSampleData.equals(true)))
            .go();
      }

      var inserted = 0;
      var updated = 0;

      for (final record in records) {
        final key = record.alertKey.value;
        final existing = await (select(medicineAlerts)
              ..where((a) => a.alertKey.equals(key)))
            .getSingleOrNull();

        await into(medicineAlerts).insert(
          record,
          onConflict: DoUpdate(
            (_) => record,
            target: [medicineAlerts.alertKey],
          ),
        );

        if (existing == null) {
          inserted++;
        } else {
          updated++;
        }
      }

      final updateCompanion = AlertDatabaseUpdatesCompanion.insert(
        version: version,
        sourceLabel: sourceLabel,
        sourceUrl: Value(sourceUrl),
        datasetMonth: Value(datasetMonth),
        checksumSha256: Value(checksumSha256),
        recordCount: records.length,
        duplicateCount: Value(duplicateCount),
        skippedCount: Value(skippedCount),
        status: const Value('success'),
        isOfficial: Value(isOfficial),
        notes: Value(notes),
        importedAt: Value(DateTime.now()),
      );
      await into(alertDatabaseUpdates).insert(
        updateCompanion,
        onConflict: DoUpdate(
          (_) => updateCompanion,
          target: [alertDatabaseUpdates.version],
        ),
      );

      return (inserted: inserted, updated: updated);
    });
  }

  /// Backward-compatible wrapper calling [importAlertDatasetAtomic].
  Future<int> importAlertDataset({
    required String version,
    required String sourceLabel,
    required List<MedicineAlertsCompanion> records,
    bool isOfficial = false,
    bool replaceSampleData = false,
    String? notes,
  }) async {
    await importAlertDatasetAtomic(
      version: version,
      sourceLabel: sourceLabel,
      records: records,
      isOfficial: isOfficial,
      replaceSampleData: replaceSampleData,
      notes: notes,
    );
    return records.length;
  }

  /// Logs a failed or rolled-back update attempt without modifying any alert
  /// records in `MedicineAlerts`.
  Future<void> recordFailedUpdateAttempt({
    required String version,
    required String sourceLabel,
    required String reason,
    String? sourceUrl,
    String status = 'failed',
  }) async {
    final safeVersion =
        '${version.trim()}::${status.trim()}::${DateTime.now().microsecondsSinceEpoch}';
    await into(alertDatabaseUpdates).insert(
      AlertDatabaseUpdatesCompanion.insert(
        version: safeVersion,
        sourceLabel: sourceLabel,
        sourceUrl: Value(sourceUrl),
        recordCount: 0,
        status: Value(status),
        isOfficial: const Value(false),
        notes: Value(reason),
        importedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Deletes only bundled prototype sample rows.
  Future<int> clearSampleMedicineAlerts() {
    return (delete(medicineAlerts)..where((a) => a.isSampleData.equals(true)))
        .go();
  }

  /// Creates a local backup snapshot of a SQLite file database prior to a
  /// major update. Returns `null` if the database file does not exist (e.g.
  /// in-memory unit test databases).
  static Future<File?> backupDatabaseFile(File dbFile, {String? suffix}) async {
    if (!await dbFile.exists()) return null;
    final tag = suffix ?? DateTime.now().millisecondsSinceEpoch.toString();
    final backupPath = '${dbFile.path}.backup_$tag';
    return dbFile.copy(backupPath);
  }

  /// Restores a SQLite database file from a previously created [backupFile].
  static Future<bool> restoreDatabaseFile({
    required File dbFile,
    required File backupFile,
  }) async {
    if (!await backupFile.exists()) return false;
    await backupFile.copy(dbFile.path);
    return true;
  }

  /// Returns the default on-disk SQLite file used by MediGuard on device.
  static Future<File> defaultDatabaseFile() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    return File(p.join(dbFolder.path, 'medicine_verification.sqlite'));
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = await AppDatabase.defaultDatabaseFile();
    return NativeDatabase.createInBackground(file);
  });
}
