import 'dart:math' as math;
import 'dart:typed_data';

import 'package:syncfusion_flutter_pdf/pdf.dart';

import '../domain/batch_verification_engine.dart';
import '../domain/verification_models.dart';

/// Candidate row extracted from an official medicine alert PDF.
class ParsedPdfAlertRow {
  ParsedPdfAlertRow({
    required this.pageNumber,
    required this.rawText,
    this.medicineName = '',
    this.manufacturer = '',
    this.batchNumber = '',
    this.mfgDate = '',
    this.expiryDate = '',
    this.alertCategory = 'NSQ',
    this.state = '',
    this.reportingMonth = '',
    this.publicationDate = '',
    this.sourceOrganisation = '',
    this.additionalInfo = '',
    List<String>? issues,
  }) : issues = issues == null ? <String>[] : List<String>.from(issues);

  final int pageNumber;
  final String rawText;
  String medicineName;
  String manufacturer;
  String batchNumber;
  String mfgDate;
  String expiryDate;
  String alertCategory;
  String state;
  String reportingMonth;
  String publicationDate;
  String sourceOrganisation;
  String additionalInfo;
  final List<String> issues;

  bool get hasRequiredFields =>
      medicineName.trim().isNotEmpty && batchNumber.trim().length >= 2;

  bool get needsManualReview => !hasRequiredFields || issues.isNotEmpty;

  String get canonicalKey {
    final normBatch = BatchVerificationEngine.normalizeIdentifier(batchNumber);
    final normMed =
        MedicineAlertRecord.normalizeKeyPart(
          BatchVerificationEngine.normalizeMedicineName(medicineName),
        );
    final normMfg =
        MedicineAlertRecord.normalizeKeyPart(
          BatchVerificationEngine.normalizeManufacturer(manufacturer),
        );
    final normCat = MedicineAlertRecord.normalizeKeyPart(alertCategory);
    return '$normBatch|$normMed|$normMfg|$normCat|${reportingMonth.trim()}';
  }
}

/// Unparseable chunk retained verbatim so admins can review it manually —
/// nothing is ever silently discarded.
class FailedPdfRow {
  const FailedPdfRow({
    required this.pageNumber,
    required this.rawText,
    required this.reason,
  });

  final int pageNumber;
  final String rawText;
  final String reason;
}

/// Structured report returned after parsing a local government alert PDF.
class PdfAlertParseReport {
  const PdfAlertParseReport({
    required this.fileName,
    required this.pageCount,
    required this.detectedCategory,
    required this.detectedReportingMonth,
    required this.detectedPublicationDate,
    required this.detectedSourceOrganisation,
    required this.readyRecords,
    required this.needsReviewRecords,
    required this.duplicateRecords,
    required this.failedRows,
    required this.warnings,
    this.detectedReportingYear = '',
    this.detectedDocumentTitle = '',
    this.detectedDocumentSource = '',
    this.isScannedImageOnly = false,
  });

  final String fileName;
  final int pageCount;
  final String detectedCategory;
  final String detectedReportingMonth;
  final String detectedReportingYear;
  final String detectedPublicationDate;
  final String detectedSourceOrganisation;
  final String detectedDocumentTitle;
  final String detectedDocumentSource;
  final List<ParsedPdfAlertRow> readyRecords;
  final List<ParsedPdfAlertRow> needsReviewRecords;
  final List<ParsedPdfAlertRow> duplicateRecords;
  final List<FailedPdfRow> failedRows;
  final List<String> warnings;
  final bool isScannedImageOnly;

  int get totalDetected =>
      readyRecords.length +
      needsReviewRecords.length +
      duplicateRecords.length +
      failedRows.length;
}

/// Pure-Dart offline parser for CDSCO Not of Standard Quality (NSQ) and
/// Spurious medicine alert PDFs.
///
/// Supports:
/// - Multi-page PDFs with repeating table headers.
/// - Multi-line wrapped cells grouped spatially using PDF text-line coordinates.
/// - Multiple date formats (`MM/YYYY`, `DD/MM/YYYY`, `MMM-YYYY`, `YYYY-MM-DD`, etc.).
/// - Fallback pattern-based extraction when tabular headers are absent/broken.
/// - Explicit flagging of missing fields, duplicates, failed rows, and
///   image-only scanned PDFs (never invents missing values or discards rows).
class CdscoPdfAlertParser {
  const CdscoPdfAlertParser();

  static const Map<String, int> _monthMap = {
    'JAN': 1, 'JANUARY': 1,
    'FEB': 2, 'FEBRUARY': 2,
    'MAR': 3, 'MARCH': 3,
    'APR': 4, 'APRIL': 4,
    'MAY': 5,
    'JUN': 6, 'JUNE': 6,
    'JUL': 7, 'JULY': 7,
    'AUG': 8, 'AUGUST': 8,
    'SEP': 9, 'SEPT': 9, 'SEPTEMBER': 9,
    'OCT': 10, 'OCTOBER': 10,
    'NOV': 11, 'NOVEMBER': 11,
    'DEC': 12, 'DECEMBER': 12,
  };

