import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/verification/data/alert_database_repository.dart';
import 'package:medicine_verification_system/features/verification/domain/batch_verification_engine.dart';
import 'package:medicine_verification_system/features/verification/domain/verification_models.dart';

void main() {
  const engine = BatchVerificationEngine();

  final testRecords = <MedicineAlertRecord>[
    const MedicineAlertRecord(
      alertKey: 'TEST|KVR-2409A',
      medicineName: 'Ceftrilax 250',
      manufacturer: 'Kaveri Formulations Pvt. Ltd.',
      batchNumber: 'KVR-2409A',
      expiryDate: '05/2027',
      alertType: 'NSQ (Test Fixture)',
      alertDate: '2026-11-01',
      sourceDocument: 'Synthetic Unit Test Fixture (NOT official CDSCO)',
      additionalInfo: 'Assay failure (test fixture only).',
      allergyFlag: 'Cephalosporin',
      datasetVersion: 'test-2026-11',
      isSampleData: true,
    ),
    const MedicineAlertRecord(
      alertKey: 'TEST|VND0812',
      medicineName: 'Paratab Plus',
      manufacturer: 'Vindhya Remedies Ltd',
      batchNumber: 'VND0812',
      expiryDate: '08/2027',
      alertType: 'NSQ (Test Fixture)',
      alertDate: '2026-11-01',
      sourceDocument: 'Synthetic Unit Test Fixture (NOT official CDSCO)',
      additionalInfo: 'Dissolution failure (test fixture only).',
      datasetVersion: 'test-2026-11',
      isSampleData: true,
    ),
  ];

  group('BatchVerificationEngine matching rules', () {
    test('returns MATCH when batch, medicine, manufacturer, and expiry align', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'KVR-2409A',
          medicineName: 'Ceftrilax 250',
          manufacturer: 'Kaveri Formulations Pvt. Ltd.',
          expiryDateText: '05/2027',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.match);
      expect(result.primaryCandidate?.batchDetail.quality, FieldMatchQuality.exact);
      expect(result.primaryCandidate?.medicineDetail.quality, FieldMatchQuality.exact);
      expect(result.primaryCandidate?.manufacturerDetail.quality, FieldMatchQuality.exact);
      expect(result.primaryCandidate?.expiryDetail.quality, FieldMatchQuality.exact);
    });

    test('normalizes case, extra spaces, punctuation, and company suffixes', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: '  kvr  2409a  ',
          medicineName: 'ceftrilax-250',
          manufacturer: 'KAVERI FORMULATIONS LIMITED',
          expiryDateText: '15/05/2027',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.match);
      expect(
        result.primaryCandidate?.batchDetail.quality,
        FieldMatchQuality.normalizedExact,
      );
      expect(
        result.primaryCandidate?.manufacturerDetail.quality,
        FieldMatchQuality.normalizedExact,
      );
    });

    test('returns NEAR MATCH for partial info (exact batch, missing name/manufacturer)', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'KVR-2409A',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.nearMatch);
      expect(
        result.primaryCandidate?.medicineDetail.quality,
        FieldMatchQuality.missingInput,
      );
      expect(
        result.primaryCandidate?.manufacturerDetail.quality,
        FieldMatchQuality.missingInput,
      );
      expect(result.explanation.toLowerCase(), contains('not automatically declare'));
    });

    test('returns NEAR MATCH when manufacturer differs from alert record', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'KVR-2409A',
          medicineName: 'Ceftrilax 250',
          manufacturer: 'Different Pharma Co',
          expiryDateText: '05/2027',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.nearMatch);
      expect(
        result.primaryCandidate?.manufacturerDetail.quality,
        FieldMatchQuality.mismatch,
      );
    });

    test('returns NEAR MATCH when expiry date conflicts with alert record', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'KVR-2409A',
          medicineName: 'Ceftrilax 250',
          manufacturer: 'Kaveri Formulations Pvt. Ltd.',
          expiryDateText: '11/2028',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.nearMatch);
      expect(
        result.primaryCandidate?.expiryDetail.quality,
        FieldMatchQuality.mismatch,
      );
    });

    test('returns NEAR MATCH (never MATCH) for OCR look-alike confusion', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'VNDOB12',
          medicineName: 'Paratab Plus',
          manufacturer: 'Vindhya Remedies Ltd',
          expiryDateText: '08/2027',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.nearMatch);
      expect(
        result.primaryCandidate?.batchDetail.quality,
        FieldMatchQuality.ocrConfused,
      );
    });

    test('returns NEAR MATCH (never MATCH) for fuzzy-only batch typo', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'KVR-2409B',
          medicineName: 'Ceftrilax 250',
          manufacturer: 'Kaveri Formulations Pvt. Ltd.',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.nearMatch);
      expect(
        result.primaryCandidate?.batchDetail.quality,
        FieldMatchQuality.fuzzy,
      );
    });

    test('returns NOT LISTED for unrelated batch and never claims safe/approved', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(
          batchNumber: 'ZZZ-9999X',
          medicineName: 'Completely Different Med',
          manufacturer: 'Other Labs',
        ),
        records: testRecords,
        datasetVersion: 'test-2026-11',
        isSampleDataset: true,
      );

      expect(result.status, VerificationStatus.notListed);
      expect(result.primaryCandidate, isNull);
      expect(result.explanation, contains('NOT LISTED does NOT mean'));
      expect(
        result.nextSteps.any((s) => s.toLowerCase().contains('pharmacist')),
        isTrue,
      );
    });

    test('returns NOT LISTED gracefully when local database has zero records', () {
      final result = engine.verify(
        query: const MedicineVerificationQuery(batchNumber: 'KVR-2409A'),
        records: const [],
        datasetVersion: 'none',
        isSampleDataset: false,
      );

      expect(result.status, VerificationStatus.notListed);
      expect(result.totalRecordsChecked, 0);
      expect(result.explanation.toLowerCase(), contains('no records'));
    });
  });

  group('Offline SQLite AlertDatabaseRepository & monthly update readiness', () {
    late AppDatabase db;
    late AlertDatabaseRepository repo;
    late BatchVerificationService service;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = AlertDatabaseRepository(database: db);
      service = BatchVerificationService(repository: repo);
    });

    tearDown(() async {
      await db.close();
    });

    test('seeds existing sample alerts offline marked as isSampleData=true', () async {
      final alerts = await repo.getAllAlerts();
      final info = await repo.getDatasetInfo();

      expect(alerts, isNotEmpty);
      expect(alerts.every((a) => a.isSampleData), isTrue);
      expect(info.isOfficial, isFalse);
      expect(info.recordCount, alerts.length);
    });

    test('verifies against offline SQLite records without internet', () async {
      final result = await service.verifyOffline(
        const MedicineVerificationQuery(
          batchNumber: 'KVR-2409A',
          medicineName: 'Ceftrilax 250',
        ),
      );

      expect(result.isOffline, isTrue);
      expect(result.isSampleDataset, isTrue);
      expect(result.status, VerificationStatus.match);
      expect(result.primaryCandidate?.record.batchNumber, 'KVR-2409A');
    });

    test('imports monthly JSON bundle idempotently and can replace sample rows', () async {
      await repo.ensureInitialized();

      final bundle = jsonEncode({
        'version': 'test-bundle-2026-12',
        'sourceLabel': 'Synthetic Offline Bundle (Test Only)',
        'sourceOrganisation': 'Synthetic Test Organisation',
        'datasetMonth': '2026-12',
        'isOfficial': true,
        'notes': 'Unit test bundle import verification',
        'alerts': [
          {
            'alertKey': 'BUNDLE|ABC-101',
            'medicineName': 'Test Tablet 100',
            'manufacturer': 'Test Labs Pvt Ltd',
            'batchNumber': 'ABC-101',
            'expiryDate': '09/2027',
            'alertType': 'NSQ',
            'alertDate': '2026-12-01',
            'sourceDocument': 'Synthetic Monthly Fixture',
            'additionalInfo': 'Dissolution test fixture',
          },
        ],
      });

      final importedCount = await repo.importMonthlyJsonBundle(
        bundle,
        replaceSampleData: true,
      );
      expect(importedCount, 1);

      // Re-importing same bundle must stay idempotent (no duplicate rows).
      await repo.importMonthlyJsonBundle(bundle);
      final alerts = await repo.getAllAlerts();
      expect(alerts.length, 1);
      expect(alerts.first.batchNumber, 'ABC-101');
      expect(alerts.first.isSampleData, isFalse);

      final info = await repo.getDatasetInfo();
      expect(info.version, 'test-bundle-2026-12');
      expect(info.isOfficial, isTrue);

      final mismatchMfg = await service.verifyOffline(
        const MedicineVerificationQuery(
          batchNumber: 'ABC-101',
          medicineName: 'Test Tablet 100',
          manufacturer: 'Different Labs',
        ),
      );
      expect(mismatchMfg.status, VerificationStatus.nearMatch);
    });

    test('rejects malformed monthly JSON bundle', () async {
      expect(
        () => repo.importMonthlyJsonBundle('{"version": "v1"}'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
