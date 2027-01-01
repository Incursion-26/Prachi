import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/localization/app_language.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:medicine_verification_system/features/shopkeeper/presentation/suppliers_screen.dart';
import 'package:medicine_verification_system/features/suppliers/domain/supplier_risk_models.dart';
import 'package:medicine_verification_system/features/verification/data/alert_database_repository.dart';

bool _hasDevanagari(String text) => RegExp(r'[\u0900-\u097F]').hasMatch(text);

void main() {
  group('Supplier SQLite persistence & linking', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('adds and edits suppliers with optional contact, address, and reference ID', () async {
      final id = await db.insertSupplier(
        name: 'Shree Med Distributors',
        phone: '',
        address: '',
        referenceId: 'DL-MH-001',
      );
      final inserted = await db.getSupplierById(id);
      expect(inserted, isNotNull);
      expect(inserted!.name, 'Shree Med Distributors');
      expect(inserted.phone, isEmpty);
      expect(inserted.address, isEmpty);
      expect(inserted.referenceId, 'DL-MH-001');

      await db.updateSupplier(
        id: id,
        name: 'Shree Med Distributors Pvt Ltd',
        phone: '9876543210',
        address: 'Pune, Maharashtra',
        referenceId: 'GST-27ABCDE1234F1Z5',
      );
      final updated = await db.getSupplierById(id);
      expect(updated!.name, 'Shree Med Distributors Pvt Ltd');
      expect(updated.phone, '9876543210');
      expect(updated.address, 'Pune, Maharashtra');
      expect(updated.referenceId, 'GST-27ABCDE1234F1Z5');
    });

    test('links medicines by supplierId or legacy supplier name and supports unknown suppliers', () async {
      final supId = await db.insertSupplier(name: 'Apollo Wholesale');

      await db.insertPurchase(
        batchNumber: 'B-101',
        medicineName: 'Med One',
        supplierId: supId,
        supplier: 'Apollo Wholesale',
        supplyDate: DateTime(2026, 12, 5),
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'B-102',
        medicineName: 'Med Two (Legacy)',
        supplier: 'apollo wholesale',
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'B-999',
        medicineName: 'Unknown Supplier Med',
        supplier: '',
        alertStatus: 'NONE',
      );

      final linked = await db.getPurchasesForSupplier(
        supplierId: supId,
        supplierName: 'Apollo Wholesale',
      );
      expect(linked.length, 2);
      expect(linked.map((p) => p.batchNumber), containsAll(['B-101', 'B-102']));
    });
  });

  group('SupplierRiskEvaluator transparent matching & dynamic updates', () {
    late AppDatabase db;
    late AlertDatabaseRepository alertRepo;
    const evaluator = SupplierRiskEvaluator();

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      alertRepo = AlertDatabaseRepository(database: db);
    });

    tearDown(() async {
      await db.close();
    });

    test('shows insufficientInfo when no official alerts exist (ignores sample data)', () async {
      await alertRepo.ensureInitialized(); // Seeds sample data only.
      final supId = await db.insertSupplier(name: 'Test Pharma Supply');
      await db.insertPurchase(
        batchNumber: 'KVR-2409A', // Matches sample alert, NOT official!
        medicineName: 'Ceftrilax 250',
        supplierId: supId,
        supplier: 'Test Pharma Supply',
        alertStatus: 'NONE',
      );

      final data = evaluator.evaluate(
        suppliers: await db.getAllSuppliers(),
        medicines: await db.getAllPurchases(),
        allAlerts: await alertRepo.getAllAlerts(),
      );

      expect(data.hasOfficialAlertRecords, isFalse);
      expect(data.suppliersWithOfficialAlerts, 0);
      expect(data.affectedBatchCount, 0);
      expect(data.suppliersInsufficientInfo, 1);
      expect(
        data.assessments.first.status,
        SupplierIndicatorStatus.insufficientInformation,
      );
    });

    test('updates indicators dynamically when new official alerts are imported and isolates affected batches', () async {
      final supA = await db.insertSupplier(name: 'Alpha Distributors');
      final supB = await db.insertSupplier(name: 'Beta Distributors');
      await db.insertSupplier(name: 'Empty Supplier');

      await db.insertPurchase(
        batchNumber: 'OFF-100',
        medicineName: 'TestPara 500mg',
        manufacturer: 'Alpha Labs',
        supplierId: supA,
        supplier: 'Alpha Distributors',
        supplyDate: DateTime(2026, 11, 20),
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'CLEAN-200',
        medicineName: 'OtherMed 250mg',
        manufacturer: 'Other Labs',
        supplierId: supA,
        supplier: 'Alpha Distributors',
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'BETA-300',
        medicineName: 'CleanMed 100mg',
        manufacturer: 'Beta Labs',
        supplierId: supB,
        supplier: 'Beta Distributors',
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'UNK-400',
        medicineName: 'NoSupplierMed',
        supplier: '',
        alertStatus: 'NONE',
      );

      // Before importing official alerts -> all insufficientInformation.
      final before = evaluator.evaluate(
        suppliers: await db.getAllSuppliers(),
        medicines: await db.getAllPurchases(),
        allAlerts: await alertRepo.getAllAlerts(),
      );
      expect(before.suppliersWithOfficialAlerts, 0);
      expect(before.unknownSupplierMedicines.length, 1);

      // Simulate importing an official CDSCO alert record into SQLite.
      await db.importAlertDatasetAtomic(
        version: 'cdsco-test-2026-11',
        sourceLabel: 'CDSCO Test Alert List Nov 2026',
        datasetMonth: '2026-11',
        isOfficial: true,
        records: [
          MedicineAlertsCompanion.insert(
            alertKey: 'OFF100|TESTPARA500MG|ALPHALABS|NSQ|2026-11',
            medicineName: 'TestPara 500mg',
            normalizedMedicineName: const Value('TESTPARA 500MG'),
            manufacturer: const Value('Alpha Labs'),
            normalizedManufacturer: const Value('ALPHA LABS'),
            batchNumber: 'OFF-100',
            normalizedBatchNumber: const Value('OFF100'),
            alertType: 'NSQ',
            recordStatus: const Value('official'),
            alertDate: '2026-11-15',
            datasetMonth: const Value('2026-11'),
            sourceDocument: 'CDSCO Test Alert List Nov 2026',
            sourceOrganisation: const Value('CDSCO'),
            datasetVersion: 'cdsco-test-2026-11',
            isSampleData: const Value(false),
          ),
        ],
      );

      final after = evaluator.evaluate(
        suppliers: await db.getAllSuppliers(),
        medicines: await db.getAllPurchases(),
        allAlerts: await alertRepo.getAllAlerts(),
      );

      expect(after.hasOfficialAlertRecords, isTrue);
      expect(after.totalSuppliers, 3);
      expect(after.suppliersWithOfficialAlerts, 1);
      expect(after.affectedBatchCount, 1);
      expect(after.suppliersInsufficientInfo, 1);

      final alpha = after.assessments.firstWhere((a) => a.supplier.id == supA);
      final beta = after.assessments.firstWhere((a) => a.supplier.id == supB);

      expect(alpha.status, SupplierIndicatorStatus.alertMatchFound);
      expect(alpha.suppliedMedicines.length, 2);
      expect(alpha.officialAlertMatches.length, 1);
      expect(alpha.affectedBatchCount, 1);
      expect(alpha.officialAlertMatches.first.alertRecord.sourceDocument, 'CDSCO Test Alert List Nov 2026');
      // Only OFF-100 is flagged — CLEAN-200 from the same supplier is NOT assumed suspicious.
      expect(
        alpha.hasAlertForMedicine(
          alpha.suppliedMedicines.firstWhere((m) => m.batchNumber == 'CLEAN-200').id,
        ),
        isFalse,
      );

      expect(beta.status, SupplierIndicatorStatus.noOfficialAlertsFound);
      expect(beta.officialAlertMatches, isEmpty);
    });
  });

  group('Supplier localization & UI widgets', () {
    test('EN, HI, and MR supplier strings use proper Devanagari scripts and stay honest', () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final hi = await AppLocalizations.delegate.load(const Locale('hi'));
      final mr = await AppLocalizations.delegate.load(const Locale('mr'));

      expect(_hasDevanagari(hi.supplierDashboardTitle), isTrue);
      expect(_hasDevanagari(mr.supplierDashboardTitle), isTrue);
      expect(mr.supplierDashboardTitle, isNot(hi.supplierDashboardTitle));
      expect(mr.supplierStatusNoAlerts, isNot(hi.supplierStatusNoAlerts));
      expect(en.supplierStatusAlertExplain.toLowerCase(), contains('fraud'));
      expect(en.supplierStatusNoAlertsExplain.toLowerCase(), contains('not establish'));
    });

    testWidgets('SuppliersScreen renders empty state and populated dashboard without overflow on 360x800', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appLanguageProvider.overrideWith(
              () => AppLanguageNotifier(AppLanguage.english),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SuppliersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No suppliers registered yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Add a real supplier and verify navigation to details.
      await tester.tap(find.text('Add supplier'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Supplier name'),
        'Real Wholesale Co',
      );
      await tester.tap(find.text('Save supplier'));
      await tester.pumpAndSettle();

      expect(find.text('Real Wholesale Co'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final viewBtn = find.text('View details');
      await tester.ensureVisible(viewBtn);
      await tester.tap(viewBtn);
      await tester.pumpAndSettle();
      expect(find.text('Real Wholesale Co'), findsOneWidget);
      expect(find.text('Insufficient info'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