  PdfAlertParseReport parseBytes(
    Uint8List pdfBytes, {
    required String fileName,
    Set<String> existingAlertKeys = const {},
    void Function(int currentPage, int totalPages)? onPageProgress,
  }) {
    if (pdfBytes.isEmpty) {
      throw const FormatException('Selected PDF file is empty.');
    }

    late final PdfDocument document;
    try {
      document = PdfDocument(inputBytes: pdfBytes);
    } catch (e) {
      throw FormatException('Could not open PDF document: $e');
    }

    try {
      final pageCount = document.pages.count;
      if (pageCount == 0) {
        throw const FormatException('PDF contains no pages.');
      }

      final extractor = PdfTextExtractor(document);
      final warnings = <String>[];
      final rawPageTexts = <String>[];
      final allDetectedRows = <ParsedPdfAlertRow>[];
      final failedRows = <FailedPdfRow>[];

      // Read only explicit string metadata from PDF DocumentInformation.
      // Never read creationDate because Syncfusion defaults missing dates to DateTime.now().
      final docInfo = document.documentInformation;
      final embeddedTitle = docInfo.title.trim();
      final embeddedAuthor = docInfo.author.trim();

      var totalChars = 0;
      _TableColumnMap? activeColumnMap;
      String docCategory = 'NSQ';
      String docMonth = '';
      String docYear = '';
      String docPubDate = '';
      String docSourceOrg = '';
      String docTitle = '';
      String docSource = '';

      for (var pageIdx = 0; pageIdx < pageCount; pageIdx++) {
        onPageProgress?.call(pageIdx + 1, pageCount);
        final pageNumber = pageIdx + 1;

        final pageText = extractor.extractText(
          startPageIndex: pageIdx,
          endPageIndex: pageIdx,
        );
        rawPageTexts.add(pageText);
        totalChars += pageText.trim().length;

        if (pageIdx == 0) {
          docCategory = _detectDocumentCategory(pageText, fileName);
          final metaDates = _detectDocumentMonthAndDate(pageText, fileName);
          docMonth = metaDates.reportingMonth;
          docYear = docMonth.length >= 4 ? docMonth.substring(0, 4) : '';
          docPubDate = metaDates.publicationDate;
          docSourceOrg = _detectSourceOrganisation(
            pageText,
            embeddedAuthor: embeddedAuthor,
          );
          docTitle = _detectDocumentTitle(
            pageText,
            embeddedTitle: embeddedTitle,
          );
          docSource = _composeDocumentSource(
            title: docTitle,
            organisation: docSourceOrg,
          );
        }

        final lines = extractor.extractTextLines(
          startPageIndex: pageIdx,
          endPageIndex: pageIdx,
        );

        final pageVisualRows = _groupTextLinesByY(lines);

        // Attempt spatial table parsing first.
        final tableResult = _extractTableRowsFromPage(
          pageNumber: pageNumber,
          visualRows: pageVisualRows,
          existingMap: activeColumnMap,
          defaultCategory: docCategory,
          defaultMonth: docMonth,
          defaultPubDate: docPubDate,
          defaultSourceOrg: docSourceOrg,
        );

        if (tableResult.detectedMap != null) {
          activeColumnMap = tableResult.detectedMap;
        }

        if (tableResult.rows.isNotEmpty || tableResult.failed.isNotEmpty) {
          allDetectedRows.addAll(tableResult.rows);
          failedRows.addAll(tableResult.failed);
        } else {
          // Fallback pattern extraction for non-tabular or broken layouts.
          final fallback = _extractFallbackRowsFromText(
            pageNumber: pageNumber,
            pageText: pageText,
            defaultCategory: docCategory,
            defaultMonth: docMonth,
            defaultPubDate: docPubDate,
            defaultSourceOrg: docSourceOrg,
          );
          allDetectedRows.addAll(fallback.rows);
          failedRows.addAll(fallback.failed);
        }
      }

      if (totalChars < 20) {
        return PdfAlertParseReport(
          fileName: fileName,
          pageCount: pageCount,
          detectedCategory: docCategory,
          detectedReportingMonth: docMonth,
          detectedReportingYear: docYear,
          detectedPublicationDate: docPubDate,
          detectedSourceOrganisation: docSourceOrg,
          detectedDocumentTitle: docTitle,
          detectedDocumentSource: docSource,
          readyRecords: const [],
          needsReviewRecords: const [],
          duplicateRecords: const [],
          failedRows: const [],
          warnings: const [
            'This PDF appears to be image-only (scanned) with little or no selectable text. Export or download a text-selectable official CDSCO PDF, or use CSV/JSON import.',
          ],
          isScannedImageOnly: true,
        );
      }

      // Classify rows into ready / needsReview / duplicate without discarding any.
      final readyRecords = <ParsedPdfAlertRow>[];
      final needsReviewRecords = <ParsedPdfAlertRow>[];
      final duplicateRecords = <ParsedPdfAlertRow>[];
      final seenKeys = <String>{...existingAlertKeys};

      for (final row in allDetectedRows) {
        // Normalize dates while keeping raw fallback if unparseable.
        if (row.mfgDate.isNotEmpty) {
          final norm = normalizeDateText(row.mfgDate);
          if (norm != null) {
            row.mfgDate = norm;
          } else {
            row.issues.add('Unrecognized MFG date format: "${row.mfgDate}"');
          }
        }
        if (row.expiryDate.isNotEmpty) {
          final norm = normalizeDateText(row.expiryDate);
          if (norm != null) {
            row.expiryDate = norm;
          } else {
            row.issues.add('Unrecognized EXP date format: "${row.expiryDate}"');
          }
        }

        if (row.medicineName.trim().isEmpty) {
          row.issues.add('Missing medicine/product name');
        }
        final batchIssue = validateBatchNumber(row.batchNumber);
        if (batchIssue != null) {
          row.issues.add(batchIssue);
        }
        if (row.manufacturer.trim().isEmpty) {
          row.issues.add('Manufacturer name not found');
        }

        final hasBlockingBatchOrMed = row.medicineName.trim().isEmpty ||
            row.batchNumber.trim().isEmpty ||
            batchIssue != null;

        if (!hasBlockingBatchOrMed) {
          final key = row.canonicalKey;
          if (!seenKeys.add(key)) {
            duplicateRecords.add(row);
            continue;
          }
        }

        if (!hasBlockingBatchOrMed && row.issues.isEmpty) {
          readyRecords.add(row);
        } else {
          needsReviewRecords.add(row);
        }
      }

      if (allDetectedRows.isEmpty && failedRows.isEmpty) {
        warnings.add(
          'Text was extracted ($totalChars characters) but no structured alert rows matched CDSCO table or label patterns. Please verify the PDF format.',
        );
      }
      if (docMonth.isEmpty) {
        warnings.add(
          'Reporting month could not be auto-detected from the PDF header. Please set it manually before importing.',
        );
      }

      return PdfAlertParseReport(
        fileName: fileName,
        pageCount: pageCount,
        detectedCategory: docCategory,
        detectedReportingMonth: docMonth,
        detectedReportingYear: docYear,
        detectedPublicationDate: docPubDate,
        detectedSourceOrganisation: docSourceOrg,
        detectedDocumentTitle: docTitle,
        detectedDocumentSource: docSource,
        readyRecords: readyRecords,
        needsReviewRecords: needsReviewRecords,
        duplicateRecords: duplicateRecords,
        failedRows: failedRows,
        warnings: warnings,
      );
    } finally {
      document.dispose();
    }
  }

