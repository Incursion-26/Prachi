import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../customer/widgets/customer_drawer.dart';
import '../../customer/widgets/customer_top_bar.dart';
import '../../supplier/widgets/supplier_drawer.dart';
import '../../supplier/widgets/supplier_top_bar.dart';
import '../../vendor/widgets/vendor_drawer.dart';
import '../../vendor/widgets/vendor_top_bar.dart';
import '../../verification/data/alert_database_repository.dart';
import '../../verification/data/pdf_alert_import_service.dart';
import '../../verification/domain/verification_models.dart';
import '../../verification/presentation/database_status_card.dart';
import '../../verification/presentation/pdf_import_summary_screen.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';

class GovernmentAlertListScreen extends ConsumerStatefulWidget {
  const GovernmentAlertListScreen({
    super.key,
    this.isCustomer = false,
    this.isVendor = false,
    this.isSupplier = false,
  });

  final bool isCustomer;
  final bool isVendor;
  final bool isSupplier;

  @override
  ConsumerState<GovernmentAlertListScreen> createState() =>
      _GovernmentAlertListScreenState();
}

class _GovernmentAlertListScreenState
    extends ConsumerState<GovernmentAlertListScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchController = TextEditingController();
  String _query = '';
  String _categoryFilter = 'all';
  String _monthFilter = '';
  bool _isUpdating = false;
  bool _isImportingPdf = false;
  String? _importProgressLabel;
  String? _importError;
  String? _updateFeedback;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _checkForUpdates() async {
    if (_isUpdating) return;
    setState(() {
      _isUpdating = true;
      _updateFeedback = null;
    });

    try {
      final result =
          await ref.read(alertUpdateServiceProvider).checkAndApplyUpdate();
      if (!mounted) return;
      setState(() => _updateFeedback = result.message);
      ref.invalidate(networkConnectivityProvider);
      ref.invalidate(alertDatasetInfoProvider);
      ref.invalidate(medicineAlertsProvider);
    } catch (e) {
      if (mounted) {
        final l10n = context.l10n;
        setState(() {
          _updateFeedback = l10n.pdfUpdateFailedMsg('$e');
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _importLocalPdf() async {
    if (_isImportingPdf) return;
    final l10n = context.l10n;
    setState(() {
      _isImportingPdf = true;
      _importError = null;
      _importProgressLabel = l10n.pdfOpeningPicker;
    });

    try {
      final staged =
          await ref.read(pdfAlertImportServiceProvider).pickAndParsePdf(
        onProgress: (status) {
          if (mounted) {
            setState(() => _importProgressLabel = status);
          }
        },
      );
      if (!mounted || staged == null) {
        return;
      }

      setState(() {
        _isImportingPdf = false;
        _importProgressLabel = null;
      });

      final commitReport = await Navigator.of(context)
          .push<AlertImportCommitReport>(
        MaterialPageRoute(
          builder: (_) => PdfImportSummaryScreen(stagedImport: staged),
        ),
      );
      if (!mounted || commitReport == null) return;

      ref.invalidate(alertDatasetInfoProvider);
      ref.invalidate(medicineAlertsProvider);

      final summary = l10n.pdfImportedFeedback(
        commitReport.insertedCount,
        commitReport.duplicateCount,
        commitReport.skippedInvalidCount,
      );
      setState(() => _updateFeedback = summary);
      await _showImportSummaryDialog(commitReport);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _importError = l10n.pdfImportFailedMsg('$e');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isImportingPdf = false;
          _importProgressLabel = null;
        });
      }
    }
  }

  Future<void> _showImportSummaryDialog(AlertImportCommitReport report) {
    final l10n = context.l10n;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.pdfSummaryDialogTitle,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailLine(
                label: l10n.pdfSummaryTotalDetected,
                value: '${report.totalDetected}',
              ),
              _DetailLine(
                label: l10n.pdfSummaryImported,
                value: '${report.insertedCount}',
              ),
              _DetailLine(
                label: l10n.pdfSummaryDuplicatesSkipped,
                value: '${report.duplicateCount}',
              ),
              _DetailLine(
                label: l10n.pdfSummaryInvalidFailed,
                value: '${report.skippedInvalidCount}',
              ),
              _DetailLine(
                label: l10n.pdfSummaryNeedsCorrection,
                value: '${report.needsReviewCount}',
              ),
              const Divider(height: 16, color: AppColors.border),
              if (report.sourceDocument.isNotEmpty)
                _DetailLine(label: l10n.pdfSummarySource, value: report.sourceDocument),
              if (report.sourceOrganisation.isNotEmpty)
                _DetailLine(
                  label: l10n.pdfSummaryIssuingOrg,
                  value: report.sourceOrganisation,
                ),
              if (report.reportingMonth.isNotEmpty)
                _DetailLine(
                  label: l10n.pdfSummaryReportingMonth,
                  value: report.reportingMonth,
                ),
              if (report.publicationDate.isNotEmpty)
                _DetailLine(
                  label: l10n.pdfSummaryPublicationDate,
                  value: report.publicationDate,
                ),
              if (report.sourceUrl != null &&
                  report.sourceUrl!.trim().isNotEmpty)
                _DetailLine(label: l10n.pdfSummarySourceUrl, value: report.sourceUrl!),
              _DetailLine(
                label: l10n.pdfSummaryTrustStatus,
                value: report.isOfficial
                    ? l10n.pdfSummaryOfficialTrust
                    : l10n.pdfSummaryUnverifiedTrust,
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonDone),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final alertsAsync = ref.watch(medicineAlertsProvider);
    final infoAsync = ref.watch(alertDatasetInfoProvider);
    final connectivityAsync = ref.watch(networkConnectivityProvider);
    final strings = ref.watch(appStringsProvider);

    final normalized = _query.trim().toLowerCase();

    return Scaffold(
      key: _scaffoldKey,
      drawer: widget.isCustomer
          ? const CustomerDrawer(
              currentItem: CustomerMenuItem.governmentAlertList,
            )
          : widget.isVendor
              ? const VendorDrawer(
                  currentItem: VendorMenuItem.governmentAlertList,
                )
              : widget.isSupplier
                  ? const SupplierDrawer(
                      currentItem: SupplierMenuItem.governmentAlertList,
                    )
                  : const ShopkeeperDrawer(
                      currentItem: ShopkeeperMenuItem.governmentAlertList,
                    ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.isCustomer)
              CustomerTopBar(
                title: l10n.menuGovAlertList,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else if (widget.isVendor)
              VendorTopBar(
                title: l10n.menuGovAlertList,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else if (widget.isSupplier)
              SupplierTopBar(
                title: l10n.menuGovAlertList,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else
              ShopkeeperTopBar(
                title: l10n.menuGovAlertList,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    infoAsync.when(
                      data: (info) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DatabaseStatusCard(
                            info: info,
                            isOnline: connectivityAsync.value,
                            isCheckingConnectivity: connectivityAsync.isLoading,
                            isUpdating: _isUpdating,
                            onCheckUpdates: _checkForUpdates,
                            updateFeedbackMessage: _updateFeedback,
                            strings: strings,
                          ),
                          const SizedBox(height: 12),
                          _buildStatsStrip(info),
                        ],
                      ),
                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: LinearProgressIndicator(),
                      ),
                      error: (_, _) => Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.alertDbStatusError,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isImportingPdf ? null : _importLocalPdf,
                        icon: _isImportingPdf
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.upload_file_rounded, size: 18),
                        label: Text(
                          _isImportingPdf
                              ? (_importProgressLabel ?? l10n.pdfImportingDefault)
                              : l10n.pdfImportBtnLabel,
                        ),
                      ),
                    ),
                    if (_importError != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.errorBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 16,
                              color: AppColors.error,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _importError!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        l10n.alertSafetyNotice,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.searchAlertsLabel,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: l10n.alertSearchHintFull,
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildCategoryFilterChips(),
                    if (infoAsync.value != null &&
                        infoAsync.value!.coverageMonths.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _buildMonthDropdown(infoAsync.value!.coverageMonths),
                    ],
                    const SizedBox(height: 14),
                    alertsAsync.when(
                      loading: () => const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ),
                      ),
                      error: (_, _) => Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.errorBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.alertReadRecordsError,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                      data: (rows) {
                        final filteredRows = rows.where((row) {
                          if (_monthFilter.isNotEmpty &&
                              row.datasetMonth != _monthFilter) {
                            return false;
                          }
                          final matchesCat = switch (_categoryFilter) {
                            'nsq' => !row.isSampleData &&
                                row.recordStatus != 'incomplete_review' &&
                                row.alertType.toUpperCase().contains('NSQ'),
                            'spurious' => !row.isSampleData &&
                                row.recordStatus != 'incomplete_review' &&
                                row.alertType
                                    .toUpperCase()
                                    .contains('SPURIOUS'),
                            'incomplete' =>
                              row.recordStatus == 'incomplete_review',
                            'sample' => row.isSampleData,
                            _ => true,
                          };
                          if (!matchesCat) return false;
                          if (normalized.isEmpty) return true;
                          return row.medicineName
                                  .toLowerCase()
                                  .contains(normalized) ||
                              row.batchNumber
                                  .toLowerCase()
                                  .contains(normalized) ||
                              row.manufacturer
                                  .toLowerCase()
                                  .contains(normalized) ||
                              row.alertType
                                  .toLowerCase()
                                  .contains(normalized) ||
                              (row.state ?? '')
                                  .toLowerCase()
                                  .contains(normalized);
                        }).toList();
                        return _buildAlertTable(textTheme, filteredRows);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsStrip(AlertDatasetInfo info) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _StatPill(
          label: l10n.alertStatTotal,
          count: info.recordCount,
          color: AppColors.textPrimary,
          bg: AppColors.surface,
        ),
        _StatPill(
          label: l10n.pdfCategoryNsq,
          count: info.nsqCount,
          color: AppColors.error,
          bg: AppColors.errorBackground,
        ),
        _StatPill(
          label: l10n.pdfCategorySpurious,
          count: info.spuriousCount,
          color: AppColors.error,
          bg: AppColors.errorBackground,
        ),
        _StatPill(
          label: l10n.alertStatIncomplete,
          count: info.incompleteCount,
          color: AppColors.warning,
          bg: AppColors.warningBackground,
        ),
        _StatPill(
          label: l10n.alertStatSample,
          count: info.sampleRecordCount,
          color: AppColors.textSecondary,
          bg: AppColors.surface,
        ),
      ],
    );
  }

  Widget _buildCategoryFilterChips() {
    final l10n = context.l10n;
    final filters = [
      ('all', l10n.alertFilterAll),
      ('nsq', l10n.pdfCategoryNsq),
      ('spurious', l10n.pdfCategorySpurious),
      ('incomplete', l10n.alertStatIncomplete),
      ('sample', l10n.alertStatSample),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: filters.map((entry) {
        final selected = _categoryFilter == entry.$1;
        return ChoiceChip(
          label: Text(entry.$2),
          selected: selected,
          visualDensity: VisualDensity.compact,
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          labelStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
          ),
          onSelected: (_) => setState(() => _categoryFilter = entry.$1),
        );
      }).toList(),
    );
  }

  Widget _buildMonthDropdown(List<String> months) {
    final l10n = context.l10n;
    final sorted = [...months]..sort((a, b) => b.compareTo(a));
    final activeValue = sorted.contains(_monthFilter) ? _monthFilter : '';
    return DropdownButtonFormField<String>(
      initialValue: activeValue,
      isDense: true,
      decoration: InputDecoration(
        labelText: l10n.alertFilterByMonth,
        isDense: true,
      ),
      items: [
        DropdownMenuItem(value: '', child: Text(l10n.alertAllMonths)),
        for (final m in sorted) DropdownMenuItem(value: m, child: Text(m)),
      ],
      onChanged: (v) => setState(() => _monthFilter = v ?? ''),
    );
  }

  Widget _buildAlertTable(
    TextTheme textTheme,
    List<MedicineAlertRecord> filteredRows,
  ) {
    if (filteredRows.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          context.l10n.noMatchingAlerts,
          style: textTheme.bodyMedium,
        ),
      );
    }

    return Column(
      children: [
        for (final row in filteredRows) _buildAlertRowCard(textTheme, row),
      ],
    );
  }

  Widget _buildAlertRowCard(TextTheme textTheme, MedicineAlertRecord row) {
    final l10n = context.l10n;
    final badge = _badgeForRow(row);
    final metaParts = <String>[
      row.sourceOrganisation,
      if (row.state != null && row.state!.trim().isNotEmpty) row.state!,
      if (row.datasetMonth.isNotEmpty) row.datasetMonth,
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: row.recordStatus == 'incomplete_review'
                ? AppColors.warning.withValues(alpha: 0.45)
                : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.medicineName,
                      style: textTheme.bodyLarge?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      row.batchNumber.isEmpty
                          ? l10n.alertBatchNotAvailable
                          : l10n.alertBatchLabel(row.batchNumber),
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: row.batchNumber.isEmpty
                            ? AppColors.warning
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: badge.bg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: badge.fg.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  badge.label,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: badge.fg,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              metaParts.join(' · '),
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 11.5,
                color: row.isSampleData
                    ? AppColors.warning
                    : AppColors.textSecondary,
              ),
            ),
          ),
          children: [
            const Divider(height: 12, color: AppColors.border),
            _DetailLine(
              label: l10n.pdfManufacturerLabel,
              value: row.manufacturer.isEmpty
                  ? l10n.commonNotListed
                  : row.manufacturer,
            ),
            if (row.mfgDate != null && row.mfgDate!.isNotEmpty)
              _DetailLine(label: l10n.pdfMfgDateLabel, value: row.mfgDate!),
            if (row.expiryDate != null && row.expiryDate!.isNotEmpty)
              _DetailLine(label: l10n.pdfExpDateLabel, value: row.expiryDate!),
            _DetailLine(label: l10n.alertCategoryLabel, value: row.alertType),
            _DetailLine(label: l10n.pdfSummaryPublicationDate, value: row.alertDate),
            if (row.datasetMonth.isNotEmpty)
              _DetailLine(label: l10n.pdfSummaryReportingMonth, value: row.datasetMonth),
            _DetailLine(label: l10n.alertSourceDocLabel, value: row.sourceDocument),
            if (row.sourceDocumentUrl != null &&
                row.sourceDocumentUrl!.trim().isNotEmpty)
              _DetailLine(label: l10n.pdfSummarySourceUrl, value: row.sourceDocumentUrl!),
            if (row.additionalInfo != null &&
                row.additionalInfo!.trim().isNotEmpty)
              _DetailLine(label: l10n.alertDetailsLabel, value: row.additionalInfo!),
          ],
        ),
      ),
    );
  }

  ({String label, Color fg, Color bg}) _badgeForRow(MedicineAlertRecord row) {
    if (row.isSampleData) {
      return (
        label: 'SAMPLE',
        fg: AppColors.textSecondary,
        bg: AppColors.background,
      );
    }
    if (row.recordStatus == 'incomplete_review') {
      return (
        label: 'INCOMPLETE',
        fg: AppColors.warning,
        bg: AppColors.warningBackground,
      );
    }
    final upper = row.alertType.toUpperCase();
    if (upper.contains('SPURIOUS')) {
      return (
        label: 'SPURIOUS',
        fg: AppColors.error,
        bg: AppColors.errorBackground,
      );
    }
    if (upper.contains('NSQ')) {
      return (
        label: 'NSQ',
        fg: AppColors.error,
        bg: AppColors.errorBackground,
      );
    }
    return (
      label: row.alertType.toUpperCase(),
      fg: AppColors.primary,
      bg: AppColors.primaryLight,
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        '$label: $count',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
