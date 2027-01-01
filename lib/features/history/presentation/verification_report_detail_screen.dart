import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/app_database.dart';
import '../data/verification_history_repository.dart';
import '../data/verification_report_pdf_generator.dart';

/// Detailed offline report screen for a single saved verification record.
///
/// Supports English, Hindi, and Marathi UI labels, expandable extracted OCR
/// text, transparent status explanations, official alert source references, and
/// offline PDF export & sharing.
class VerificationReportDetailScreen extends ConsumerStatefulWidget {
  const VerificationReportDetailScreen({
    super.key,
    required this.entry,
    this.pdfGenerator = const VerificationReportPdfGenerator(),
  });

  final VerificationHistoryData entry;
  final VerificationReportPdfGenerator pdfGenerator;

  @override
  ConsumerState<VerificationReportDetailScreen> createState() =>
      _VerificationReportDetailScreenState();
}

class _VerificationReportDetailScreenState
    extends ConsumerState<VerificationReportDetailScreen> {
  bool _isExporting = false;

  VerificationHistoryData get entry => widget.entry;

  Future<void> _exportAndShare() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    final l10n = context.l10n;
    final localeCode = ref.read(appLanguageProvider).code;

    try {
      final generated = await widget.pdfGenerator.exportAndShare(
        entry: entry,
        l10n: l10n,
        localeCode: localeCode,
      );
      if (!mounted) return;
      if (generated.usedEnglishFallback) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.historyPdfFontFallbackNote)),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.historyPdfError)),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.historyDeleteTitle),
        content: Text(l10n.historyDeleteBody(entry.batchNumber)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.expiryDeleteMedicine),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(verificationHistoryRepositoryProvider).deleteById(entry.id);
    ref.invalidate(verificationHistoryProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.historyDeletedMsg)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final statusUpper = entry.status.toUpperCase();

    final (fg, bg, icon, statusExplain) = switch (statusUpper) {
      'MATCH' => (
          AppColors.error,
          AppColors.errorBackground,
          Icons.gpp_bad_outlined,
          l10n.historyExplainMatch,
        ),
      'NEAR MATCH' => (
          AppColors.warning,
          AppColors.warningBackground,
          Icons.warning_amber_rounded,
          l10n.historyExplainNearMatch,
        ),
      _ => (
          AppColors.textPrimary,
          AppColors.surface,
          Icons.help_outline_rounded,
          l10n.historyExplainNotListed,
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.historyReportTitle),
        actions: [
          IconButton(
            tooltip: l10n.expiryDeleteMedicine,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Status hero banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: statusUpper == 'NOT LISTED'
                              ? AppColors.border
                              : fg.withValues(alpha: 0.45),
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(icon, color: fg, size: 28),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  statusUpper,
                                  style: textTheme.headlineSmall?.copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.historyVerifiedAt}: ${_formatDateTime(entry.verifiedAt)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Explanation card
                    _ReportSectionCard(
                      title: l10n.historyStatusExplanationSection,
                      icon: Icons.info_outline_rounded,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusExplain,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (entry.explanation.trim().isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              entry.explanation.trim(),
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Medicine Details card
                    _ReportSectionCard(
                      title: l10n.historyMedicineDetailsSection,
                      icon: Icons.medication_outlined,
                      child: Column(
                        children: [
                          _DetailRow(
                            label: l10n.medicineNameLabel,
                            value: entry.medicineName.isEmpty
                                ? l10n.notProvided
                                : entry.medicineName,
                          ),
                          _DetailRow(
                            label: l10n.manufacturerLabel,
                            value: entry.manufacturer.isEmpty
                                ? l10n.notProvided
                                : entry.manufacturer,
                          ),
                          _DetailRow(
                            label: l10n.batchNumberLabel,
                            value: entry.batchNumber,
                            boldValue: true,
                          ),
                          _DetailRow(
                            label: l10n.mfgDateLabel,
                            value: (entry.mfgDate ?? '').isEmpty
                                ? l10n.notProvided
                                : entry.mfgDate!,
                          ),
                          _DetailRow(
                            label: l10n.expDateLabel,
                            value: (entry.expiryDate ?? '').isEmpty
                                ? l10n.notProvided
                                : entry.expiryDate!,
                          ),
                          _DetailRow(
                            label: l10n.historyDatasetVersionLabel,
                            value: entry.alertDatasetVersion.isEmpty
                                ? l10n.notProvided
                                : entry.alertDatasetVersion,
                          ),
                          _DetailRow(
                            label: l10n.historyLastAlertDbUpdate,
                            value: entry.alertLastUpdatedAt != null
                                ? _formatDateTime(entry.alertLastUpdatedAt!)
                                : l10n.historyNoAlertUpdateRecorded,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Official alert reference (if present)
                    if (entry.sourceDocument != null &&
                        entry.sourceDocument!.trim().isNotEmpty) ...[
                      _ReportSectionCard(
                        title: l10n.historyOfficialAlertSection,
                        icon: Icons.source_outlined,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (entry.isSampleAlert) ...[
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.warningBackground,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  l10n.historySampleAlertNotice,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                            _DetailRow(
                              label: l10n.alertTypeLabel,
                              value: entry.alertType ?? l10n.notProvided,
                            ),
                            _DetailRow(
                              label: l10n.historySourceOrganisation,
                              value:
                                  entry.sourceOrganisation ?? l10n.notProvided,
                            ),
                            _DetailRow(
                              label: l10n.supplierSourceRefLabel,
                              value: entry.sourceDocument!,
                            ),
                            _DetailRow(
                              label: l10n.historyPublicationDate,
                              value: (entry.alertDate ?? '').isEmpty
                                  ? l10n.notProvided
                                  : entry.alertDate!,
                              isLast: (entry.sourceDocumentUrl ?? '').isEmpty,
                            ),
                            if (entry.sourceDocumentUrl != null &&
                                entry.sourceDocumentUrl!.trim().isNotEmpty)
                              _DetailRow(
                                label: 'URL',
                                value: entry.sourceDocumentUrl!,
                                isLast: true,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Extracted OCR text
                    Material(
                      color: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        title: Text(
                          l10n.historyOcrSection,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                entry.ocrRawText.trim().isEmpty
                                    ? l10n.historyNoOcrCaptured
                                    : entry.ocrRawText.trim(),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Informational-only disclaimer
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        l10n.historyPdfDisclaimer,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.35,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Export & Share PDF button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 1),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isExporting ? null : _exportAndShare,
                  icon: _isExporting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_outlined, size: 19),
                  label: Text(
                    _isExporting
                        ? l10n.historyExportingPdf
                        : l10n.historyExportPdfButton,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }
}

class _ReportSectionCard extends StatelessWidget {
  const _ReportSectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.boldValue = false,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool boldValue;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 122,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              softWrap: true,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: boldValue ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