  // ---------------------------------------------------------------------------
  // Spatial Coordinate Table Parsing
  // ---------------------------------------------------------------------------

  List<_VisualRow> _groupTextLinesByY(List<TextLine> lines) {
    final fragments = <_TextFragment>[];
    for (final line in lines) {
      if (line.wordCollection.isNotEmpty) {
        for (final word in line.wordCollection) {
          final t = word.text.replaceAll(RegExp(r'\s+'), ' ').trim();
          if (t.isEmpty) continue;
          final b = word.bounds;
          fragments.add(_TextFragment(
            text: t,
            left: b.left,
            right: b.right,
            top: b.top,
            bottom: b.bottom,
            fontSize: word.fontSize > 0 ? word.fontSize : line.fontSize,
          ));
        }
      } else {
        final t = line.text.replaceAll(RegExp(r'\s+'), ' ').trim();
        if (t.isEmpty) continue;
        final b = line.bounds;
        fragments.add(_TextFragment(
          text: t,
          left: b.left,
          right: b.right,
          top: b.top,
          bottom: b.bottom,
          fontSize: line.fontSize,
        ));
      }
    }

    fragments.sort((a, b) {
      final dy = a.top - b.top;
      if (dy.abs() <= 3.5) return a.left.compareTo(b.left);
      return dy.compareTo(0);
    });

    final rows = <_VisualRow>[];
    for (final frag in fragments) {
      if (rows.isEmpty || (frag.top - rows.last.avgTop).abs() > 4.5) {
        rows.add(_VisualRow(fragments: [frag]));
      } else {
        rows.last.fragments.add(frag);
      }
    }

    for (final r in rows) {
      r.fragments.sort((a, b) => a.left.compareTo(b.left));
    }
    return rows;
  }

  /// Groups horizontally adjacent words inside a header row into cell labels
  /// (splitting whenever there is a real column gap).
  List<_TextFragment> _mergeCloseFragments(List<_TextFragment> raw) {
    if (raw.isEmpty) return const [];
    final sorted = [...raw]..sort((a, b) => a.left.compareTo(b.left));
    final merged = <_TextFragment>[];
    var curr = sorted.first;

    for (var i = 1; i < sorted.length; i++) {
      final next = sorted[i];
      final gap = next.left - curr.right;
      final fs = math.max(curr.fontSize, next.fontSize);
      final maxWordGap = math.max(5.5, fs * 0.9);
      if (gap <= maxWordGap) {
        curr = _TextFragment(
          text: '${curr.text} ${next.text}',
          left: math.min(curr.left, next.left),
          right: math.max(curr.right, next.right),
          top: math.min(curr.top, next.top),
          bottom: math.max(curr.bottom, next.bottom),
          fontSize: fs,
        );
      } else {
        merged.add(curr);
        curr = next;
      }
    }
    merged.add(curr);
    return merged;
  }

