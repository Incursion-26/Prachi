import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:medicine_verification_system/features/verification/data/alert_database_repository.dart';
import 'package:medicine_verification_system/features/verification/data/cdsco_pdf_alert_parser.dart';
import 'package:medicine_verification_system/features/verification/data/pdf_alert_import_service.dart';
import 'package:medicine_verification_system/features/verification/domain/verification_models.dart';
import 'package:medicine_verification_system/features/verification/presentation/pdf_import_summary_screen.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

Uint8List _buildTabularPdf({
  required String title,
  required String subtitle,
  required List<List<String>> rows,
  bool includeSecondPage = false,
  List<List<String>> secondPageRows = const [],
}) {
  final document = PdfDocument();
  final headerFont = PdfStandardFont(PdfFontFamily.helvetica, 11, style: PdfFontStyle.bold);
  final bodyFont = PdfStandardFont(PdfFontFamily.helvetica, 8);
  final cellFont = PdfStandardFont(PdfFontFamily.helvetica, 7);

  void drawPage({
    required PdfPage page,
    required String pageTitle,
    required String pageSubtitle,
    required List<List<String>> pageRows,
    required String footer,
  }) {
    final g = page.graphics;
    final pageWidth = page.getClientSize().width;
    g.drawString(pageTitle, headerFont, bounds: Rect.fromLTWH(0, 0, pageWidth, 18));
    g.drawString(pageSubtitle, bodyFont, bounds: Rect.fromLTWH(0, 20, pageWidth, 14));

    final grid = PdfGrid();
    grid.columns.add(count: 8);
    grid.columns[0].width = 28; // Sr No
    grid.columns[1].width = 92; // Name of Drug
    grid.columns[2].width = 58; // Batch No
    grid.columns[3].width = 48; // Mfg Date
    grid.columns[4].width = 48; // Exp Date
    grid.columns[5].width = 96; // Manufacturer
    grid.columns[6].width = 62; // State
    grid.columns[7].width = pageWidth - 432; // Reason for Failure

    final header = grid.headers.add(1)[0];
    header.style.font = PdfStandardFont(PdfFontFamily.helvetica, 7, style: PdfFontStyle.bold);
    header.cells[0].value = 'Sr.No';
    header.cells[1].value = 'Name of Drug';
    header.cells[2].value = 'Batch No.';
    header.cells[3].value = 'Mfg. Date';
    header.cells[4].value = 'Exp. Date';
    header.cells[5].value = 'Manufacturer';
    header.cells[6].value = 'State';
    header.cells[7].value = 'Reason for Failure';

    for (final r in pageRows) {
      final row = grid.rows.add();
      row.style.font = cellFont;
      for (var c = 0; c < r.length && c < 8; c++) {
        row.cells[c].value = r[c];
      }
    }

    grid.draw(page: page, bounds: Rect.fromLTWH(0, 42, pageWidth, 640));
    g.drawString(
      footer,
      bodyFont,
      bounds: Rect.fromLTWH(0, page.getClientSize().height - 18, pageWidth, 16),
    );
  }

  drawPage(
    page: document.pages.add(),
    pageTitle: title,
    pageSubtitle: subtitle,
    pageRows: rows,
    footer: includeSecondPage ? 'Page 1 of 2' : 'Page 1 of 1',
  );

  if (includeSecondPage) {
    drawPage(
      page: document.pages.add(),
      pageTitle: title,
      pageSubtitle: subtitle,
      pageRows: secondPageRows,
      footer: 'Page 2 of 2',
    );
  }

  final bytes = Uint8List.fromList(document.saveSync());
  document.dispose();
  return bytes;
}

