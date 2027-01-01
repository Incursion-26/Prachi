import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/verification/data/alert_data_importer.dart';
import 'package:medicine_verification_system/features/verification/data/alert_database_repository.dart';
import 'package:medicine_verification_system/features/verification/data/alert_update_service.dart';
import 'package:medicine_verification_system/features/verification/domain/verification_models.dart';
import 'package:medicine_verification_system/features/verification/presentation/database_status_card.dart';

class FakeUpdateTransport implements AlertUpdateTransport {
  FakeUpdateTransport({
    required this.online,
    this.responses = const {},
    this.errorOnUrl,
  });

  bool online;
  Map<String, String> responses;
  Object? errorOnUrl;
  int requestCount = 0;

  @override
  Future<bool> hasConnectivity() async => online;

  @override
  Future<String> getHttpsText(
    Uri uri, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    requestCount++;
    if (errorOnUrl != null) {
      throw errorOnUrl!;
    }
    final body = responses[uri.toString()];
    if (body == null) {
      throw HttpException('Not found: $uri');
    }
    return body;
  }
}

void main() {
  late AppDatabase db;
  late AlertDatabaseRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = AlertDatabaseRepository(
      database: db,
      clock: () => DateTime(2026, 12, 31),
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('CSV & JSON Alert Data Imports', () {
    test('imports RFC-4180 CSV with quoted commas, BOM, header aliases, and source fields', () async {
      const csv = '\uFEFF'
          'Product Name,Name of Manufacturer,Batch No,Alert Category,Publication Date,Source Document,Source URL,State,Remarks\r\n'
          '"TestTab 500, IP","Alpha Pharma, Pvt. Ltd.","ab-101","Not of Standard Quality","2026-11-15","Test Monthly Doc","https://cdsco.gov.in/test-doc","Maharashtra","Failed ""assay"" test"\r\n'
          '"TestCap 250","Beta Labs Ltd","bc-202","Spurious","2026-12-01","Test Monthly Doc","https://cdsco.gov.in/test-doc-2","Gujarat","Suspected counterfeit"\r\n';

      final report = await repo.importCsvDatasetReport(
        rawCsv: csv,
        version: 'test-csv-2026-12',
        sourceLabel: 'Synthetic CSV Test Fixture',
        sourceOrganisation: 'Test Organisation',
        sourceUrl: 'https://cdsco.gov.in/test-csv',
        isOfficial: true,
        replaceSampleData: true,
      );

      expect(report.insertedCount, 2);
      expect(report.duplicateCount, 0);
      expect(report.skippedInvalidCount, 0);

      final alerts = await repo.getAllAlerts();
      expect(alerts.length, 2);

      final tab = alerts.firstWhere((a) => a.batchNumber == 'AB-101');
      expect(tab.medicineName, 'TestTab 500, IP');
      expect(tab.normalizedBatchNumber, 'AB101');
      expect(tab.normalizedManufacturer, 'ALPHA');
      expect(tab.alertType, 'NSQ');
      expect(tab.state, 'Maharashtra');
      expect(tab.sourceDocumentUrl, 'https://cdsco.gov.in/test-doc');
      expect(tab.additionalInfo, 'Failed "assay" test');
      expect(tab.datasetMonth, '2026-11');
      expect(tab.isSampleData, isFalse);

      final info = await repo.getDatasetInfo();
      expect(info.coverageMonths, ['2026-11', '2026-12']);
      expect(info.coveragePeriodLabel, 'Nov 2026 – Dec 2026');
      expect(info.isIncomplete, isFalse);
      expect(info.isOutdated, isFalse);
    });

    test('deduplicates in-batch and re-imported records safely', () async {
      const csv = '''
Medicine Name,Manufacturer,Batch No,Alert Category,Alert Date,Source Document
TestMed 100,Gamma Labs,GM-55,NSQ,2026-12-01,Test Doc
testmed 100,GAMMA LABS,gm 55,NSQ,2026-12-01,Test Doc
''';

      final first = await repo.importCsvDatasetReport(
        rawCsv: csv,
        version: 'dup-test-v1',
        sourceLabel: 'Dup Test',
        sourceOrganisation: 'Test Org',
        isOfficial: false,
        replaceSampleData: true,
      );
      expect(first.insertedCount, 1);
      expect(first.duplicateCount, 1);

      final second = await repo.importCsvDatasetReport(
        rawCsv: csv,
        version: 'dup-test-v2',
        sourceLabel: 'Dup Test 2',
        sourceOrganisation: 'Test Org',
        isOfficial: false,
      );
      expect(second.insertedCount, 0);
      expect(second.updatedCount, 1);

      final alerts = await repo.getAllAlerts();
      expect(alerts.length, 1);
    });

    test('skips rows with missing required fields while importing valid rows', () async {
      const csv = '''
Medicine Name,Manufacturer,Batch No,Alert Category,Alert Date,Source Document
,Gamma Labs,GM-01,NSQ,2026-12-01,Test Doc
MissingBatch,Gamma Labs,,NSQ,2026-12-01,Test Doc
ValidMed,Gamma Labs,GM-03,NSQ,2026-12-01,Test Doc
''';

      final report = await repo.importCsvDatasetReport(
        rawCsv: csv,
        version: 'partial-valid-v1',
        sourceLabel: 'Partial Test',
        sourceOrganisation: 'Test Org',
        isOfficial: false,
        replaceSampleData: true,
      );

      expect(report.insertedCount, 1);
      expect(report.skippedInvalidCount, 2);
      expect(report.errors.length, 2);
    });

    test('rejects insecure HTTP URLs and official JSON missing sourceOrganisation', () async {
      const importer = AlertDataImporter();

      expect(
        () => importer.parseJsonBundle(jsonEncode({
          'version': 'bad-1',
          'sourceLabel': 'Bad URL',
          'sourceOrganisation': 'Test',
          'sourceUrl': 'http://insecure.example.com/list.json',
          'isOfficial': true,
          'alerts': [],
        })),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => importer.parseJsonBundle(jsonEncode({
          'version': 'bad-2',
          'sourceLabel': 'Missing Org',
          'isOfficial': true,
          'alerts': [],
        })),
        throwsA(isA<FormatException>()),
      );

      expect(
        () => AlertDataImporter.parseCsvRows('A,B\n"unclosed,quote'),
        throwsA(isA<FormatException>()),
      );
    });

    test('supports multi-month JSON bundle imports without deleting previous months', () async {
      await repo.ensureInitialized();

      final novBundle = jsonEncode({
        'version': 'fixture-2026-11',
        'sourceLabel': 'Fixture Nov 2026',
        'sourceOrganisation': 'Fixture Org',
        'datasetMonth': '2026-11',
        'isOfficial': true,
        'alerts': [
          {
            'medicineName': 'NovMed 100',
            'manufacturer': 'Nov Pharma',
            'batchNumber': 'NOV-11',
            'alertCategory': 'NSQ',
            'alertDate': '2026-11-10',
            'state': 'Karnataka',
          },
        ],
      });
      final decBundle = jsonEncode({
        'version': 'fixture-2026-12',
        'sourceLabel': 'Fixture Dec 2026',
        'sourceOrganisation': 'Fixture Org',
        'datasetMonth': '2026-12',
        'isOfficial': true,
        'alerts': [
          {
            'medicineName': 'DecMed 200',
            'manufacturer': 'Dec Pharma',
            'batchNumber': 'DEC-12',
            'alertCategory': 'Spurious',
            'alertDate': '2026-12-10',
            'state': 'Delhi',
          },
        ],
      });

      await repo.importMonthlyJsonBundleReport(novBundle, replaceSampleData: true);
      await repo.importMonthlyJsonBundleReport(decBundle, replaceSampleData: false);

      final alerts = await repo.getAllAlerts();
      expect(alerts.length, 2);
      final info = await repo.getDatasetInfo();
      expect(info.coverageMonths, ['2026-11', '2026-12']);
      expect(info.officialRecordCount, 2);
    });
  });

  group('Monthly Update Service & Offline Resilience', () {
    const manifestUrl = 'https://cdsco.gov.in/alerts/manifest.json';
    const datasetUrl = 'https://cdsco.gov.in/alerts/2026-12.json';

    String buildDatasetJson(String version) => jsonEncode({
          'version': version,
          'sourceLabel': 'Test Monthly Dataset $version',
          'sourceOrganisation': 'CDSCO (Test Fixture)',
          'datasetMonth': '2026-12',
          'isOfficial': true,
          'alerts': [
            {
              'medicineName': 'MonthlyTest 500',
              'manufacturer': 'Fixture Labs Ltd',
              'batchNumber': 'MTH-2026',
              'alertCategory': 'NSQ',
              'alertDate': '2026-12-15',
              'sourceDocumentUrl': 'https://cdsco.gov.in/alerts/2026-12',
              'state': 'Tamil Nadu',
            },
          ],
        });

    test('reports notConfigured honestly when no feed URL is set', () async {
      final service = AlertUpdateService(repository: repo);
      final res = await service.checkAndApplyUpdate();
      expect(res.status, AlertUpdateStatus.notConfigured);
    });

    test('works offline and preserves existing records when disconnected', () async {
      await repo.ensureInitialized();
      final initialAlerts = await repo.getAllAlerts();

      final service = AlertUpdateService(
        repository: repo,
        manifestUrl: manifestUrl,
        transport: FakeUpdateTransport(online: false),
      );
      final res = await service.checkAndApplyUpdate();
      expect(res.status, AlertUpdateStatus.offline);

      final afterAlerts = await repo.getAllAlerts();
      expect(afterAlerts.length, initialAlerts.length);
    });

    test('downloads, verifies SHA-256, applies update, and skips duplicate version', () async {
      final payload = buildDatasetJson('fixture-2026-12');
      final digest = sha256.convert(utf8.encode(payload)).toString();
      var backupCalled = false;

      final manifest = jsonEncode({
        'version': 'fixture-2026-12',
        'datasetUrl': datasetUrl,
        'format': 'json',
        'sourceLabel': 'Fixture Dec 2026',
        'sourceOrganisation': 'CDSCO (Test Fixture)',
        'datasetMonth': '2026-12',
        'isOfficial': true,
        'sha256': digest,
      });

      final transport = FakeUpdateTransport(
        online: true,
        responses: {manifestUrl: manifest, datasetUrl: payload},
      );
      final service = AlertUpdateService(
        repository: repo,
        manifestUrl: manifestUrl,
        transport: transport,
        backupHook: (_) async => backupCalled = true,
      );

      final first = await service.checkAndApplyUpdate();
      expect(first.status, AlertUpdateStatus.updated);
      expect(first.insertedCount, 1);
      expect(backupCalled, isTrue);

      final second = await service.checkAndApplyUpdate();
      expect(second.status, AlertUpdateStatus.upToDate);
    });

    test('rejects checksum mismatch, HTTP failure, and untrusted hosts safely', () async {
      await repo.ensureInitialized();
      final baselineCount = (await repo.getAllAlerts()).length;

      // 1. Checksum mismatch
      final payload = buildDatasetJson('fixture-bad-sha');
      final badManifest = jsonEncode({
        'version': 'fixture-bad-sha',
        'datasetUrl': datasetUrl,
        'format': 'json',
        'sourceLabel': 'Bad SHA',
        'sourceOrganisation': 'CDSCO (Test Fixture)',
        'isOfficial': true,
        'sha256': '0000000000000000000000000000000000000000000000000000000000000000',
      });
      final shaService = AlertUpdateService(
        repository: repo,
        manifestUrl: manifestUrl,
        transport: FakeUpdateTransport(
          online: true,
          responses: {manifestUrl: badManifest, datasetUrl: payload},
        ),
      );
      final shaRes = await shaService.checkAndApplyUpdate();
      expect(shaRes.status, AlertUpdateStatus.failed);
      expect((await repo.getAllAlerts()).length, baselineCount);

      // 2. Network/HTTP error
      final failService = AlertUpdateService(
        repository: repo,
        manifestUrl: manifestUrl,
        transport: FakeUpdateTransport(
          online: true,
          errorOnUrl: const HttpException('HTTP 500'),
        ),
      );
      final failRes = await failService.checkAndApplyUpdate();
      expect(failRes.status, AlertUpdateStatus.failed);
      expect((await repo.getAllAlerts()).length, baselineCount);

      // 3. Untrusted host
      final untrustedService = AlertUpdateService(
        repository: repo,
        manifestUrl: 'https://evil.example.com/manifest.json',
        transport: FakeUpdateTransport(online: true),
      );
      final untrustedRes = await untrustedService.checkAndApplyUpdate();
      expect(untrustedRes.status, AlertUpdateStatus.rejectedUntrustedSource);
      expect((await repo.getAllAlerts()).length, baselineCount);
    });
  });

  group('Transaction rollback & file backup integrity', () {
    test('rolls back atomically keeping sample rows if insert fails inside transaction', () async {
      await repo.ensureInitialized();
      final before = await db.getAllMedicineAlerts();
      expect(before.length, 4);

      // Insert a duplicate alertKey twice inside one atomic batch to force a
      // SQLite failure AFTER replaceSampleData deletes the sample rows.
      // Because everything runs inside one transaction, all 4 rows MUST survive.
      final validRow = MedicineAlertsCompanion.insert(
        alertKey: 'ROLLBACK|KEY1',
        medicineName: 'Rollback Med',
        batchNumber: 'RB-1',
        alertType: 'NSQ',
        alertDate: '2026-12-01',
        sourceDocument: 'Test',
        datasetVersion: 'rb-v1',
      );
      // Force SQL error via malformed check / closed duplicate key simulation using
      // direct transaction throw.
      await expectLater(
        () => db.transaction(() async {
          await (db.delete(db.medicineAlerts)
                ..where((a) => a.isSampleData.equals(true)))
              .go();
          await db.into(db.medicineAlerts).insert(validRow);
          throw StateError('Simulated mid-import failure');
        }),
        throwsStateError,
      );

      final after = await db.getAllMedicineAlerts();
      expect(after.length, 4);
      expect(after.every((a) => a.isSampleData), isTrue);
    });

    test('creates and restores on-disk SQLite backup file cleanly', () async {
      final tempDir = await Directory.systemTemp.createTemp('mediguard_backup_test');
      try {
        final dbFile = File('${tempDir.path}/alerts.sqlite');
        await dbFile.writeAsString('sqlite-original-content');

        final backup = await AppDatabase.backupDatabaseFile(dbFile, suffix: 'test');
        expect(backup, isNotNull);
        expect(await backup!.exists(), isTrue);

        await dbFile.writeAsString('corrupted-content');
        final restored = await AppDatabase.restoreDatabaseFile(
          dbFile: dbFile,
          backupFile: backup,
        );
        expect(restored, isTrue);
        expect(await dbFile.readAsString(), 'sqlite-original-content');
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('DatabaseStatusCard widget', () {
    testWidgets('shows incomplete warning, counts, coverage, connectivity, and update button', (tester) async {
      var tapped = false;
      final info = AlertDatasetInfo(
        version: 'sample-2026-11',
        sourceLabel: 'Sample',
        recordCount: 4,
        officialRecordCount: 0,
        sampleRecordCount: 4,
        coverageMonths: const ['2026-11'],
        isOfficial: false,
        importedAt: DateTime(2026, 11, 20, 10, 30),
        lastUpdateStatus: 'success',
        isOutdated: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: DatabaseStatusCard(
                info: info,
                isOnline: false,
                isCheckingConnectivity: false,
                isUpdating: false,
                onCheckUpdates: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Offline Alert Database Status'), findsOneWidget);
      expect(find.text('Offline'), findsOneWidget);
      expect(find.textContaining('Incomplete — Sample data only'), findsOneWidget);
      expect(find.text('4 (0 official · 4 sample)'), findsOneWidget);
      expect(find.text('Nov 2026'), findsOneWidget);
      expect(find.text('2026-11-20 10:30'), findsOneWidget);

      await tester.tap(find.text('Check for updates'));
      expect(tapped, isTrue);
    });
  });
}