  ({
    _TableColumnMap? detectedMap,
    List<ParsedPdfAlertRow> rows,
    List<FailedPdfRow> failed,
  }) _extractTableRowsFromPage({
    required int pageNumber,
    required List<_VisualRow> visualRows,
    required _TableColumnMap? existingMap,
    required String defaultCategory,
    required String defaultMonth,
    required String defaultPubDate,
    required String defaultSourceOrg,
  }) {
    var colMap = existingMap;
    var headerIndex = -1;

    for (var i = 0; i < visualRows.length; i++) {
      final joined = visualRows[i].joinedText.toLowerCase();
      final looksLikeHeader =
          (joined.contains('drug') ||
                  joined.contains('product') ||
                  joined.contains('medicine')) &&
              (joined.contains('batch') ||
                  joined.contains('lot no') ||
                  RegExp(r'\bb\.?\s*no\.?\b').hasMatch(joined));
      if (looksLikeHeader) {
        // Combine header row with immediate next row if multi-line header (e.g., "Date of" / "Mfg.").
        final headerFrags = [..._mergeCloseFragments(visualRows[i].fragments)];
        if (i + 1 < visualRows.length) {
          final nextJoined = visualRows[i + 1].joinedText.toLowerCase();
          final nextIsSubHeader = !RegExp(r'^\d+[.)]?\s').hasMatch(nextJoined) &&
              (nextJoined.contains('mfg') ||
                  nextJoined.contains('exp') ||
                  nextJoined.contains('no.') ||
                  nextJoined.contains('manufacturer') ||
                  nextJoined.contains('failure') ||
                  nextJoined.contains('reason') ||
                  nextJoined.contains('drug') ||
                  nextJoined.contains('testing'));
          if (nextIsSubHeader) {
            headerFrags.addAll(_mergeCloseFragments(visualRows[i + 1].fragments));
            headerIndex = i + 1;
          } else {
            headerIndex = i;
          }
        } else {
          headerIndex = i;
        }
        colMap = _buildColumnMap(headerFrags);
        break;
      }
    }

    if (colMap == null) {
      return (detectedMap: null, rows: const [], failed: const []);
    }

    final rows = <ParsedPdfAlertRow>[];
    final failed = <FailedPdfRow>[];
    _AccumulatedRow? current;

    void flushCurrent() {
      if (current == null) return;
      final acc = current!;
      current = null;

      final med = _cleanCell(acc.buffers[_ColKind.medicine]);
      final batch = _cleanBatchCell(acc.buffers[_ColKind.batch]);
      final mfgDate = _cleanCell(acc.buffers[_ColKind.mfgDate]);
      final expDate = _cleanCell(acc.buffers[_ColKind.expDate]);
      final mfg = _cleanCell(acc.buffers[_ColKind.manufacturer]);
      final reason = _cleanCell(acc.buffers[_ColKind.reason]);
      final state = _cleanCell(acc.buffers[_ColKind.state]);
      final remarks = _cleanCell(acc.buffers[_ColKind.remarks]);
      final categoryRaw = _cleanCell(acc.buffers[_ColKind.category]);

      final combinedRaw = acc.rawLines.join('\n').trim();
      if (med.isEmpty && batch.isEmpty && mfg.isEmpty) {
        if (combinedRaw.length >= 6) {
          failed.add(FailedPdfRow(
            pageNumber: pageNumber,
            rawText: combinedRaw,
            reason: 'Could not map columns into medicine name or batch number.',
          ));
        }
        return;
      }

      final rowCategory = categoryRaw.isNotEmpty
          ? _normalizeCategory(categoryRaw)
          : _inferRowCategory(combinedRaw, defaultCategory);

      final extraParts = <String>[
        if (reason.isNotEmpty) reason,
        if (remarks.isNotEmpty && remarks != reason) remarks,
      ];

      rows.add(ParsedPdfAlertRow(
        pageNumber: pageNumber,
        rawText: combinedRaw,
        medicineName: med,
        manufacturer: mfg,
        batchNumber: batch.toUpperCase(),
        mfgDate: mfgDate,
        expiryDate: expDate,
        alertCategory: rowCategory,
        state: state,
        reportingMonth: defaultMonth,
        publicationDate: defaultPubDate.isNotEmpty ? defaultPubDate : defaultMonth,
        sourceOrganisation: defaultSourceOrg,
        additionalInfo: extraParts.join(' | '),
      ));
    }

    final startIdx = headerIndex >= 0 ? headerIndex + 1 : 0;
    for (var i = startIdx; i < visualRows.length; i++) {
      final vRow = visualRows[i];
      final joined = vRow.joinedText.trim();
      if (joined.isEmpty) continue;

      final lower = joined.toLowerCase();
      // Skip page footers like "Page 2 of 10".
      if (RegExp(r'^page\s+\d+(\s+of\s+\d+)?$').hasMatch(lower)) continue;
      final firstFrag = vRow.fragments.first;
      final srCol = colMap.columns[_ColKind.srNo];
      final startsWithSerial =
          RegExp(r'^\d{1,4}[.)]?$').hasMatch(firstFrag.text.trim()) &&
              (srCol == null || firstFrag.left <= srCol.maxX + 18);

      // Skip repeated headers on continuation pages (never skip numbered data rows!).
      if (!startsWithSerial &&
          lower.contains('batch') &&
          (lower.contains('name of drug') ||
              lower.contains('drug name') ||
              lower.contains('medicine name') ||
              lower.contains('product name') ||
              lower.contains('sr.no') ||
              lower.contains('sr. no') ||
              lower.contains('s.no') ||
              lower.contains('sl.no'))) {
        continue;
      }
      // Skip document title/preamble lines that repeat above continuation tables.
      if (!startsWithSerial &&
          (lower.startsWith('cdsco') ||
              lower.startsWith('central drugs') ||
              lower.startsWith('month:'))) {
        continue;
      }

      if (startsWithSerial) {
        flushCurrent();
        current = _AccumulatedRow();
      } else if (current == null) {
        // Ignore document preamble above first data row on page 1.
        if (pageNumber == 1 && headerIndex >= 0 && i - headerIndex <= 2) {
          // Might be an unnumbered data row right beneath header.
          final hasBatch = vRow.fragments.any((f) => colMap!.classify(f) == _ColKind.batch);
          if (hasBatch) {
            current = _AccumulatedRow();
          } else {
            continue;
          }
        } else {
          // Unanchored text line on continuation page — record only if substantial.
          if (lower.contains('list of') || lower.contains('central drugs')) {
            continue;
          }
          current = _AccumulatedRow();
        }
      }

      current!.rawLines.add(joined);
      for (final frag in vRow.fragments) {
        final kind = colMap.classify(frag);
        if (kind == null || kind == _ColKind.srNo) continue;
        final existing = current!.buffers[kind] ?? '';
        current!.buffers[kind] =
            existing.isEmpty ? frag.text : '$existing ${frag.text}';
      }
    }
    flushCurrent();

    return (detectedMap: colMap, rows: rows, failed: failed);
  }

