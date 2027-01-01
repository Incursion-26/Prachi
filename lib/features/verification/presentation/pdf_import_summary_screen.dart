import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../data/alert_database_repository.dart';
import '../data/cdsco_pdf_alert_parser.dart';
import '../data/pdf_alert_import_service.dart';

/// Editable manual-review draft wrapper around a [ParsedPdfAlertRow] so
/// admins can correct OCR/PDF parsing issues or skip rows without inventing
/// missing batch numbers.
class _ReviewRowDraft {
  _ReviewRowDraft({
    required this.source,
    required this.include,
    this.expanded = true,
  })  : medicineCtrl = TextEditingController(text: source.medicineName),
        batchCtrl = TextEditingController(text: source.batchNumber),
        manufacturerCtrl = TextEditingController(text: source.manufacturer),
        mfgDateCtrl = TextEditingController(text: source.mfgDate),
        expDateCtrl = TextEditingController(text: source.expiryDate),
        stateCtrl = TextEditingController(text: source.state),
        category = source.alertCategory.trim().isEmpty
            ? 'NSQ'
            : source.alertCategory;

  final ParsedPdfAlertRow source;
  bool include;
  bool expanded;
  bool removed = false;
  String category;
  final TextEditingController medicineCtrl;
  final TextEditingController batchCtrl;
  final TextEditingController manufacturerCtrl;
  final TextEditingController mfgDateCtrl;
  final TextEditingController expDateCtrl;
  final TextEditingController stateCtrl;

  ParsedPdfAlertRow toUpdatedRow({
    required String reportingMonth,
    required String publicationDate,
    required String sourceOrganisation,
  }) {
    final med = medicineCtrl.text.trim();
    final batch = batchCtrl.text.trim().toUpperCase();
    final mfg = manufacturerCtrl.text.trim();
    final mfgDate = mfgDateCtrl.text.trim();
    final expDate = expDateCtrl.text.trim();
    final state = stateCtrl.text.trim();

    final remainingIssues = <String>[];
    if (med.isEmpty) remainingIssues.add('Missing medicine/product name');
    final batchIssue = CdscoPdfAlertParser.validateBatchNumber(batch);
    if (batchIssue != null) remainingIssues.add(batchIssue);
    if (mfgDate.isNotEmpty &&
        CdscoPdfAlertParser.normalizeDateText(mfgDate) == null) {
      remainingIssues.add('Unrecognized MFG date format: "$mfgDate"');
    }
    if (expDate.isNotEmpty &&
        CdscoPdfAlertParser.normalizeDateText(expDate) == null) {
      remainingIssues.add('Unrecognized EXP date format: "$expDate"');
    }

    return ParsedPdfAlertRow(
      pageNumber: source.pageNumber,
      rawText: source.rawText,
      medicineName: med,
      manufacturer: mfg,
      batchNumber: batch,
      mfgDate: CdscoPdfAlertParser.normalizeDateText(mfgDate) ?? mfgDate,
      expiryDate: CdscoPdfAlertParser.normalizeDateText(expDate) ?? expDate,
      alertCategory: category,
      state: state,
      reportingMonth: reportingMonth,
      publicationDate: publicationDate,
      sourceOrganisation: sourceOrganisation,
      additionalInfo: source.additionalInfo,
      issues: remainingIssues,
    );
  }

  void dispose() {
    medicineCtrl.dispose();
    batchCtrl.dispose();
    manufacturerCtrl.dispose();
    mfgDateCtrl.dispose();
    expDateCtrl.dispose();
    stateCtrl.dispose();
  }
}

/// Review and confirmation screen shown after parsing a local CDSCO alert PDF.
///
/// Displays:
/// - Total detected, ready, duplicate, needs-correction, and failed counts.
/// - Responsive editable document metadata (month/year dropdowns, calendar
///   publication date picker with manual edit support, multi-line source &
///   HTTPS URL fields, category, official document confirmation).
/// - Inline editable cards for records missing fields or with date warnings.
/// - Expandable verbatim view of failed/unparseable rows (nothing discarded).
/// - Atomic offline SQLite commit button.
class PdfImportSummaryScreen extends ConsumerStatefulWidget {
  const PdfImportSummaryScreen({
    super.key,
    required this.stagedImport,
  });

  final PdfAlertStagedImport stagedImport;

