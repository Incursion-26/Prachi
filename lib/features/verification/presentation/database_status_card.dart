import 'package:flutter/material.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/verification_models.dart';

/// Displays offline alert database health, coverage period, connectivity,
/// last update date, and a manual update trigger.
class DatabaseStatusCard extends StatelessWidget {
  const DatabaseStatusCard({
    super.key,
    required this.info,
    required this.isOnline,
    required this.isCheckingConnectivity,
    required this.isUpdating,
    required this.onCheckUpdates,
    this.updateFeedbackMessage,
    this.strings,
  });

  final AlertDatasetInfo info;
  final bool? isOnline;
  final bool isCheckingConnectivity;
  final bool isUpdating;
  final VoidCallback onCheckUpdates;
  final String? updateFeedbackMessage;
  final AppStrings? strings;

  @override
  Widget build(BuildContext context) {
    final l10n = strings ?? AppStrings.forLanguage(AppLanguage.english);
    final textTheme = Theme.of(context).textTheme;
    final needsWarning = info.isIncomplete || info.isOutdated;

    final statusLabel = info.isIncomplete
        ? l10n.dbIncompleteLabel
        : info.isOutdated
            ? l10n.dbOutdatedLabel
            : l10n.dbOfficialLoadedLabel;

    final statusColor = info.isIncomplete
        ? AppColors.warning
        : info.isOutdated
            ? AppColors.warning
            : AppColors.primary;

    final statusBg = info.isIncomplete || info.isOutdated
        ? AppColors.warningBackground
        : AppColors.primaryLight;

    final (connLabel, connIcon, connColor) = isCheckingConnectivity
        ? (l10n.dbChecking, Icons.sync_rounded, AppColors.textSecondary)
        : isOnline == true
            ? (l10n.dbOnline, Icons.wifi_rounded, AppColors.primary)
            : isOnline == false
                ? (l10n.dbOffline, Icons.wifi_off_rounded, AppColors.textSecondary)
                : (l10n.dbUnknown, Icons.help_outline_rounded, AppColors.textSecondary);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: needsWarning
              ? AppColors.warning.withValues(alpha: 0.45)
              : AppColors.border,
          width: needsWarning ? 1.2 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.storage_outlined,
                size: 18,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.dbStatusTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(connIcon, size: 12, color: connColor),
                    const SizedBox(width: 4),
                    Text(
                      connLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: connColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  needsWarning
                      ? Icons.warning_amber_rounded
                      : Icons.verified_outlined,
                  size: 16,
                  color: statusColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    info.isIncomplete
                        ? '$statusLabel. No official CDSCO alert records have been imported yet. Results must be verified manually.'
                        : info.isOutdated
                            ? '$statusLabel. Last successful update is older than 45 days. Verification still works offline using local records.'
                            : '$statusLabel. Available offline for medicine verification.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _StatusRow(
            label: l10n.dbTotalRecords,
            value:
                '${info.recordCount} (${info.officialRecordCount} official · ${info.sampleRecordCount} sample)',
          ),
          _StatusRow(
            label: l10n.dbCoveragePeriod,
            value: info.coveragePeriodLabel,
          ),
          _StatusRow(
            label: l10n.dbLastUpdate,
            value: _formatTimestamp(info.importedAt),
          ),
          _StatusRow(
            label: l10n.dbDatasetVersion,
            value: info.version,
          ),
          _StatusRow(
            label: l10n.dbLastAttempt,
            value: _formatAttemptStatus(info.lastUpdateStatus),
            isLast: true,
          ),
          if (info.lastUpdateError != null &&
              info.lastUpdateError!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              context.l10n.dbLastErrorLabel(info.lastUpdateError!),
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.error,
              ),
            ),
          ],
          if (updateFeedbackMessage != null &&
              updateFeedbackMessage!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                updateFeedbackMessage!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isUpdating ? null : onCheckUpdates,
              icon: isUpdating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.system_update_alt_rounded, size: 18),
              label: Text(
                isUpdating ? l10n.dbCheckingUpdates : l10n.dbCheckUpdates,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatTimestamp(DateTime? dt) {
    if (dt == null) return 'Never updated';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $hh:$mm';
  }

  static String _formatAttemptStatus(String raw) {
    return switch (raw) {
      'success' => 'Success',
      'failed' => 'Failed (previous data kept)',
      'rolled_back' => 'Rolled back (previous data kept)',
      'none' => 'Not yet checked',
      _ => raw,
    };
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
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
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