  _TableColumnMap? _buildColumnMap(List<_TextFragment> headerFrags) {
    final ranges = <_ColKind, List<_TextFragment>>{};

    for (final frag in headerFrags) {
      final kind = _detectHeaderKind(frag.text);
      if (kind == null) continue;
      ranges.putIfAbsent(kind, () => []).add(frag);
    }

    if (!ranges.containsKey(_ColKind.medicine) ||
        !ranges.containsKey(_ColKind.batch)) {
      return null;
    }

    final anchors = <_ColAnchor>[];
    for (final entry in ranges.entries) {
      final minX = entry.value.map((f) => f.left).reduce(math.min);
      final maxX = entry.value.map((f) => f.right).reduce(math.max);
      anchors.add(_ColAnchor(
        kind: entry.key,
        centerX: (minX + maxX) / 2,
        minX: minX,
        maxX: maxX,
      ));
    }
    anchors.sort((a, b) => a.centerX.compareTo(b.centerX));

    final columns = <_ColKind, _ColRange>{};
    for (var i = 0; i < anchors.length; i++) {
      final curr = anchors[i];
      final next = i + 1 < anchors.length ? anchors[i + 1] : null;
      final startX = i == 0 ? 0.0 : math.max(0.0, curr.minX - 6.0);
      final endX = next == null ? double.infinity : math.max(startX + 4.0, next.minX - 6.0);
      columns[curr.kind] = _ColRange(
        kind: curr.kind,
        startX: startX,
        endX: endX,
        minX: curr.minX,
        maxX: curr.maxX,
      );
    }

    return _TableColumnMap(columns: columns);
  }