  @override
  ConsumerState<PdfImportSummaryScreen> createState() =>
      _PdfImportSummaryScreenState();
}

class _PdfImportSummaryScreenState
    extends ConsumerState<PdfImportSummaryScreen> {
  static const List<String> _monthShortNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _monthLongNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static const Map<String, int> _monthNameLookup = {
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

  late final TextEditingController _pubDateCtrl;
  late final TextEditingController _sourceOrgCtrl;
  late final TextEditingController _sourceLabelCtrl;
  late final TextEditingController _sourceUrlCtrl;
  late final List<_ReviewRowDraft> _readyDrafts;
  late final List<_ReviewRowDraft> _reviewDrafts;

  int? _selectedReportingMonth;
  int? _selectedReportingYear;
  DateTime? _selectedPubDate;
  late final List<int> _yearOptions;

  late bool _monthAutoDetected;
  late bool _pubDateAutoDetected;
  late bool _sourceOrgAutoDetected;
  late bool _sourceLabelAutoDetected;

  late String _defaultCategory;
  bool _isOfficial = false;
  bool _isSaving = false;
  String? _urlError;
  String? _pubDateError;
  String? _reportingMonthError;
  String? _errorMessage;

  PdfAlertParseReport get _report => widget.stagedImport.report;

  @override
  void initState() {
    super.initState();
    final detectedMonthMatch = RegExp(r'^(20\d{2})-(0[1-9]|1[0-2])$')
        .firstMatch(_report.detectedReportingMonth.trim());
    if (detectedMonthMatch != null) {
      _selectedReportingYear = int.parse(detectedMonthMatch.group(1)!);
      _selectedReportingMonth = int.parse(detectedMonthMatch.group(2)!);
      _monthAutoDetected = true;
    } else {
      _monthAutoDetected = false;
    }

    final currentYear = DateTime.now().year;
    final minYear = math.min(2020, _selectedReportingYear ?? 2020);
    final maxYear = math.max(
      math.max(2035, currentYear + 2),
      _selectedReportingYear ?? currentYear,
    );
    _yearOptions = [for (var y = maxYear; y >= minYear; y--) y];

    final parsedPubDate = _parseFlexibleDate(_report.detectedPublicationDate);
    if (parsedPubDate != null) {
      _selectedPubDate = parsedPubDate;
      _pubDateCtrl = TextEditingController(text: _formatIsoDate(parsedPubDate));
      _pubDateAutoDetected = true;
    } else {
      _pubDateCtrl = TextEditingController(
        text: _report.detectedPublicationDate.trim(),
      );
      _pubDateAutoDetected = _report.detectedPublicationDate.trim().isNotEmpty;
    }

    _sourceOrgCtrl = TextEditingController(
      text: _report.detectedSourceOrganisation,
    );
    _sourceOrgAutoDetected = _report.detectedSourceOrganisation.trim().isNotEmpty;
    final autoDocSource = _report.detectedDocumentSource.trim();
    _sourceLabelAutoDetected = autoDocSource.isNotEmpty;
    _sourceLabelCtrl = TextEditingController(
      text: autoDocSource.isNotEmpty ? autoDocSource : widget.stagedImport.fileName,
    );
    _sourceUrlCtrl = TextEditingController();
    _defaultCategory = _report.detectedCategory;
    _isOfficial = _report.detectedSourceOrganisation.toUpperCase().contains('CDSCO') ||
        _report.detectedSourceOrganisation.toUpperCase().contains('FDA');

    _readyDrafts = _report.readyRecords
        .map(
          (row) => _ReviewRowDraft(
            source: row,
            include: true,
            expanded: false,
          ),
        )
        .toList();
    // Safety rule: uncertain/flagged records are unchecked by default so they
    // are never automatically imported without explicit user review.
    _reviewDrafts = _report.needsReviewRecords
        .map(
          (row) => _ReviewRowDraft(
            source: row,
            include: false,
            expanded: true,
          ),
        )
        .toList();
  }

  @override
  void dispose() {
    _pubDateCtrl.dispose();
    _sourceOrgCtrl.dispose();
    _sourceLabelCtrl.dispose();
    _sourceUrlCtrl.dispose();
    for (final draft in _readyDrafts) {
      draft.dispose();
    }
    for (final draft in _reviewDrafts) {
      draft.dispose();
    }
    super.dispose();
  }

  String get _composedReportingMonth {
    if (_selectedReportingYear == null || _selectedReportingMonth == null) {
      return '';
    }
    final m = _selectedReportingMonth!.toString().padLeft(2, '0');
    return '$_selectedReportingYear-$m';
  }

  static String _formatIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String _formatReadableDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final mon = _monthShortNames[dt.month - 1];
    return '$d $mon ${dt.year}';
  }

  static DateTime? _parseFlexibleDate(String raw) {
    final s = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (s.isEmpty) return null;

    // YYYY-MM-DD
    final iso = RegExp(r'^(20\d{2})[/\-.](1[0-2]|0?[1-9])[/\-.](3[01]|[12]\d|0?[1-9])$')
        .firstMatch(s);
    if (iso != null) {
      final y = int.parse(iso.group(1)!);
      final m = int.parse(iso.group(2)!);
      final d = int.parse(iso.group(3)!);
      if (d <= DateTime(y, m + 1, 0).day) return DateTime(y, m, d);
      return null;
    }

    // DD/MM/YYYY or DD-MM-YYYY
    final dmy = RegExp(r'^(3[01]|[12]\d|0?[1-9])[/\-.](1[0-2]|0?[1-9])[/\-.](20\d{2})$')
        .firstMatch(s);
    if (dmy != null) {
      final d = int.parse(dmy.group(1)!);
      final m = int.parse(dmy.group(2)!);
      final y = int.parse(dmy.group(3)!);
      if (d <= DateTime(y, m + 1, 0).day) return DateTime(y, m, d);
      return null;
    }

    // DD MMM YYYY / DD-MMM-YYYY
    final dNameY = RegExp(r'^(3[01]|[12]\d|0?[1-9])[\s\-.,]+([A-Za-z]{3,9})[\s\-.,]+(20\d{2})$')
        .firstMatch(s);
    if (dNameY != null) {
      final d = int.parse(dNameY.group(1)!);
      final m = _monthNameLookup[dNameY.group(2)!.toUpperCase()];
      final y = int.parse(dNameY.group(3)!);
      if (m != null && d <= DateTime(y, m + 1, 0).day) {
        return DateTime(y, m, d);
      }
      return null;
    }

    return null;
  }

  static String? _validateSourceUrl(String raw, AppLocalizations l10n) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (RegExp(r'\s').hasMatch(trimmed)) {
      return l10n.pdfUrlSpacesError;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return l10n.pdfUrlInvalidError;
    }
    if (uri.scheme.toLowerCase() != 'https') {
      return l10n.pdfUrlHttpsOnlyError;
    }
    if (!uri.host.contains('.') && uri.host.toLowerCase() != 'localhost') {
      return l10n.pdfUrlDomainError;
    }
    return null;
  }

  Future<void> _pickPublicationDate() async {
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;
    final now = DateTime.now();
    final initial = _selectedPubDate ??
        (_selectedReportingYear != null && _selectedReportingMonth != null
            ? DateTime(_selectedReportingYear!, _selectedReportingMonth!, 1)
            : now);
    final clampedInitial = initial.isBefore(DateTime(2015))
        ? DateTime(2015)
        : (initial.isAfter(DateTime(2045, 12, 31))
            ? DateTime(2045, 12, 31)
            : initial);

    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: DateTime(2015),
      lastDate: DateTime(2045, 12, 31),
      helpText: l10n.pdfPickPubDateTooltip,
    );
    if (!mounted || picked == null) return;

    setState(() {
      _selectedPubDate = picked;
      _pubDateCtrl.text = _formatIsoDate(picked);
      _pubDateError = null;
      _pubDateAutoDetected = false;
      // Keep reporting month unset if user prefers changing it independently,
      // only pre-fill if both month & year are currently empty.
      if (_selectedReportingMonth == null && _selectedReportingYear == null) {
        _selectedReportingYear = picked.year;
        _selectedReportingMonth = picked.month;
        _reportingMonthError = null;
      }
    });
  }

  void _onPubDateTextChanged(String value) {
    final l10n = context.l10n;
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _selectedPubDate = null;
        _pubDateError = null;
        _pubDateAutoDetected = false;
      });
      return;
    }
    final parsed = _parseFlexibleDate(trimmed);
    setState(() {
      _selectedPubDate = parsed;
      _pubDateAutoDetected = false;
      _pubDateError = parsed == null ? l10n.pdfPubDateFormatError : null;
    });
  }

  void _onUrlChanged(String value) {
    final l10n = context.l10n;
    setState(() {
      _urlError = _validateSourceUrl(value, l10n);
    });
  }

  Future<void> _commitToDatabase() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    final l10n = context.l10n;

    final partialMonth =
        (_selectedReportingMonth == null) != (_selectedReportingYear == null);
    if (partialMonth) {
      setState(() {
        _reportingMonthError = l10n.pdfMonthPartialError;
        _errorMessage = _reportingMonthError;
      });
      return;
    }

    final rawPubDate = _pubDateCtrl.text.trim();
    DateTime? validPubDate;
    if (rawPubDate.isNotEmpty) {
      validPubDate = _parseFlexibleDate(rawPubDate);
      if (validPubDate == null) {
        setState(() {
          _pubDateError = l10n.pdfPubDateFormatError;
          _errorMessage = l10n.pdfPubDateFixError;
        });
        return;
      }
    }

    final urlText = _sourceUrlCtrl.text.trim();
    final urlValidationError = _validateSourceUrl(urlText, l10n);
    if (urlValidationError != null) {
      setState(() {
        _urlError = urlValidationError;
        _errorMessage = urlValidationError;
      });
      return;
    }

    final month = _composedReportingMonth;
    final pubDate = validPubDate != null
        ? _formatIsoDate(validPubDate)
        : month;
    final sourceOrg = _sourceOrgCtrl.text.trim();
    final sourceLabel = _sourceLabelCtrl.text.trim().isNotEmpty
        ? _sourceLabelCtrl.text.trim()
        : widget.stagedImport.fileName;

    final approved = <ParsedPdfAlertRow>[
      ..._readyDrafts
          .where((d) => !d.removed && d.include)
          .map(
            (d) => d.toUpdatedRow(
              reportingMonth: month,
              publicationDate: pubDate,
              sourceOrganisation: sourceOrg,
            ),
          ),
      ..._reviewDrafts
          .where((d) => !d.removed && d.include)
          .map(
            (d) => d.toUpdatedRow(
              reportingMonth: month,
              publicationDate: pubDate,
              sourceOrganisation: sourceOrg,
            ),
          ),
    ];

    if (approved.isEmpty) {
      setState(() {
        _errorMessage = l10n.pdfNoRecordsSelectedError;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _urlError = null;
      _pubDateError = null;
      _reportingMonthError = null;
    });

    try {
      final result = await ref.read(pdfAlertImportServiceProvider).commitImport(
            staged: widget.stagedImport,
            approvedRecords: approved,
            reportingMonth: month,
            publicationDate: pubDate,
            sourceOrganisation: sourceOrg,
            sourceLabel: sourceLabel,
            defaultCategory: _defaultCategory,
            isOfficial: _isOfficial,
            sourceUrl: urlText.isEmpty ? null : urlText,
          );
      if (!mounted) return;
      Navigator.of(context).pop<AlertImportCommitReport>(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = l10n.pdfCommitErrorMsg('$e');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final selectedReadyCount =
        _readyDrafts.where((d) => !d.removed && d.include).length;
    final selectedReviewCount =
        _reviewDrafts.where((d) => !d.removed && d.include).length;
    final totalToImport = selectedReadyCount + selectedReviewCount;
    final shortHash = widget.stagedImport.checksumSha256.length >= 12
        ? widget.stagedImport.checksumSha256.substring(0, 12)
        : widget.stagedImport.checksumSha256;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(l10n.pdfReviewScreenTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // File info header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.picture_as_pdf_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.stagedImport.fileName,
                            softWrap: true,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_report.pageCount} page(s) · '
                      '${(widget.stagedImport.fileSizeBytes / 1024).toStringAsFixed(1)} KB · '
                      'SHA-256: $shortHash...',
                      softWrap: true,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (_report.detectedDocumentTitle.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Title: ${_report.detectedDocumentTitle}',
                        softWrap: true,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                    if (_report.detectedSourceOrganisation.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.pdfSummaryIssuingOrg}: ${_report.detectedSourceOrganisation}',
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Summary stats grid
              _buildSummaryGrid(),
              const SizedBox(height: 12),

              // Warnings (including image-only PDF alert)
              if (_report.warnings.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warningBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.warning.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              l10n.pdfParserNotesTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final w in _report.warnings)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 3),
                          child: Text(
                            '• $w',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Document metadata editor
              _buildMetadataForm(textTheme),
              const SizedBox(height: 16),

              // Records requiring manual review (unchecked by default for safety)
              if (_reviewDrafts.isNotEmpty) ...[
                Text(
                  l10n.pdfNeedsCorrectionHeading(
                    _reviewDrafts.where((d) => !d.removed).length,
                  ),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.pdfNeedsCorrectionSubtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _reviewDrafts.length; i++)
                  _buildReviewCard(
                    _reviewDrafts[i],
                    i,
                    isUncertain: true,
                  ),
                const SizedBox(height: 14),
              ],

              // Ready records review table (all rows editable & removable)
              if (_readyDrafts.isNotEmpty) ...[
                Text(
                  l10n.pdfExtractedHeading(
                    selectedReadyCount,
                    _readyDrafts.length,
                  ),
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.pdfExtractedSubtitle,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _readyDrafts.length; i++)
                  _buildReviewCard(
                    _readyDrafts[i],
                    i,
                    isUncertain: false,
                  ),
                const SizedBox(height: 14),
              ],

              // Duplicates skipped
              if (_report.duplicateRecords.isNotEmpty) ...[
                Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    title: Text(
                      l10n.pdfDuplicatesHeading(_report.duplicateRecords.length),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    children: [
                      for (final dup in _report.duplicateRecords)
                        ListTile(
                          dense: true,
                          title: Text(dup.medicineName),
                          subtitle: Text(
                            '${l10n.alertBatchLabel(dup.batchNumber)} · p.${dup.pageNumber}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Failed/unparseable rows retained verbatim
              if (_report.failedRows.isNotEmpty) ...[
                Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.4),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    title: Text(
                      l10n.pdfFailedHeading(_report.failedRows.length),
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                    children: [
                      for (final failed in _report.failedRows)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Page ${failed.pageNumber}: ${failed.reason}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  failed.rawText,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              if (_errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              ElevatedButton.icon(
                onPressed: _isSaving || totalToImport == 0
                    ? null
                    : _commitToDatabase,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_alt_rounded),
                label: Text(
                  _isSaving
                      ? l10n.pdfSaveOfflineProgress
                      : l10n.pdfImportCountButton(totalToImport),
                  textAlign: TextAlign.center,
                  softWrap: true,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryGrid() {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _SummaryTile(
          label: l10n.pdfStatDetected,
          count: _report.totalDetected,
          color: AppColors.textPrimary,
          bg: AppColors.surface,
        ),
        _SummaryTile(
          label: l10n.pdfStatReady,
          count: _report.readyRecords.length,
          color: AppColors.primary,
          bg: AppColors.primaryLight,
        ),
        _SummaryTile(
          label: l10n.pdfStatDuplicates,
          count: _report.duplicateRecords.length,
          color: AppColors.textSecondary,
          bg: AppColors.surface,
        ),
        _SummaryTile(
          label: l10n.pdfStatNeedsReview,
          count: _report.needsReviewRecords.length,
          color: AppColors.warning,
          bg: AppColors.warningBackground,
        ),
        _SummaryTile(
          label: l10n.pdfStatFailed,
          count: _report.failedRows.length,
          color: AppColors.error,
          bg: AppColors.errorBackground,
        ),
      ],
    );
  }

  Widget _buildMetadataForm(TextTheme textTheme) {
    final l10n = context.l10n;
    final readablePubDate = _selectedPubDate != null
        ? _formatReadableDate(_selectedPubDate!)
        : null;
    final composedMonth = _composedReportingMonth;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 460;

          final monthDropdown = DropdownButtonFormField<int?>(
            key: ValueKey('reporting-month-$_selectedReportingMonth'),
            initialValue: _selectedReportingMonth,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.pdfMonthLabel,
              errorText: _reportingMonthError != null ? '' : null,
              errorStyle: const TextStyle(height: 0, fontSize: 0),
            ),
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text(
                  l10n.commonNotSet,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              for (var m = 1; m <= 12; m++)
                DropdownMenuItem<int?>(
                  value: m,
                  child: Text(
                    _monthLongNames[m - 1],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedReportingMonth = value;
                _monthAutoDetected = false;
                _reportingMonthError = null;
                if (_errorMessage == l10n.pdfMonthPartialError) {
                  _errorMessage = null;
                }
              });
            },
          );

          final yearDropdown = DropdownButtonFormField<int?>(
            key: ValueKey('reporting-year-$_selectedReportingYear'),
            initialValue: _selectedReportingYear,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.pdfYearLabel,
              errorText: _reportingMonthError != null ? '' : null,
              errorStyle: const TextStyle(height: 0, fontSize: 0),
            ),
            items: [
              DropdownMenuItem<int?>(
                value: null,
                child: Text(
                  l10n.commonNotSet,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              for (final y in _yearOptions)
                DropdownMenuItem<int?>(
                  value: y,
                  child: Text(
                    '$y',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (value) {
              setState(() {
                _selectedReportingYear = value;
                _monthAutoDetected = false;
                _reportingMonthError = null;
                if (_errorMessage == l10n.pdfMonthPartialError) {
                  _errorMessage = null;
                }
              });
            },
          );

          final categoryDropdown = DropdownButtonFormField<String>(
            initialValue: const ['NSQ', 'Spurious', 'Misbranded']
                    .contains(_defaultCategory)
                ? _defaultCategory
                : 'NSQ',
            isExpanded: true,
            decoration: InputDecoration(
              labelText: l10n.pdfDefaultCategoryLabel,
            ),
            items: [
              DropdownMenuItem(
                value: 'NSQ',
                child: Text(l10n.pdfCategoryNsq, overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'Spurious',
                child: Text(l10n.pdfCategorySpurious, overflow: TextOverflow.ellipsis),
              ),
              DropdownMenuItem(
                value: 'Misbranded',
                child: Text(l10n.pdfCategoryMisbranded, overflow: TextOverflow.ellipsis),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _defaultCategory = value);
            },
          );

          final sourceOrgField = TextField(
            controller: _sourceOrgCtrl,
            minLines: 1,
            maxLines: 2,
            onChanged: (_) {
              if (_sourceOrgAutoDetected) {
                setState(() => _sourceOrgAutoDetected = false);
              }
            },
            decoration: InputDecoration(
              labelText: l10n.pdfSourceOrgLabel,
              hintText: l10n.pdfSourceOrgHint,
              helperText: _sourceOrgAutoDetected
                  ? l10n.pdfSourceOrgAutoHelper
                  : l10n.pdfSourceOrgOptionalHelper,
            ),
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.pdfMetaSectionTitle,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.pdfMetaSectionSubtitle,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),

              // 1. Reporting Month (Month + Year pickers -> YYYY-MM)
              _FieldHeaderRow(
                label: l10n.pdfSummaryReportingMonth,
                badgeText: _monthAutoDetected
                    ? l10n.pdfAutoDetectedBadge
                    : (composedMonth.isNotEmpty ? composedMonth : null),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(flex: 3, child: monthDropdown),
                  const SizedBox(width: 10),
                  Expanded(flex: 2, child: yearDropdown),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _reportingMonthError ??
                    (composedMonth.isNotEmpty
                        ? l10n.pdfStoredAs(composedMonth)
                        : l10n.pdfMonthNotDetected),
                style: TextStyle(
                  fontSize: 11.5,
                  color: _reportingMonthError != null
                      ? AppColors.error
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),

              // 2. Publication Date (DatePicker + manual edit)
              _FieldHeaderRow(
                label: l10n.pdfSummaryPublicationDate,
                badgeText: _pubDateAutoDetected ? l10n.pdfAutoDetectedBadge : null,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _pubDateCtrl,
                keyboardType: TextInputType.datetime,
                onChanged: _onPubDateTextChanged,
                decoration: InputDecoration(
                  hintText: l10n.pdfPubDateHint,
                  errorText: _pubDateError,
                  helperText: readablePubDate != null
                      ? l10n.pdfPubDateSelectedHelper(readablePubDate)
                      : l10n.pdfPubDateOptionalHelper,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_pubDateCtrl.text.isNotEmpty)
                        IconButton(
                          tooltip: l10n.pdfClearPubDateTooltip,
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _pubDateCtrl.clear();
                            _onPubDateTextChanged('');
                          },
                        ),
                      IconButton(
                        tooltip: l10n.pdfPickPubDateTooltip,
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        onPressed: _pickPublicationDate,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Default Category & Source Organisation (responsive stack/row)
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: categoryDropdown),
                    const SizedBox(width: 12),
                    Expanded(child: sourceOrgField),
                  ],
                )
              else ...[
                categoryDropdown,
                const SizedBox(height: 14),
                sourceOrgField,
              ],
              const SizedBox(height: 14),

              // 4. Document Source (multi-line for long filenames/titles)
              _FieldHeaderRow(
                label: l10n.pdfDocSourceLabel,
                badgeText: _sourceLabelAutoDetected ? l10n.pdfAutoDetectedBadge : null,
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _sourceLabelCtrl,
                minLines: 2,
                maxLines: 4,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                onChanged: (_) {
                  if (_sourceLabelAutoDetected) {
                    setState(() => _sourceLabelAutoDetected = false);
                  }
                },
                decoration: InputDecoration(
                  labelText: l10n.pdfDocSourceLabel,
                  hintText: l10n.pdfDocSourceHint,
                  helperText: l10n.pdfDocSourceHelper,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 14),

              // 5. Official Source URL (multi-line, validated HTTPS, never truncated)
              TextField(
                controller: _sourceUrlCtrl,
                minLines: 1,
                maxLines: 4,
                keyboardType: TextInputType.url,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: _onUrlChanged,
                decoration: InputDecoration(
                  labelText: l10n.pdfSourceUrlLabel,
                  hintText: 'https://cdsco.gov.in/...',
                  helperText: l10n.pdfSourceUrlHelper,
                  errorText: _urlError,
                  alignLabelWithHint: true,
                  suffixIcon: _sourceUrlCtrl.text.isNotEmpty
                      ? IconButton(
                          tooltip: l10n.pdfClearUrlTooltip,
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _sourceUrlCtrl.clear();
                            _onUrlChanged('');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),

              // Official regulator confirmation
              Material(
                color: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  value: _isOfficial,
                  onChanged: (v) => setState(() => _isOfficial = v ?? false),
                  title: Text(
                    l10n.pdfConfirmOfficialTitle,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    l10n.pdfConfirmOfficialSubtitle,
                    style: const TextStyle(fontSize: 11.5),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReviewCard(
    _ReviewRowDraft draft,
    int index, {
    required bool isUncertain,
  }) {
    final l10n = context.l10n;
    final borderColor = draft.removed
        ? AppColors.border
        : isUncertain
            ? AppColors.warning.withValues(alpha: 0.55)
            : AppColors.border;

    InputDecoration fieldDecoration(
      String label, {
      String? hint,
      bool highlightWarning = false,
    }) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
        enabledBorder: highlightWarning
            ? OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppColors.warning.withValues(alpha: 0.8),
                  width: 1.2,
                ),
              )
            : null,
      );
    }

    final medMissing = draft.medicineCtrl.text.trim().isEmpty;
    final batchIssue =
        CdscoPdfAlertParser.validateBatchNumber(draft.batchCtrl.text);
    final mfgMissing = draft.manufacturerCtrl.text.trim().isEmpty;
    final mfgDateBad = draft.mfgDateCtrl.text.trim().isNotEmpty &&
        CdscoPdfAlertParser.normalizeDateText(draft.mfgDateCtrl.text) == null;
    final expDateBad = draft.expDateCtrl.text.trim().isNotEmpty &&
        CdscoPdfAlertParser.normalizeDateText(draft.expDateCtrl.text) == null;

    if (draft.removed) {
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.pdfRemovedRowLabel(
                  draft.medicineCtrl.text.trim().isEmpty
                      ? '#${index + 1}'
                      : draft.medicineCtrl.text.trim(),
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  decoration: TextDecoration.lineThrough,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => draft.removed = false),
              child: Text(l10n.commonRestore),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 300;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: draft.include,
                    onChanged: (v) => setState(() => draft.include = v ?? false),
                    visualDensity: VisualDensity.compact,
                  ),
                  Expanded(
                    child: Text(
                      isUncertain
                          ? 'Review #${index + 1} (p.${draft.source.pageNumber})'
                          : (draft.medicineCtrl.text.trim().isEmpty
                              ? 'Record #${index + 1} (p.${draft.source.pageNumber})'
                              : draft.medicineCtrl.text.trim()),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: const ['NSQ', 'Spurious', 'Misbranded']
                              .contains(draft.category)
                          ? draft.category
                          : 'NSQ',
                      isDense: true,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      items: [
                        DropdownMenuItem(value: 'NSQ', child: Text(l10n.pdfCategoryNsq)),
                        DropdownMenuItem(
                          value: 'Spurious',
                          child: Text(l10n.pdfCategorySpurious),
                        ),
                        DropdownMenuItem(
                          value: 'Misbranded',
                          child: Text(l10n.pdfCategoryMisbranded),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => draft.category = v);
                      },
                    ),
                  ),
                ],
              ),
              if (!draft.expanded) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 10, right: 6, bottom: 4),
                  child: Text(
                    [
                      l10n.alertBatchLabel(
                        draft.batchCtrl.text.trim().isEmpty
                            ? '—'
                            : draft.batchCtrl.text.trim(),
                      ),
                      if (draft.manufacturerCtrl.text.trim().isNotEmpty)
                        draft.manufacturerCtrl.text.trim(),
                      if (draft.mfgDateCtrl.text.trim().isNotEmpty)
                        '${l10n.ocrMfgBadge}: ${draft.mfgDateCtrl.text.trim()}',
                      if (draft.expDateCtrl.text.trim().isNotEmpty)
                        '${l10n.ocrExpBadge}: ${draft.expDateCtrl.text.trim()}',
                      if (draft.stateCtrl.text.trim().isNotEmpty)
                        draft.stateCtrl.text.trim(),
                      'p.${draft.source.pageNumber}',
                    ].join(' · '),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
              if (draft.source.issues.isNotEmpty) ...[
                for (final issue in draft.source.issues)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3, left: 8),
                    child: Text(
                      '• $issue',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
              ],
              if (draft.expanded) ...[
                TextField(
                  controller: draft.medicineCtrl,
                  minLines: 1,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  decoration: fieldDecoration(
                    l10n.pdfMedNameLabel,
                    highlightWarning: medMissing,
                  ),
                ),
                const SizedBox(height: 10),
                if (isNarrow) ...[
                  TextField(
                    controller: draft.batchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: fieldDecoration(
                      l10n.pdfBatchLabel,
                      hint: l10n.pdfLeaveBlankIfUnknown,
                      highlightWarning: batchIssue != null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: draft.stateCtrl,
                    decoration: fieldDecoration(l10n.pdfStateLabel),
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: draft.batchCtrl,
                          onChanged: (_) => setState(() {}),
                          decoration: fieldDecoration(
                            l10n.pdfBatchLabel,
                            hint: l10n.pdfLeaveBlankIfUnknown,
                            highlightWarning: batchIssue != null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: draft.stateCtrl,
                          decoration: fieldDecoration(l10n.pdfStateLabel),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 10),
                TextField(
                  controller: draft.manufacturerCtrl,
                  minLines: 1,
                  maxLines: 2,
                  onChanged: (_) => setState(() {}),
                  decoration: fieldDecoration(
                    l10n.pdfManufacturerLabel,
                    highlightWarning: mfgMissing && isUncertain,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: draft.mfgDateCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: fieldDecoration(
                          l10n.pdfMfgDateLabel,
                          hint: 'MM/YYYY',
                          highlightWarning: mfgDateBad,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: draft.expDateCtrl,
                        onChanged: (_) => setState(() {}),
                        decoration: fieldDecoration(
                          l10n.pdfExpDateLabel,
                          hint: 'MM/YYYY',
                          highlightWarning: expDateBad,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              Wrap(
                spacing: 4,
                alignment: WrapAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => draft.expanded = !draft.expanded),
                    icon: Icon(
                      draft.expanded ? Icons.unfold_less : Icons.edit_outlined,
                      size: 16,
                    ),
                    label: Text(
                      draft.expanded ? l10n.commonCollapse : l10n.commonEdit,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      draft.removed = true;
                      draft.include = false;
                    }),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: Text(l10n.commonRemove),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FieldHeaderRow extends StatelessWidget {
  const _FieldHeaderRow({
    required this.label,
    this.badgeText,
  });

  final String label;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (badgeText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              badgeText!,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
  });

  final String label;
  final int count;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 92),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
