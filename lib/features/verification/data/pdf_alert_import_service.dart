import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alert_database_repository.dart';
import 'cdsco_pdf_alert_parser.dart';

/// Holds a parsed local PDF report plus its file checksum before committing.
class PdfAlertStagedImport {
  const PdfAlertStagedImport({
    required this.fileName,
    required this.fileSizeBytes,
    required this.checksumSha256,
    required this.report,
  });

  final String fileName;
  final int fileSizeBytes;
  final String checksumSha256;
  final PdfAlertParseReport report;
}

/// Offline service that picks local government alert PDFs, parses them via
/// [CdscoPdfAlertParser], checks duplicates against SQLite, and commits
/// administrator-reviewed records atomically.
class PdfAlertImportService {
  const PdfAlertImportService({
    required this._repository,
    this._parser = const CdscoPdfAlertParser(),
  });

  final AlertDatabaseRepository _repository;
  final CdscoPdfAlertParser _parser;

  /// Opens the native Android/platform document picker for a local `.pdf` file,
  /// parses it completely offline, and returns a staged review object (or `null`
  /// if the user canceled the picker).
  Future<PdfAlertStagedImport?> pickAndParsePdf({
    void Function(String status)? onProgress,
  }) async {
    onProgress?.call('Opening file picker...');
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Select official CDSCO alert PDF',
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (picked == null) return null;

    final fileName = picked.name.trim().isEmpty ? 'alert.pdf' : picked.name;
    final lowerName = fileName.toLowerCase();
    if (!lowerName.endsWith('.pdf')) {
      throw FormatException(
        'Unsupported file "$fileName". Please select a .pdf document.',
      );
    }

    onProgress?.call('Reading PDF file...');
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      throw const FormatException('The selected PDF file is empty.');
    }

    return parsePdfBytes(
      bytes,
      fileName: fileName,
      onProgress: onProgress,
    );
  }

  /// Parses raw PDF bytes completely offline, checking existing SQLite keys
  /// for cross-month duplicate prevention.
  Future<PdfAlertStagedImport> parsePdfBytes(
    Uint8List bytes, {
    required String fileName,
    void Function(String status)? onProgress,
  }) async {
    onProgress?.call('Computing file checksum...');
    final checksum = sha256.convert(bytes).toString();

    onProgress?.call('Checking existing offline records...');
    final existingKeys = await _repository.getExistingAlertKeys();

    onProgress?.call('Extracting text from PDF pages...');
    final report = _parser.parseBytes(
      bytes,
      fileName: fileName,
      existingAlertKeys: existingKeys,
      onPageProgress: (current, total) {
        onProgress?.call('Parsing page $current of $total...');
      },
    );

    return PdfAlertStagedImport(
      fileName: fileName,
      fileSizeBytes: bytes.length,
      checksumSha256: checksum,
      report: report,
    );
  }

  /// Commits reviewed records atomically into the local SQLite database while
  /// preserving all existing months.
  Future<AlertImportCommitReport> commitImport({
    required PdfAlertStagedImport staged,
    required List<ParsedPdfAlertRow> approvedRecords,
    required String reportingMonth,
    required String publicationDate,
    required String sourceOrganisation,
    required String sourceLabel,
    required String defaultCategory,
    required bool isOfficial,
    String? sourceUrl,
    String? notes,
    bool replaceSampleData = false,
  }) {
    return _repository.commitPdfImportRecords(
      records: approvedRecords,
      fileName: staged.fileName,
      checksumSha256: staged.checksumSha256,
      reportingMonth: reportingMonth,
      publicationDate: publicationDate,
      sourceOrganisation: sourceOrganisation,
      sourceLabel: sourceLabel,
      defaultCategory: defaultCategory,
      isOfficial: isOfficial,
      duplicateCount: staged.report.duplicateRecords.length,
      failedCount: staged.report.failedRows.length,
      totalDetected: staged.report.totalDetected,
      needsReviewCount: staged.report.needsReviewRecords.length,
      sourceUrl: sourceUrl,
      notes: notes,
      replaceSampleData: replaceSampleData,
    );
  }
}

final pdfAlertImportServiceProvider = Provider<PdfAlertImportService>((ref) {
  return PdfAlertImportService(
    repository: ref.watch(alertDatabaseRepositoryProvider),
  );
});