  _ColKind? _detectHeaderKind(String raw) {
    final t = raw.toLowerCase();
    if (RegExp(r'\b(?:sr\.?\s*no|s\.?\s*no|sl\.?\s*no)\b').hasMatch(t)) {
      return _ColKind.srNo;
    }
    if (t.contains('batch') ||
        t.contains('lot no') ||
        RegExp(r'\bb\.?\s*no\.?\b').hasMatch(t)) {
      return _ColKind.batch;
    }
    if (t.contains('manufacturer') ||
        t.contains('manufactured by') ||
        t.contains('mfg by') ||
        t.contains('mfg. by') ||
        t.contains('mfd by') ||
        t.contains('mfd. by')) {
      return _ColKind.manufacturer;
    }
    if (t.contains('d/m') ||
        t.contains('date of mfg') ||
        t.contains('mfg date') ||
        t.contains('mfg.') ||
        t == 'mfg') {
      return _ColKind.mfgDate;
    }
    if (t.contains('d/e') ||
        t.contains('date of exp') ||
        t.contains('exp date') ||
        t.contains('exp.') ||
        t.contains('expiry')) {
      return _ColKind.expDate;
    }
    if (t.contains('category') ||
        t.contains('alert type') ||
        t.contains('nsq/spurious')) {
      return _ColKind.category;
    }
    if (t.contains('state') ||
        t.contains('region') ||
        t.contains('drawn from')) {
      return _ColKind.state;
    }
    if (t.contains('reason') ||
        t.contains('failure') ||
        t.contains('failed') ||
        t.contains('test')) {
      return _ColKind.reason;
    }
    if (t.contains('remark') || t.contains('drawn by') || t.contains('lab')) {
      return _ColKind.remarks;
    }
    if (t.contains('drug') ||
        t.contains('product') ||
        t.contains('medicine') ||
        t.contains('name of the')) {
      return _ColKind.medicine;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Non-tabular / Broken-layout Fallback Parser
  // ---------------------------------------------------------------------------

  ({List<ParsedPdfAlertRow> rows, List<FailedPdfRow> failed})
      _extractFallbackRowsFromText({
    required int pageNumber,
    required String pageText,
    required String defaultCategory,
    required String defaultMonth,
    required String defaultPubDate,
    required String defaultSourceOrg,
  }) {
    final rows = <ParsedPdfAlertRow>[];
    final failed = <FailedPdfRow>[];

    final lines = pageText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    // Support labeled key-value circular notices (common in Spurious drug alerts).
    final chunks = <List<String>>[];
    List<String>? current;

    for (final line in lines) {
      if (RegExp(r'^(?:drug|product|medicine)\s*name\s*[:\-]', caseSensitive: false)
          .hasMatch(line)) {
        if (current != null && current.isNotEmpty) chunks.add(current);
        current = [line];
      } else if (current != null) {
        current.add(line);
      }
    }
    if (current != null && current.isNotEmpty) chunks.add(current);

    for (final chunk in chunks) {
      final joined = chunk.join('\n');
      String grab(RegExp regex) => regex.firstMatch(joined)?.group(1)?.trim() ?? '';

      final med = grab(
        RegExp(r'(?:drug|product|medicine)\s*name\s*[:\-]\s*(.+)', caseSensitive: false),
      );
      final batch = grab(
        RegExp(r'(?:batch|lot)\s*(?:no\.?|number)?\s*[:\-]\s*([A-Z0-9\-/]+)', caseSensitive: false),
      );
      final mfg = grab(
        RegExp(r'(?:mfg\.?|mfd\.?|date of mfg\.?)\s*(?:date)?\s*[:\-]\s*([^\n]+)', caseSensitive: false),
      );
      final exp = grab(
        RegExp(r'(?:exp\.?|expiry|date of exp\.?)\s*(?:date)?\s*[:\-]\s*([^\n]+)', caseSensitive: false),
      );
      final manufacturer = grab(
        RegExp(r'(?:manufacturer|mfg\.?\s*by|mfd\.?\s*by)\s*[:\-]\s*(.+)', caseSensitive: false),
      );
      final state = grab(
        RegExp(r'state\s*[:\-]\s*(.+)', caseSensitive: false),
      );
      final reason = grab(
        RegExp(r'(?:reason|remarks?)\s*[:\-]\s*(.+)', caseSensitive: false),
      );

      if (med.isEmpty && batch.isEmpty) {
        failed.add(FailedPdfRow(
          pageNumber: pageNumber,
          rawText: joined,
          reason: 'Could not extract medicine name or batch number from alert notice.',
        ));
        continue;
      }

      rows.add(ParsedPdfAlertRow(
        pageNumber: pageNumber,
        rawText: joined,
        medicineName: med,
        manufacturer: manufacturer,
        batchNumber: batch.toUpperCase(),
        mfgDate: mfg,
        expiryDate: exp,
        alertCategory: _inferRowCategory(joined, defaultCategory),
        state: state,
        reportingMonth: defaultMonth,
        publicationDate: defaultPubDate.isNotEmpty ? defaultPubDate : defaultMonth,
        sourceOrganisation: defaultSourceOrg,
        additionalInfo: reason,
      ));
    }

    return (rows: rows, failed: failed);
  }

  // ---------------------------------------------------------------------------
  // Metadata & Date Helpers
  // ---------------------------------------------------------------------------

  String _detectDocumentCategory(String pageText, String fileName) {
    final sample = '$fileName\n$pageText'.toLowerCase();
    if (sample.contains('spurious')) return 'Spurious';
    if (sample.contains('misbranded')) return 'Misbranded';
    return 'NSQ';
  }

  /// Validates whether an extracted string looks like a genuine medicine batch
  /// identifier rather than a serial number, date, percentage, phone number,
  /// placeholder, or drug license number. Returns `null` if plausible, or a
  /// clear review warning message otherwise.
  static String? validateBatchNumber(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) {
      return 'Missing batch number — do not invent';
    }
    final upper = cleaned.toUpperCase();
    if (const {'N/A', 'NA', 'NIL', 'NONE', '-', '--', 'UNKNOWN', 'NOT AVAILABLE'}
        .contains(upper)) {
      return 'Missing or placeholder batch number "$cleaned" — do not invent';
    }
    if (cleaned.length < 2) {
      return 'Suspiciously short batch number "$cleaned" — verify manually';
    }
    // Reject values that look like dates (e.g. 01/2026, 15-11-2026, Nov-2026).
    if (normalizeDateText(cleaned) != null) {
      return 'Batch field "$cleaned" looks like a date — verify manually';
    }
    // Reject percentages or measurements.
    if (cleaned.contains('%')) {
      return 'Batch field "$cleaned" looks like a percentage — verify manually';
    }
    // Reject drug/manufacturing license prefixes accidentally captured.
    if (RegExp(r'^(?:M\.?\s*L\.?|D\.?\s*L\.?|LIC(?:ENCE|ENSE)?)\b', caseSensitive: false)
        .hasMatch(cleaned)) {
      return 'Batch field "$cleaned" looks like a license number — verify manually';
    }
    // Reject tiny pure numbers (typical row serial numbers like 1, 2, 14).
    if (RegExp(r'^\d{1,2}$').hasMatch(cleaned)) {
      return 'Batch field "$cleaned" looks like a serial number — verify manually';
    }
    // Reject 10+ digit phone numbers (no letters).
    if (RegExp(r'^\d{10,13}$').hasMatch(cleaned.replaceAll(RegExp(r'[\s\-]'), ''))) {
      return 'Batch field "$cleaned" looks like a phone number — verify manually';
    }
    return null;
  }

  String _detectSourceOrganisation(
    String pageText, {
    String embeddedAuthor = '',
  }) {
    final upper = '$pageText\n$embeddedAuthor'.toUpperCase();
    if (upper.contains('CENTRAL DRUGS STANDARD CONTROL') ||
        upper.contains('CDSCO')) {
      return 'CDSCO';
    }
    if (upper.contains('FDA') && upper.contains('MAHARASHTRA')) {
      return 'Maharashtra FDA';
    }
    if (upper.contains('DRUGS CONTROLLER GENERAL') || upper.contains('DCGI')) {
      return 'DCGI';
    }
    if (upper.contains('STATE DRUGS CONTROL') ||
        upper.contains('DRUGS CONTROL DEPARTMENT')) {
      return 'State Drugs Control Department';
    }
    if (upper.contains('FOOD AND DRUG ADMINISTRATION') ||
        upper.contains('FOOD & DRUG ADMINISTRATION')) {
      return 'State FDA';
    }
    if (embeddedAuthor.isNotEmpty &&
        !embeddedAuthor.toLowerCase().contains('microsoft') &&
        !embeddedAuthor.toLowerCase().contains('adobe') &&
        !embeddedAuthor.toLowerCase().contains('syncfusion') &&
        !embeddedAuthor.toLowerCase().contains('unknown')) {
      return embeddedAuthor;
    }
    return '';
  }

  String _detectDocumentTitle(
    String pageText, {
    String embeddedTitle = '',
  }) {
    final cleanEmbedded = embeddedTitle.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleanEmbedded.length >= 6 &&
        !cleanEmbedded.toLowerCase().endsWith('.pdf') &&
        !cleanEmbedded.toLowerCase().startsWith('microsoft word') &&
        !cleanEmbedded.toLowerCase().startsWith('untitled')) {
      return cleanEmbedded;
    }

    final lines = pageText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .take(6);

    for (final line in lines) {
      final lower = line.toLowerCase();
      if (lower.startsWith('page ') ||
          lower.startsWith('date:') ||
          lower.startsWith('dated:') ||
          lower.startsWith('sr.no') ||
          lower.startsWith('s.no') ||
          lower.contains('batch no')) {
        continue;
      }
      if (line.length >= 10 &&
          (lower.contains('list of') ||
              lower.contains('alert') ||
              lower.contains('nsq') ||
              lower.contains('not of standard') ||
              lower.contains('spurious') ||
              lower.contains('misbranded') ||
              lower.contains('circular'))) {
        return line;
      }
    }
    return '';
  }

  String _composeDocumentSource({
    required String title,
    required String organisation,
  }) {
    if (title.isNotEmpty && organisation.isNotEmpty) {
      if (title.toUpperCase().contains(organisation.toUpperCase())) {
        return title;
      }
      return '$organisation — $title';
    }
    if (title.isNotEmpty) return title;
    return '';
  }

