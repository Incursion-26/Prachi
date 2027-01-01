import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/localization/app_language.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:medicine_verification_system/features/history/data/verification_history_repository.dart';
import 'package:medicine_verification_system/features/history/data/verification_report_pdf_generator.dart';
import 'package:medicine_verification_system/features/history/presentation/verification_history_screen.dart';
import 'package:medicine_verification_system/features/history/presentation/verification_report_detail_screen.dart';
import 'package:medicine_verification_system/features/verification/domain/verification_models.dart';
import 'package:path/path.dart' as p;
import 'package:syncfusion_flutter_pdf/pdf.dart';

bool _hasDevanagari(String text) => RegExp(r'[\u0900-\u097F]').hasMatch(text);

MedicineVerificationResult _buildResult({
  required VerificationStatus status,
  required String batchNumber,
  String medicineName = 'Paracetamol 500mg',
  String manufacturer = 'Test Pharma Pvt Ltd',
  String mfgDateText = '01/2026',
  String expiryDateText = '12/2028',
  String explanation = 'Explanation text',
  DateTime? checkedAt,
  MedicineAlertRecord? record,
  bool isSample = false,
}) {
  AlertMatchCandidate? candidate;
  if (record != null) {
    final detail = FieldMatchDetail(
      fieldName: 'Batch number',
      inputValue: batchNumber,
      recordValue: record.batchNumber,
      quality: status == VerificationStatus.match
          ? FieldMatchQuality.exact
          : FieldMatchQuality.fuzzy,
      similarity: status == VerificationStatus.match ? 1.0 : 0.78,
      explanation: 'Compared normalized batch numbers.',
    );
    candidate = AlertMatchCandidate(
      record: record,
      batchDetail: detail,
      medicineDetail: detail,
      manufacturerDetail: detail,
      expiryDetail: detail,
      overallScore: status == VerificationStatus.match ? 1.0 : 0.78,
      isFuzzyOrOcrOnly: status != VerificationStatus.match,
      summaryReason: explanation,
    );
  }
  return MedicineVerificationResult(
    status: status,
    query: MedicineVerificationQuery(
      batchNumber: batchNumber,
      medicineName: medicineName,
      manufacturer: manufacturer,
      mfgDateText: mfgDateText,
      expiryDateText: expiryDateText,
    ),
    primaryCandidate: candidate,
    explanation: explanation,
    nextSteps: const ['Verify with pharmacist'],
    datasetVersion: '2026-12',
    totalRecordsChecked: 10,
    isSampleDataset: isSample,
    checkedAt: checkedAt ?? DateTime(2027, 1, 1, 10, 30),
  );
}