Uint8List _buildNarrativeSpuriousPdf() {
  final document = PdfDocument();
  final page = document.pages.add();
  final font = PdfStandardFont(PdfFontFamily.helvetica, 10);
  const text = '''
Central Drugs Standard Control Organisation (CDSCO)
Spurious Drug Alert Circular - November 2026
Date: 18/11/2026

Drug Name: Examplecillin 500mg Capsule
Batch No: SPU2026A
Mfg Date: Oct-2026
Exp Date: Sep-2028
Manufacturer: Alpha Test Labs Pvt Ltd
State: Maharashtra
Reason: Sample declared spurious during regulatory testing

Drug Name: Testmol Syrup 60ml
Batch No: SPU2026B
Exp Date: 2027-08-31
State: Gujarat
Reason: Unauthorized label claim
''';
  page.graphics.drawString(
    text,
    font,
    bounds: Rect.fromLTWH(20, 20, page.getClientSize().width - 40, 600),
  );
  final bytes = Uint8List.fromList(document.saveSync());
  document.dispose();
  return bytes;
}

Uint8List _buildBlankImageOnlyPdf() {
  final document = PdfDocument();
  final page = document.pages.add();
  // Draw a rectangle without any selectable text.
  page.graphics.drawRectangle(
    brush: PdfSolidBrush(PdfColor(200, 200, 200)),
    bounds: const Rect.fromLTWH(10, 10, 200, 200),
  );
  final bytes = Uint8List.fromList(document.saveSync());
  document.dispose();
  return bytes;
}