  ({String reportingMonth, String publicationDate}) _detectDocumentMonthAndDate(
    String pageText,
    String fileName,
  ) {
    final headerLines = pageText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(12)
        .join('\n');
    final combined = '$headerLines\n$fileName';
    var pubDate = '';
    var reportingMonth = '';

    // Match explicit month-name + year e.g. "November 2026", "Nov-2026",
    // "cdsco_nsq_nov_2026.pdf" (treats "_" as a separator, unlike \b).
    final nameYear = RegExp(
      r'(?:^|[\s_\-/.,])(January|February|March|April|May|June|July|August|September|Sept|October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[.,_\-\s]+(20\d{2})(?:$|[\s_\-/.,])',
      caseSensitive: false,
    ).firstMatch(combined);
    if (nameYear != null) {
      final m = _monthMap[nameYear.group(1)!.toUpperCase()];
      final y = nameYear.group(2)!;
      if (m != null) {
        reportingMonth = '$y-${m.toString().padLeft(2, '0')}';
      }
    }

    String? parseHeaderDateToken(String raw) {
      final clean = raw.trim();
      final iso = RegExp(
        r'^(20\d{2})[/\-.](1[0-2]|0?[1-9])[/\-.](3[01]|[12]\d|0?[1-9])$',
      ).firstMatch(clean);
      if (iso != null) {
        final y = int.parse(iso.group(1)!);
        final m = int.parse(iso.group(2)!);
        final d = int.parse(iso.group(3)!);
        if (d <= DateTime(y, m + 1, 0).day) {
          return '${y.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
        }
      }
      final dmy = RegExp(
        r'^(3[01]|[12]\d|0?[1-9])[/\-.](1[0-2]|0?[1-9])[/\-.](20\d{2})$',
      ).firstMatch(clean);
      if (dmy != null) {
        final d = int.parse(dmy.group(1)!);
        final m = int.parse(dmy.group(2)!);
        final y = int.parse(dmy.group(3)!);
        if (d <= DateTime(y, m + 1, 0).day) {
          return '${y.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
        }
      }
      final dNameY = RegExp(
        r'^(3[01]|[12]\d|0?[1-9])[\s\-.,]+(January|February|March|April|May|June|July|August|September|Sept|October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[\s\-.,]+(20\d{2})$',
        caseSensitive: false,
      ).firstMatch(clean);
      if (dNameY != null) {
        final d = int.parse(dNameY.group(1)!);
        final m = _monthMap[dNameY.group(2)!.toUpperCase()];
        final y = int.parse(dNameY.group(3)!);
        if (m != null && d <= DateTime(y, m + 1, 0).day) {
          return '${y.toString().padLeft(4, '0')}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
        }
      }
      return null;
    }

    // Prefer explicitly labeled publication/circular date in the header.
    final labeledDate = RegExp(
      r'(?:publication\s*date|dated?|published\s*on)\s*[:\-]\s*(20\d{2}[/\-.](?:1[0-2]|0?[1-9])[/\-.](?:3[01]|[12]\d|0?[1-9])|(?:3[01]|[12]\d|0?[1-9])[/\-.](?:1[0-2]|0?[1-9])[/\-.]20\d{2}|(?:3[01]|[12]\d|0?[1-9])[\s\-.,]+(?:January|February|March|April|May|June|July|August|September|Sept|October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[\s\-.,]+20\d{2})',
      caseSensitive: false,
    ).firstMatch(headerLines);
    if (labeledDate != null) {
      final parsed = parseHeaderDateToken(labeledDate.group(1)!);
      if (parsed != null) {
        pubDate = parsed;
        if (reportingMonth.isEmpty) {
          reportingMonth = parsed.substring(0, 7);
        }
      }
    }

    // Fallback: unlabeled full date strictly inside the header area (avoids
    // mistaking a medicine's expiry date in the body for the publication date).
    if (pubDate.isEmpty) {
      final unlabeled = RegExp(
        r'\b(20\d{2}[/\-.](?:1[0-2]|0?[1-9])[/\-.](?:3[01]|[12]\d|0?[1-9])|(?:3[01]|[12]\d|0?[1-9])[/\-.](?:1[0-2]|0?[1-9])[/\-.]20\d{2}|(?:3[01]|[12]\d|0?[1-9])[\s\-.,]+(?:January|February|March|April|May|June|July|August|September|Sept|October|November|December|Jan|Feb|Mar|Apr|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[\s\-.,]+20\d{2})\b',
        caseSensitive: false,
      ).firstMatch(headerLines);
      if (unlabeled != null) {
        final parsed = parseHeaderDateToken(unlabeled.group(1)!);
        if (parsed != null) {
          pubDate = parsed;
          if (reportingMonth.isEmpty) {
            reportingMonth = parsed.substring(0, 7);
          }
        }
      }
    }

    if (reportingMonth.isEmpty) {
      final ym = RegExp(
        r'(?:^|[\s_\-/.,])(20\d{2})[_\-/](0[1-9]|1[0-2])(?:$|[\s_\-/.,])',
      ).firstMatch(combined);
      if (ym != null) {
        reportingMonth = '${ym.group(1)}-${ym.group(2)}';
      }
    }

    return (reportingMonth: reportingMonth, publicationDate: pubDate);
  }