void main() {
  group('VerificationHistoryRepository & SQLite persistence', () {
    late AppDatabase db;
    late VerificationHistoryRepository repo;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = VerificationHistoryRepository(database: db);
    });

    tearDown(() async {
      await db.close();
    });

    test('saves verification history and prevents duplicates within 60 seconds',
        () async {
      final baseTime = DateTime(2027, 1, 1, 10, 0, 0);
      final alert = const MedicineAlertRecord(
        alertKey: 'CDSCO|NSQ-991|PARA',
        medicineName: 'Paracetamol 500mg',
        manufacturer: 'Test Pharma Pvt Ltd',
        batchNumber: 'NSQ-991',
        alertType: 'NSQ',
        alertDate: '2026-12-15',
        sourceDocument: 'CDSCO NSQ List Dec 2026',
        sourceOrganisation: 'CDSCO',
        sourceDocumentUrl: 'https://cdsco.gov.in/nsq-dec-2026.pdf',
        datasetVersion: '2026-12',
      );

      final firstId = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.match,
          batchNumber: 'NSQ-991',
          checkedAt: baseTime,
          record: alert,
        ),
        ocrRawText: 'BATCH NO: NSQ-991 EXP 12/2028',
        alertLastUpdatedAt: DateTime(2026, 12, 20),
      );

      // Same batch/medicine/status 30 seconds later -> deduplicated.
      final duplicateId = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.match,
          batchNumber: 'nsq-991',
          checkedAt: baseTime.add(const Duration(seconds: 30)),
          record: alert,
        ),
      );
      expect(duplicateId, firstId);

      // Different status within 60s -> stored as a distinct row.
      final diffStatusId = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.nearMatch,
          batchNumber: 'NSQ-991',
          checkedAt: baseTime.add(const Duration(seconds: 40)),
          record: alert,
        ),
      );
      expect(diffStatusId, isNot(firstId));

      // Same status after 60s -> stored as a new verification event.
      final laterId = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.match,
          batchNumber: 'NSQ-991',
          checkedAt: baseTime.add(const Duration(seconds: 95)),
          record: alert,
        ),
      );
      expect(laterId, isNot(firstId));

      final rows = await repo.getAll(newestFirst: true);
      expect(rows.length, 3);
      expect(rows.first.id, laterId);
      expect(rows.last.id, firstId);
      expect(rows.last.sourceOrganisation, 'CDSCO');
      expect(rows.last.sourceDocument, 'CDSCO NSQ List Dec 2026');
      expect(rows.last.ocrRawText, 'BATCH NO: NSQ-991 EXP 12/2028');
      expect(rows.last.alertLastUpdatedAt, isNotNull);
    });

    test('handles missing medicine fields without inventing values', () async {
      final id = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.notListed,
          batchNumber: 'UNKNOWN-01',
          medicineName: '',
          manufacturer: '',
          mfgDateText: '',
          expiryDateText: '',
        ),
      );
      final saved = await repo.getById(id);
      expect(saved, isNotNull);
      expect(saved!.batchNumber, 'UNKNOWN-01');
      expect(saved.medicineName, isEmpty);
      expect(saved.manufacturer, isEmpty);
      expect(saved.mfgDate, isNull);
      expect(saved.expiryDate, isNull);
      expect(saved.sourceDocument, isNull);
      expect(saved.sourceOrganisation, isNull);
    });

    test('persists history across database close and reopen (app restart)',
        () async {
      final tempDir =
          await Directory.systemTemp.createTemp('mediguard_history_test_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File(p.join(tempDir.path, 'history_test.sqlite'));
      final firstSession = AppDatabase(NativeDatabase(dbFile));
      final firstRepo = VerificationHistoryRepository(database: firstSession);

      await firstRepo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.notListed,
          batchNumber: 'PERSIST-77',
          medicineName: 'Amoxicillin 250mg',
          checkedAt: DateTime(2027, 1, 1, 9, 0),
        ),
      );
      await firstSession.close();

      // Reopen fresh instance pointing at the same SQLite file.
      final secondSession = AppDatabase(NativeDatabase(dbFile));
      addTearDown(secondSession.close);
      final secondRepo = VerificationHistoryRepository(database: secondSession);

      final rows = await secondRepo.getAll();
      expect(rows.length, 1);
      expect(rows.single.batchNumber, 'PERSIST-77');
      expect(rows.single.medicineName, 'Amoxicillin 250mg');
      expect(rows.single.status, 'NOT LISTED');
    });

    test('sorts newest and oldest and deletes records cleanly', () async {
      final olderId = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.notListed,
          batchNumber: 'OLD-01',
          checkedAt: DateTime(2026, 11, 1, 8, 0),
        ),
      );
      final newerId = await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.match,
          batchNumber: 'NEW-02',
          checkedAt: DateTime(2027, 1, 1, 12, 0),
        ),
      );

      final newest = await repo.getAll(newestFirst: true);
      expect(newest.map((e) => e.id).toList(), [newerId, olderId]);

      final oldest = await repo.getAll(newestFirst: false);
      expect(oldest.map((e) => e.id).toList(), [olderId, newerId]);

      await repo.deleteById(olderId);
      final afterDelete = await repo.getAll();
      expect(afterDelete.map((e) => e.id).toList(), [newerId]);
    });
  });

  group('Localization & status explanation safety checks', () {
    test('EN, HI, MR explain statuses honestly and use distinct Devanagari',
        () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final hi = await AppLocalizations.delegate.load(const Locale('hi'));
      final mr = await AppLocalizations.delegate.load(const Locale('mr'));

      // EN NOT LISTED must never claim safe or approved.
      final notListedEn = en.historyExplainNotListed.toLowerCase();
      expect(notListedEn, contains('does not'));
      expect(notListedEn, contains('safe'));
      expect(notListedEn, contains('approved'));
      expect(en.historyPdfDisclaimer.toLowerCase(), contains('not a certificate'));

      // Devanagari script checks and distinctness between Hindi & Marathi.
      expect(_hasDevanagari(hi.historyScreenTitle), isTrue);
      expect(_hasDevanagari(mr.historyScreenTitle), isTrue);
      expect(hi.historyScreenTitle, isNot(mr.historyScreenTitle));
      expect(_hasDevanagari(hi.historyExplainMatch), isTrue);
      expect(_hasDevanagari(mr.historyExplainMatch), isTrue);
      expect(hi.historyExplainMatch, isNot(mr.historyExplainMatch));
      expect(_hasDevanagari(hi.historyExplainNearMatch), isTrue);
      expect(_hasDevanagari(mr.historyExplainNearMatch), isTrue);
      expect(_hasDevanagari(hi.historyExplainNotListed), isTrue);
      expect(_hasDevanagari(mr.historyExplainNotListed), isTrue);
      expect(_hasDevanagari(hi.historyPdfDisclaimer), isTrue);
      expect(_hasDevanagari(mr.historyPdfDisclaimer), isTrue);
    });
  });

  group('VerificationReportPdfGenerator', () {
    test('generates valid PDF with MediGuard details, source, and disclaimer',
        () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final entry = VerificationHistoryData(
        id: 7,
        medicineName: 'Cefixime 200mg',
        manufacturer: 'Omega Labs Ltd',
        batchNumber: 'CFX-404',
        mfgDate: '02/2026',
        expiryDate: '01/2028',
        status: 'MATCH',
        explanation: 'Exact batch and medicine match found.',
        ocrRawText: 'B.NO: CFX-404 EXP 01/2028',
        alertType: 'NSQ',
        alertDate: '2026-12-10',
        sourceDocument: 'CDSCO NSQ Monthly Alert Dec 2026',
        sourceOrganisation: 'CDSCO',
        sourceDocumentUrl: 'https://cdsco.gov.in/alerts/dec2026.pdf',
        alertDatasetVersion: '2026-12',
        alertLastUpdatedAt: DateTime(2026, 12, 12),
        isSampleAlert: false,
        verifiedAt: DateTime(2027, 1, 1, 11, 15),
      );

      const generator = VerificationReportPdfGenerator();
      final pdf = await generator.generateReportPdf(
        entry: entry,
        l10n: en,
        localeCode: 'en',
      );

      expect(pdf.usedEnglishFallback, isFalse);
      expect(pdf.fileName, endsWith('.pdf'));
      expect(pdf.bytes.length, greaterThan(500));
      // PDF magic header "%PDF-".
      expect(String.fromCharCodes(pdf.bytes.sublist(0, 5)), '%PDF-');

      final loaded = PdfDocument(inputBytes: Uint8List.fromList(pdf.bytes));
      try {
        final extracted = PdfTextExtractor(loaded).extractText();
        expect(extracted, contains('MediGuard'));
        expect(extracted, contains('Cefixime 200mg'));
        expect(extracted, contains('CFX-404'));
        expect(extracted, contains('Omega Labs Ltd'));
        expect(extracted, contains('MATCH'));
        expect(extracted, contains('CDSCO NSQ Monthly Alert Dec 2026'));
        expect(extracted, contains('CDSCO'));
        expect(extracted.toLowerCase(), contains('not a certificate'));
      } finally {
        loaded.dispose();
      }
    });

    test('falls back cleanly to English PDF labels for Hindi/Marathi without TTF font',
        () async {
      final hi = await AppLocalizations.delegate.load(const Locale('hi'));
      final mr = await AppLocalizations.delegate.load(const Locale('mr'));
      final entry = VerificationHistoryData(
        id: 8,
        medicineName: 'Azithromycin 500mg',
        manufacturer: '',
        batchNumber: 'AZ-009',
        mfgDate: '',
        expiryDate: '',
        status: 'NOT LISTED',
        explanation: 'No match found.',
        ocrRawText: '',
        alertDatasetVersion: '2026-12',
        isSampleAlert: false,
        verifiedAt: DateTime(2027, 1, 1, 14, 0),
      );

      const generator = VerificationReportPdfGenerator();
      final hiPdf = await generator.generateReportPdf(
        entry: entry,
        l10n: hi,
        localeCode: 'hi',
      );
      final mrPdf = await generator.generateReportPdf(
        entry: entry,
        l10n: mr,
        localeCode: 'mr',
      );

      expect(hiPdf.usedEnglishFallback, isTrue);
      expect(mrPdf.usedEnglishFallback, isTrue);
      expect(String.fromCharCodes(hiPdf.bytes.sublist(0, 5)), '%PDF-');
      expect(String.fromCharCodes(mrPdf.bytes.sublist(0, 5)), '%PDF-');
    });
  });

  group('VerificationHistoryScreen & ReportDetailScreen widget tests', () {
    Widget wrap(AppDatabase db, Widget child, {AppLanguage lang = AppLanguage.english}) {
      return ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: Locale(lang.code),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );
    }

    testWidgets('shows empty state cleanly on 360x800 phone width',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await tester.pumpWidget(wrap(db, const VerificationHistoryScreen()));
      await tester.pumpAndSettle();

      expect(find.text('No verification records saved yet.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'searches, filters by status, sorts, and opens detailed report without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = VerificationHistoryRepository(database: db);

      await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.match,
          batchNumber: 'BAD-101',
          medicineName: 'Dolo 650',
          checkedAt: DateTime(2027, 1, 1, 12, 0),
          record: const MedicineAlertRecord(
            alertKey: 'CDSCO|BAD-101|DOLO',
            medicineName: 'Dolo 650',
            manufacturer: 'Sample Mfg',
            batchNumber: 'BAD-101',
            alertType: 'NSQ',
            alertDate: '2026-12-01',
            sourceDocument: 'CDSCO Alert Bulletin',
            sourceOrganisation: 'CDSCO',
            datasetVersion: '2026-12',
          ),
        ),
        ocrRawText: 'DOLO 650 BATCH BAD-101',
      );
      await repo.recordVerificationResult(
        _buildResult(
          status: VerificationStatus.notListed,
          batchNumber: 'CLR-202',
          medicineName: 'Cetirizine 10mg',
          checkedAt: DateTime(2026, 12, 15, 9, 0),
        ),
      );

      await tester.pumpWidget(wrap(db, const VerificationHistoryScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Dolo 650'), findsOneWidget);
      expect(find.text('Cetirizine 10mg'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Filter by MATCH.
      await tester.tap(find.widgetWithText(ChoiceChip, 'MATCH'));
      await tester.pumpAndSettle();
      expect(find.text('Dolo 650'), findsOneWidget);
      expect(find.text('Cetirizine 10mg'), findsNothing);

      // Clear filter via All, then search by batch number.
      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'CLR-202');
      await tester.pumpAndSettle();
      expect(find.text('Cetirizine 10mg'), findsOneWidget);
      expect(find.text('Dolo 650'), findsNothing);

      // Reset search and open Dolo 650 detailed report.
      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dolo 650'));
      await tester.pumpAndSettle();

      expect(find.byType(VerificationReportDetailScreen), findsOneWidget);
      expect(find.text('Verification report'), findsOneWidget);
      expect(find.text('CDSCO Alert Bulletin'), findsOneWidget);
      expect(find.text('Export & share PDF report'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