void main() {
  group('CdscoPdfAlertParser', () {
    const parser = CdscoPdfAlertParser();

    test('parses multi-page NSQ PDF with wrapped cells and mixed date formats', () {
      final bytes = _buildTabularPdf(
        title: 'CDSCO - List of Drugs Declared Not of Standard Quality (NSQ)',
        subtitle: 'Month: November 2026 | Publication Date: 2026-11-20',
        rows: [
          [
            '1',
            'Paracetamol Tablets IP 500 mg (Test Entry Long Name)',
            'NSQ2601A',
            '01/2026',
            '12/2027',
            'Sample Pharma Manufacturing Pvt Ltd, Himachal',
            'Maharashtra',
            'Dissolution failed',
          ],
          [
            '2',
            'Amoxicillin Capsules IP 250 mg',
            'NSQ2602B',
            'Feb-2026',
            '31/01/2028',
            'Demo Med Labs Ltd',
            'Delhi',
            'Assay below limit',
          ],
          // Duplicate of row 1 inside the same PDF
          [
            '3',
            'Paracetamol Tablets IP 500 mg (Test Entry Long Name)',
            'NSQ2601A',
            '01/2026',
            '12/2027',
            'Sample Pharma Manufacturing Pvt Ltd, Himachal',
            'Maharashtra',
            'Dissolution failed',
          ],
        ],
        includeSecondPage: true,
        secondPageRows: [
          [
            '4',
            'Metformin SR 500mg',
            'NSQ2604D',
            '2026-03-10',
            '02/28',
            'Unit Test Healthcare',
            'Karnataka',
            'Description failed',
          ],
          // Missing batch number -> MUST go to needsReviewRecords, never invented!
          [
            '5',
            'Cefixime Oral Suspension',
            '',
            '04/2026',
            '03/2028',
            'Beta Test Pharma',
            'Tamil Nadu',
            'pH failed',
          ],
        ],
      );

      final report = parser.parseBytes(bytes, fileName: 'cdsco_nsq_2026_11.pdf');

      expect(report.pageCount, 2);
      expect(report.detectedCategory, 'NSQ');
      expect(report.detectedReportingMonth, '2026-11');
      expect(report.detectedPublicationDate, '2026-11-20');
      expect(report.detectedSourceOrganisation, 'CDSCO');
      expect(report.isScannedImageOnly, isFalse);

      expect(report.readyRecords.length, 3);
      expect(report.duplicateRecords.length, 1);
      expect(report.needsReviewRecords.length, 1);

      final first = report.readyRecords.first;
      expect(first.batchNumber, 'NSQ2601A');
      expect(first.medicineName, contains('Paracetamol'));
      expect(first.mfgDate, '01/2026');
      expect(first.expiryDate, '12/2027');
      expect(first.state, 'Maharashtra');

      final second = report.readyRecords[1];
      expect(second.batchNumber, 'NSQ2602B');
      expect(second.mfgDate, '02/2026');
      expect(second.expiryDate, '31/01/2028');

      final third = report.readyRecords[2];
      expect(third.batchNumber, 'NSQ2604D');
      expect(third.mfgDate, '10/03/2026');
      expect(third.expiryDate, '02/2028');

      final missingBatch = report.needsReviewRecords.first;
      expect(missingBatch.batchNumber, isEmpty);
      expect(
        missingBatch.issues.any((i) => i.toLowerCase().contains('missing batch')),
        isTrue,
      );
    });

    test('parses narrative Spurious alert notice via fallback extractor', () {
      final bytes = _buildNarrativeSpuriousPdf();
      final report = parser.parseBytes(bytes, fileName: 'spurious_nov_2026.pdf');

      expect(report.detectedCategory, 'Spurious');
      expect(report.detectedReportingMonth, '2026-11');
      expect(report.detectedPublicationDate, '2026-11-18');
      expect(report.detectedSourceOrganisation, 'CDSCO');

      expect(report.readyRecords.length, 1);
      expect(report.readyRecords.first.batchNumber, 'SPU2026A');
      expect(report.readyRecords.first.alertCategory, 'Spurious');
      expect(report.readyRecords.first.mfgDate, '10/2026');
      expect(report.readyRecords.first.expiryDate, '09/2028');

      // Second notice lacks manufacturer so it is flagged for review.
      expect(report.needsReviewRecords.length, 1);
      expect(report.needsReviewRecords.first.batchNumber, 'SPU2026B');
      expect(report.needsReviewRecords.first.expiryDate, '31/08/2027');
    });

    test('detects image-only PDF without crashing', () {
      final bytes = _buildBlankImageOnlyPdf();
      final report = parser.parseBytes(bytes, fileName: 'scanned_nsq.pdf');
      expect(report.isScannedImageOnly, isTrue);
      expect(report.readyRecords, isEmpty);
      expect(report.warnings, isNotEmpty);
    });

    test('throws FormatException on empty or corrupt bytes', () {
      expect(
        () => parser.parseBytes(Uint8List(0), fileName: 'empty.pdf'),
        throwsFormatException,
      );
      expect(
        () => parser.parseBytes(Uint8List.fromList([1, 2, 3, 4]), fileName: 'bad.pdf'),
        throwsFormatException,
      );
    });

    test('extracts reporting month from underscore filename and text-month header date', () {
      final bytes = _buildTabularPdf(
        title: 'CDSCO Monthly NSQ Alert List',
        subtitle: 'Date: 15 November 2026',
        rows: [
          [
            '1',
            'ShortNameMed',
            'UND2026',
            '01/2026',
            '12/2027',
            'Test Labs',
            'Maharashtra',
            'Failed',
          ],
        ],
      );
      final report = parser.parseBytes(bytes, fileName: 'cdsco_nsq_nov_2026.pdf');
      expect(report.detectedReportingMonth, '2026-11');
      expect(report.detectedPublicationDate, '2026-11-15');
      expect(report.detectedSourceOrganisation, 'CDSCO');
      expect(report.detectedReportingYear, '2026');
      expect(report.detectedDocumentTitle, contains('NSQ'));
    });

    test('extracts embedded PDF title/author without inventing publication date', () {
      final doc = PdfDocument();
      doc.documentInformation.title = 'CDSCO Spurious Medicine Circular';
      doc.documentInformation.author = 'CDSCO';
      final page = doc.pages.add();
      page.graphics.drawString(
        'Drug Name: EmbeddedTest 100mg\nBatch No: EMB2026X\nManufacturer: Alpha Test Labs\n',
        PdfStandardFont(PdfFontFamily.helvetica, 10),
        bounds: const Rect.fromLTWH(10, 10, 400, 120),
      );
      final bytes = Uint8List.fromList(doc.saveSync());
      doc.dispose();

      final report = parser.parseBytes(bytes, fileName: 'notice.pdf');
      expect(report.detectedDocumentTitle, 'CDSCO Spurious Medicine Circular');
      expect(report.detectedSourceOrganisation, 'CDSCO');
      // Must NOT invent today's date from Syncfusion's fallback creationDate!
      expect(report.detectedPublicationDate, isEmpty);
      expect(report.detectedReportingMonth, isEmpty);
      expect(report.detectedReportingYear, isEmpty);
    });

    test('rejects non-batch numbers like dates, placeholders, serials, percentages, licenses, phones', () {
      expect(CdscoPdfAlertParser.validateBatchNumber(''), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('N/A'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('NIL'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('01/2026'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('15-11-2026'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('98.5%'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('M.L. 12345'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('12'), isNotNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('9876543210'), isNotNull);
      // Real alphanumeric batch identifiers pass cleanly.
      expect(CdscoPdfAlertParser.validateBatchNumber('ABC1234'), isNull);
      expect(CdscoPdfAlertParser.validateBatchNumber('NSQ-26/09A'), isNull);
    });

    test('supports alternative table headers (B.No., Mfg. By, Drawn From)', () {
      final doc = PdfDocument();
      final page = doc.pages.add();
      final grid = PdfGrid();
      grid.columns.add(count: 5);
      grid.columns[0].width = 35;
      grid.columns[1].width = 140;
      grid.columns[2].width = 90;
      grid.columns[3].width = 140;
      grid.columns[4].width = 90;
      final hdr = grid.headers.add(1)[0];
      hdr.style.font = PdfStandardFont(PdfFontFamily.helvetica, 8, style: PdfFontStyle.bold);
      hdr.cells[0].value = 'S.No';
      hdr.cells[1].value = 'Product Name';
      hdr.cells[2].value = 'B.No.';
      hdr.cells[3].value = 'Mfg. By';
      hdr.cells[4].value = 'Drawn From';

      final row = grid.rows.add();
      row.style.font = PdfStandardFont(PdfFontFamily.helvetica, 8);
      row.cells[0].value = '1';
      row.cells[1].value = 'AltHeader Tablet 10mg';
      row.cells[2].value = 'ALT9901';
      row.cells[3].value = 'Alt Pharma Ltd';
      row.cells[4].value = 'Maharashtra';

      grid.draw(page: page, bounds: const Rect.fromLTWH(0, 20, 500, 200));
      final bytes = Uint8List.fromList(doc.saveSync());
      doc.dispose();

      final report = parser.parseBytes(bytes, fileName: 'alt_layout.pdf');
      expect(
        report.readyRecords.length,
        1,
        reason:
            'ready=${report.readyRecords.map((r) => '${r.medicineName}|${r.batchNumber}|${r.manufacturer}|${r.state}|${r.issues}').toList()}, '
            'review=${report.needsReviewRecords.map((r) => '${r.medicineName}|${r.batchNumber}|${r.manufacturer}|${r.state}|${r.issues}').toList()}, '
            'failed=${report.failedRows.length}, warnings=${report.warnings}',
      );
      expect(report.readyRecords.first.batchNumber, 'ALT9901');
      expect(report.readyRecords.first.manufacturer, 'Alt Pharma Ltd');
      expect(report.readyRecords.first.state, 'Maharashtra');
    });

    test('normalizes diverse date formats and rejects invalid dates', () {
      expect(CdscoPdfAlertParser.normalizeDateText('2026-11-05'), '05/11/2026');
      expect(CdscoPdfAlertParser.normalizeDateText('05/11/2026'), '05/11/2026');
      expect(CdscoPdfAlertParser.normalizeDateText('Nov-2026'), '11/2026');
      expect(CdscoPdfAlertParser.normalizeDateText('15-Jan-2027'), '15/01/2027');
      expect(CdscoPdfAlertParser.normalizeDateText('08/28'), '08/2028');
      expect(CdscoPdfAlertParser.normalizeDateText('2027-04'), '04/2027');
      expect(CdscoPdfAlertParser.normalizeDateText('32/05/2027'), isNull);
      expect(CdscoPdfAlertParser.normalizeDateText('not-a-date'), isNull);
    });
  });

  group('PDF Import SQLite Integration & Monthly Updates', () {
    late AppDatabase db;
    late AlertDatabaseRepository repo;
    late PdfAlertImportService service;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = AlertDatabaseRepository(database: db);
      service = PdfAlertImportService(repository: repo);
    });

    tearDown(() async {
      await db.close();
    });

    test('imports Month 1 then Month 2 preserving previous month and preventing duplicates', () async {
      final novPdf = _buildTabularPdf(
        title: 'CDSCO NSQ List',
        subtitle: 'November 2026 | Date: 2026-11-15',
        rows: [
          [
            '1',
            'TestPara 500mg',
            'NOV001',
            '01/2026',
            '12/2027',
            'Alpha Labs',
            'Maharashtra',
            'Assay failed',
          ],
          [
            '2',
            'MissingBatchDrug',
            '',
            '02/2026',
            '01/2028',
            'Beta Labs',
            'Gujarat',
            'Label defect',
          ],
        ],
      );

      final stagedNov = await service.parsePdfBytes(
        novPdf,
        fileName: 'cdsco_nsq_2026_11.pdf',
      );
      final novCommit = await service.commitImport(
        staged: stagedNov,
        approvedRecords: [
          ...stagedNov.report.readyRecords,
          ...stagedNov.report.needsReviewRecords,
        ],
        reportingMonth: '2026-11',
        publicationDate: '2026-11-15',
        sourceOrganisation: 'CDSCO',
        sourceLabel: 'CDSCO NSQ Nov 2026',
        defaultCategory: 'NSQ',
        isOfficial: true,
      );

      expect(
        novCommit.insertedCount,
        2,
        reason:
            'ready=${stagedNov.report.readyRecords.map((r) => '${r.medicineName}:${r.batchNumber}').toList()}, '
            'review=${stagedNov.report.needsReviewRecords.map((r) => '${r.medicineName}:${r.batchNumber}:${r.issues}').toList()}, '
            'dup=${stagedNov.report.duplicateRecords.length}, '
            'failed=${stagedNov.report.failedRows.length}, '
            'errors=${novCommit.errors}',
      );

      // Re-importing the exact same PDF detects the duplicate and adds 0 new complete rows.
      final stagedNovAgain = await service.parsePdfBytes(
        novPdf,
        fileName: 'cdsco_nsq_2026_11.pdf',
      );
      expect(stagedNovAgain.report.duplicateRecords.length, 1);

      // Import December Spurious PDF — November rows MUST remain intact!
      final decPdf = _buildNarrativeSpuriousPdf();
      final stagedDec = await service.parsePdfBytes(
        decPdf,
        fileName: 'cdsco_spurious_2026_12.pdf',
      );
      final decCommit = await service.commitImport(
        staged: stagedDec,
        approvedRecords: stagedDec.report.readyRecords,
        reportingMonth: '2026-12',
        publicationDate: '2026-12-18',
        sourceOrganisation: 'CDSCO',
        sourceLabel: 'CDSCO Spurious Dec 2026',
        defaultCategory: 'Spurious',
        isOfficial: true,
      );
      expect(decCommit.insertedCount, 1);

      final info = await repo.getDatasetInfo();
      expect(info.coverageMonths, containsAll(['2026-11', '2026-12']));
      expect(info.nsqCount, 1);
      expect(info.spuriousCount, 1);
      expect(info.incompleteCount, 1);

      // Offline search by medicine, batch, manufacturer, category, month.
      final byBatch = await repo.searchAlerts(query: 'NOV001');
      expect(byBatch.length, 1);
      expect(byBatch.first.mfgDate, '01/2026');

      final byCategory = await repo.searchAlerts(categoryFilter: 'spurious');
      expect(byCategory.length, 1);
      expect(byCategory.first.batchNumber, 'SPU2026A');

      final byMonth = await repo.searchAlerts(monthFilter: '2026-11');
      expect(byMonth.any((r) => r.batchNumber == 'NOV001'), isTrue);
      expect(byMonth.any((r) => r.batchNumber == 'SPU2026A'), isFalse);

      // BatchVerificationEngine compatibility against imported PDF records.
      final verifyService = BatchVerificationService(repository: repo);
      final matchRes = await verifyService.verifyOffline(
        const MedicineVerificationQuery(
          batchNumber: 'NOV001',
          medicineName: 'TestPara 500mg',
          manufacturer: 'Alpha Labs',
        ),
      );
      expect(matchRes.status, VerificationStatus.match);

      final notListedRes = await verifyService.verifyOffline(
        const MedicineVerificationQuery(
          batchNumber: 'UNLISTED999',
          medicineName: 'OtherMed',
          manufacturer: 'Other Labs',
        ),
      );
      expect(notListedRes.status, VerificationStatus.notListed);
    });

    test('preserves existing SQLite records when a subsequent PDF import fails', () async {
      final beforeCount = (await repo.getAllAlerts()).length;
      await expectLater(
        () => service.parsePdfBytes(
          Uint8List.fromList([0, 1, 2, 3]),
          fileName: 'corrupt.pdf',
        ),
        throwsFormatException,
      );
      final afterCount = (await repo.getAllAlerts()).length;
      expect(afterCount, beforeCount);
    });

    test('populates full summary counts and source metadata in AlertImportCommitReport', () async {
      final pdf = _buildTabularPdf(
        title: 'CDSCO Monthly NSQ Alert List',
        subtitle: 'Date: 10 November 2026',
        rows: [
          ['1', 'SummaryMed A', 'SUM001', '01/2026', '12/2027', 'Alpha Labs', 'Delhi', 'Assay'],
          ['2', 'SummaryMed B', 'N/A', '02/2026', '01/2028', 'Beta Labs', 'Gujarat', 'Label'],
        ],
      );
      final staged = await service.parsePdfBytes(pdf, fileName: 'cdsco_nsq_nov_2026.pdf');
      expect(staged.report.readyRecords.length, 1);
      expect(staged.report.needsReviewRecords.length, 1);

      const url = 'https://cdsco.gov.in/alerts/nsq_nov_2026.pdf';
      final report = await service.commitImport(
        staged: staged,
        approvedRecords: staged.report.readyRecords,
        reportingMonth: '2026-11',
        publicationDate: '2026-11-10',
        sourceOrganisation: 'CDSCO',
        sourceLabel: 'CDSCO Monthly NSQ Alert List',
        defaultCategory: 'NSQ',
        isOfficial: true,
        sourceUrl: url,
      );

      expect(report.totalDetected, 2);
      expect(report.insertedCount, 1);
      expect(report.needsReviewCount, 1);
      expect(report.sourceDocument, 'CDSCO Monthly NSQ Alert List');
      expect(report.sourceOrganisation, 'CDSCO');
      expect(report.sourceUrl, url);
      expect(report.reportingMonth, '2026-11');
      expect(report.publicationDate, '2026-11-10');
    });
  });

  group('PdfImportSummaryScreen widget', () {
    testWidgets('renders summary counts, review editor, failed raw text, and commits', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final staged = PdfAlertStagedImport(
        fileName: 'test_cdsco.pdf',
        fileSizeBytes: 2048,
        checksumSha256: 'abcdef1234567890abcdef1234567890',
        report: PdfAlertParseReport(
          fileName: 'test_cdsco.pdf',
          pageCount: 2,
          detectedCategory: 'NSQ',
          detectedReportingMonth: '2026-11',
          detectedPublicationDate: '2026-11-15',
          detectedSourceOrganisation: 'CDSCO',
          readyRecords: [
            ParsedPdfAlertRow(
              pageNumber: 1,
              rawText: '1 TestMed BATCH1',
              medicineName: 'TestMed 500',
              batchNumber: 'BATCH1',
              manufacturer: 'Alpha Labs',
              mfgDate: '01/2026',
              expiryDate: '12/2027',
            ),
          ],
          needsReviewRecords: [
            ParsedPdfAlertRow(
              pageNumber: 2,
              rawText: '2 MissingBatch',
              medicineName: 'IncompleteMed',
              batchNumber: '',
              issues: ['Missing batch number — do not invent'],
            ),
          ],
          duplicateRecords: [
            ParsedPdfAlertRow(
              pageNumber: 2,
              rawText: 'dup',
              medicineName: 'TestMed 500',
              batchNumber: 'BATCH1',
            ),
          ],
          failedRows: const [
            FailedPdfRow(
              pageNumber: 2,
              rawText: 'BROKEN GARBLED LINE XYZ',
              reason: 'Could not map columns into medicine name or batch number.',
            ),
          ],
          warnings: const ['Check missing batch before saving.'],
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: const [Locale('en')],
            home: PdfImportSummaryScreen(stagedImport: staged),
          ),
        ),
      );

      expect(find.text('Review PDF Alert Import'), findsOneWidget);
      expect(find.text('Detected'), findsOneWidget);
      expect(find.text('Needs review'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('Missing batch number — do not invent'), findsNothing);
      expect(find.textContaining('Missing batch number'), findsOneWidget);
      // Uncertain record is unchecked by default -> only 1 ready record selected!
      expect(find.textContaining('Import 1 record(s) offline'), findsOneWidget);
      expect(find.text('Selected: 15 Nov 2026 (tap calendar to change)'), findsOneWidget);
      expect(find.text('Stored as: 2026-11'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Edit and remove ready record cleanly, then restore.
      final editButtons = find.text('Edit');
      await tester.ensureVisible(editButtons.first);
      await tester.tap(editButtons.first);
      await tester.pumpAndSettle();
      // Both the uncertain card (expanded by default) and ready card show Collapse.
      expect(find.text('Collapse'), findsNWidgets(2));

      final removeButtons = find.text('Remove');
      await tester.ensureVisible(removeButtons.last);
      await tester.tap(removeButtons.last);
      await tester.pumpAndSettle();
      expect(find.text('Restore'), findsOneWidget);
      await tester.tap(find.text('Restore'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow with long source, long URL, keyboard open across screen sizes', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const longFileName =
          'CDSCO_Central_Drugs_Standard_Control_Organisation_NSQ_Spurious_Monthly_Alert_List_November_2026_Final_Signed.pdf';
      const longUrl =
          'https://cdsco.gov.in/opencms/resources/UploadCDSCOWeb/2018/UploadAlertsFiles/CDSCO_NSQ_Monthly_Drug_Alert_List_November_2026_Official_Gazette_Copy.pdf?download=true&ref=20261115';

      final staged = PdfAlertStagedImport(
        fileName: longFileName,
        fileSizeBytes: 51200,
        checksumSha256: '1234567890abcdef1234567890abcdef',
        report: PdfAlertParseReport(
          fileName: longFileName,
          pageCount: 4,
          detectedCategory: 'NSQ',
          detectedReportingMonth: '',
          detectedPublicationDate: '',
          detectedSourceOrganisation: '',
          readyRecords: [
            ParsedPdfAlertRow(
              pageNumber: 1,
              rawText: '1 DemoMed DEMO01',
              medicineName: 'DemoMed 500mg',
              batchNumber: 'DEMO01',
              manufacturer: 'Demo Pharma Pvt Ltd',
            ),
          ],
          needsReviewRecords: const [],
          duplicateRecords: const [],
          failedRows: const [],
          warnings: const [],
        ),
      );

      final screenSizes = <Size>[
        const Size(320, 640), // Compact Android phone
        const Size(360, 800), // Standard Samsung Galaxy width
        const Size(412, 915), // Large phone
        const Size(800, 1280), // Tablet
      ];

      for (final size in screenSizes) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: const [Locale('en')],
              home: PdfImportSummaryScreen(stagedImport: staged),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Missing metadata stays unset (never invented).
        expect(find.text('Not detected — select month and year if known.'), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'Overflow at size $size');

        // Enter long URL and verify no overflow.
        await tester.enterText(
          find.widgetWithText(TextField, 'Official source URL'),
          longUrl,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'URL overflow at size $size');
      }

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.view.resetViewInsets();
      });
    });

    testWidgets('validates URL, supports date picker & manual entry, and stores full metadata in SQLite', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const fullLongUrl =
          'https://cdsco.gov.in/opencms/resources/UploadCDSCOWeb/2026/NSQ/Official_Monthly_Alert_List_December_2026_Complete_Document.pdf?verified=1';
      const longDocSource =
          'CDSCO Official Monthly Not of Standard Quality (NSQ) Alert Bulletin — December 2026 Edition';

      final staged = PdfAlertStagedImport(
        fileName: 'nsq.pdf',
        fileSizeBytes: 1024,
        checksumSha256: 'fedcba9876543210fedcba9876543210',
        report: PdfAlertParseReport(
          fileName: 'nsq.pdf',
          pageCount: 1,
          detectedCategory: 'NSQ',
          detectedReportingMonth: '2026-12',
          detectedPublicationDate: '',
          detectedSourceOrganisation: 'CDSCO',
          readyRecords: [
            ParsedPdfAlertRow(
              pageNumber: 1,
              rawText: '1 MetaMed META123',
              medicineName: 'MetaMed 250mg',
              batchNumber: 'META123',
              manufacturer: 'Meta Labs Ltd',
            ),
          ],
          needsReviewRecords: const [],
          duplicateRecords: const [],
          failedRows: const [],
          warnings: const [],
        ),
      );

      AlertImportCommitReport? committed;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: const [Locale('en')],
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      committed = await Navigator.of(context)
                          .push<AlertImportCommitReport>(
                        MaterialPageRoute(
                          builder: (_) =>
                              PdfImportSummaryScreen(stagedImport: staged),
                        ),
                      );
                    },
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Reject insecure HTTP URL inline.
      final urlField = find.widgetWithText(TextField, 'Official source URL');
      await tester.ensureVisible(urlField);
      await tester.enterText(urlField, 'http://cdsco.gov.in/insecure.pdf');
      await tester.pump();
      expect(
        find.text('Only HTTPS URLs are allowed (must start with https://).'),
        findsOneWidget,
      );

      // Enter valid long HTTPS URL.
      await tester.enterText(urlField, fullLongUrl);
      await tester.pump();

      // Enter long multi-line document source.
      final docField = find.widgetWithText(TextField, 'Document source');
      await tester.ensureVisible(docField);
      await tester.enterText(docField, longDocSource);
      await tester.pump();

      // Open calendar date picker and confirm date selection works.
      final calBtn = find.byTooltip('Pick publication date');
      await tester.ensureVisible(calBtn);
      await tester.tap(calBtn);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Commit to SQLite.
      final importBtn = find.textContaining('Import 1 record(s) offline');
      await tester.ensureVisible(importBtn);
      await tester.tap(importBtn);
      await tester.pumpAndSettle();

      expect(committed, isNotNull);
      expect(committed!.insertedCount, 1);

      final repo = AlertDatabaseRepository(database: db);
      final matches = await repo.searchAlerts(query: 'META123');
      expect(matches.length, 1);
      final saved = matches.first;
      expect(saved.sourceDocument, longDocSource);
      expect(saved.sourceDocumentUrl, fullLongUrl);
      expect(saved.datasetMonth, '2026-12');
      expect(saved.alertDate, '2026-12-01');
      expect(saved.sourceOrganisation, 'CDSCO');
      expect(tester.takeException(), isNull);
    });
  });
}