  /// Normalizes common printed medicine dates (`MM/YYYY`, `DD/MM/YYYY`,
  /// `MMM-YYYY`, `YYYY-MM-DD`, `MM/YY`) to clean display format (`MM/YYYY` or
  /// `DD/MM/YYYY`). Returns `null` if invalid or unrecognized.
  static String? normalizeDateText(String raw) {
    final s = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (s.isEmpty) return null;

    // YYYY-MM-DD
    final ymd = RegExp(r'^(20\d{2})[/\-.](0?[1-9]|1[0-2])[/\-.](0?[1-9]|[12]\d|3[01])$')
        .firstMatch(s);
    if (ymd != null) {
      final y = int.parse(ymd.group(1)!);
      final m = int.parse(ymd.group(2)!);
      final d = int.parse(ymd.group(3)!);
      if (d <= DateTime(y, m + 1, 0).day) {
        return '${d.toString().padLeft(2, '0')}/${m.toString().padLeft(2, '0')}/$y';
      }
      return null;
    }

    // DD/MM/YYYY or DD/MM/YY
    final dmy = RegExp(r'^(0?[1-9]|[12]\d|3[01])[/\-.](0?[1-9]|1[0-2])[/\-.](\d{2}|\d{4})$')
        .firstMatch(s);
    if (dmy != null) {
      final d = int.parse(dmy.group(1)!);
      final m = int.parse(dmy.group(2)!);
      var y = int.parse(dmy.group(3)!);
      if (y < 100) y += 2000;
      if (y >= 2000 && y <= 2045 && d <= DateTime(y, m + 1, 0).day) {
        return '${d.toString().padLeft(2, '0')}/${m.toString().padLeft(2, '0')}/$y';
      }
      return null;
    }

    // MMM-YYYY / MMM YYYY / MMM-YY
    final nameY = RegExp(
      r'^([A-Za-z]{3,9})[/\-.\s]+(\d{2}|\d{4})$',
    ).firstMatch(s);
    if (nameY != null) {
      final m = _monthMap[nameY.group(1)!.toUpperCase()];
      var y = int.parse(nameY.group(2)!);
      if (y < 100) y += 2000;
      if (m != null && y >= 2000 && y <= 2045) {
        return '${m.toString().padLeft(2, '0')}/$y';
      }
    }

    // DD-MMM-YYYY
    final dNameY = RegExp(
      r'^(0?[1-9]|[12]\d|3[01])[/\-.\s]+([A-Za-z]{3,9})[/\-.\s]+(\d{2}|\d{4})$',
    ).firstMatch(s);
    if (dNameY != null) {
      final d = int.parse(dNameY.group(1)!);
      final m = _monthMap[dNameY.group(2)!.toUpperCase()];
      var y = int.parse(dNameY.group(3)!);
      if (y < 100) y += 2000;
      if (m != null &&
          y >= 2000 &&
          y <= 2045 &&
          d <= DateTime(y, m + 1, 0).day) {
        return '${d.toString().padLeft(2, '0')}/${m.toString().padLeft(2, '0')}/$y';
      }
    }

    // MM/YYYY or MM/YY
    final my = RegExp(r'^(0?[1-9]|1[0-2])[/\-.](\d{2}|\d{4})$').firstMatch(s);
    if (my != null) {
      final m = int.parse(my.group(1)!);
      var y = int.parse(my.group(2)!);
      if (y < 100) y += 2000;
      if (y >= 2000 && y <= 2045) {
        return '${m.toString().padLeft(2, '0')}/$y';
      }
    }

    // YYYY-MM
    final ym = RegExp(r'^(20\d{2})[/\-.](0?[1-9]|1[0-2])$').firstMatch(s);
    if (ym != null) {
      final y = int.parse(ym.group(1)!);
      final m = int.parse(ym.group(2)!);
      return '${m.toString().padLeft(2, '0')}/$y';
    }

    return null;
  }

  String _normalizeCategory(String raw) {
    final u = raw.toUpperCase();
    if (u.contains('SPURIOUS')) return 'Spurious';
    if (u.contains('MISBRANDED')) return 'Misbranded';
    if (u.contains('ADULTERATED')) return 'Adulterated';
    if (u.contains('NSQ') || u.contains('NOT OF STANDARD')) return 'NSQ';
    return raw.trim();
  }

  String _inferRowCategory(String rowText, String defaultCategory) {
    final u = rowText.toUpperCase();
    if (u.contains('SPURIOUS')) return 'Spurious';
    if (u.contains('MISBRANDED')) return 'Misbranded';
    return defaultCategory;
  }

  String _cleanCell(String? raw) {
    if (raw == null) return '';
    return raw.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _cleanBatchCell(String? raw) {
    var s = _cleanCell(raw);
    s = s.replaceFirst(
      RegExp(r'^(?:BATCH|B\.?\s*NO\.?|LOT)\s*[:\-.\s]*', caseSensitive: false),
      '',
    );
    return s.trim();
  }
}

enum _ColKind {
  srNo,
  medicine,
  batch,
  mfgDate,
  expDate,
  manufacturer,
  category,
  state,
  reason,
  remarks,
}

class _TextFragment {
  const _TextFragment({
    required this.text,
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
    this.fontSize = 0,
  });

  final String text;
  final double left;
  final double right;
  final double top;
  final double bottom;
  final double fontSize;
}

class _VisualRow {
  _VisualRow({required this.fragments});

  final List<_TextFragment> fragments;

  double get avgTop =>
      fragments.map((f) => f.top).reduce((a, b) => a + b) / fragments.length;

  String get joinedText => fragments.map((f) => f.text).join(' ');
}

class _ColAnchor {
  const _ColAnchor({
    required this.kind,
    required this.centerX,
    required this.minX,
    required this.maxX,
  });

  final _ColKind kind;
  final double centerX;
  final double minX;
  final double maxX;
}

class _ColRange {
  const _ColRange({
    required this.kind,
    required this.startX,
    required this.endX,
    required this.minX,
    required this.maxX,
  });

  final _ColKind kind;
  final double startX;
  final double endX;
  final double minX;
  final double maxX;
}

class _TableColumnMap {
  const _TableColumnMap({required this.columns});

  final Map<_ColKind, _ColRange> columns;

  _ColKind? classify(_TextFragment frag) {
    final x = frag.left;
    for (final range in columns.values) {
      if (x >= range.startX && x < range.endX) {
        return range.kind;
      }
    }
    return null;
  }
}

class _AccumulatedRow {
  final Map<_ColKind, String> buffers = {};
  final List<String> rawLines = [];
}
