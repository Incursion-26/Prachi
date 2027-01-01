import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../expiry/domain/expiry_models.dart';
import '../../expiry/presentation/inventory_medicine_form_screen.dart';
import '../domain/supplier_risk_models.dart';
import 'providers/supplier_risk_provider.dart';
import 'supplier_form_sheet.dart';

/// Displays complete supplier metadata, transparent evidence-only status,
/// matching official alert records, and all linked medicines supplied.
class SupplierDetailScreen extends ConsumerWidget {
  const SupplierDetailScreen({
    super.key,
    required this.supplierId,
  });

  final int supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final dashboardAsync = ref.watch(supplierDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.supplierDashboardTitle),
      ),
      body: SafeArea(
        child: dashboardAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('$e', style: textTheme.bodyMedium),
            ),
          ),
          data: (dashboard) {
            final matches = dashboard.assessments
                .where((a) => a.supplier.id == supplierId);
            if (matches.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.supplierEmptyFiltered,
                    style: textTheme.bodyMedium,
                  ),
                ),
              );
            }
            final assessment = matches.first;
            final s = assessment.supplier;

            final (badgeLabel, badgeFg, badgeBg, explainText) =
                switch (assessment.status) {
              SupplierIndicatorStatus.alertMatchFound => (
                  l10n.supplierStatusAlertMatch,
                  AppColors.error,
                  AppColors.errorBackground,
                  l10n.supplierStatusAlertExplain,
                ),
              SupplierIndicatorStatus.noOfficialAlertsFound => (
                  l10n.supplierStatusNoAlerts,
                  AppColors.primary,
                  AppColors.primaryLight,
                  l10n.supplierStatusNoAlertsExplain,
                ),
              SupplierIndicatorStatus.insufficientInformation => (
                  l10n.supplierStatusInsufficient,
                  AppColors.warning,
                  AppColors.warningBackground,
                  l10n.supplierStatusInsufficientExplain,
                ),
            };

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Supplier Profile Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.name,
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MetaRow(
                          label: l10n.supplierPhoneOptional,
                          value: s.phone.isEmpty ? l10n.notProvided : s.phone,
                        ),
                        _MetaRow(
                          label: l10n.supplierAddressOptional,
                          value:
                              s.address.isEmpty ? l10n.notProvided : s.address,
                        ),
                        _MetaRow(
                          label: l10n.supplierRefIdOptional,
                          value: s.referenceId.isEmpty
                              ? l10n.notProvided
                              : s.referenceId,
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final updated = await showSupplierFormSheet(
                              context,
                              ref,
                              existing: s,
                            );
                            if (updated && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.supplierSavedMsg)),
                              );
                            }
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: Text(l10n.supplierEditButton),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Transparent Status Indicator Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: badgeFg.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: badgeFg,
                          ),
                        ),
                        if (assessment.affectedBatchCount > 0) ...[
                          const SizedBox(height: 2),
                          Text(
                            l10n.supplierAffectedBatchesCount(
                              assessment.affectedBatchCount,
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: badgeFg,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          explainText,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Official Alert Evidence Section
                  if (assessment.officialAlertMatches.isNotEmpty) ...[
                    Text(
                      l10n.supplierOfficialAlertMatchesTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final m in assessment.officialAlertMatches)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.supplierAlertWarningText,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _MetaRow(
                              label: l10n.medicineNameLabel,
                              value: m.alertRecord.medicineName,
                            ),
                            _MetaRow(
                              label: l10n.manufacturerLabel,
                              value: m.alertRecord.manufacturer.isEmpty
                                  ? l10n.notProvided
                                  : m.alertRecord.manufacturer,
                            ),
                            _MetaRow(
                              label: l10n.batchNumberLabel,
                              value: m.alertRecord.batchNumber,
                            ),
                            _MetaRow(
                              label: l10n.alertTypeLabel,
                              value: m.alertRecord.alertType,
                            ),
                            _MetaRow(
                              label: l10n.supplierSourceRefLabel,
                              value: m.alertRecord.sourceDocument,
                            ),
                            if (m.alertRecord.sourceOrganisation.isNotEmpty)
                              _MetaRow(
                                label: l10n.colCategory,
                                value: '${m.alertRecord.sourceOrganisation} · ${m.alertRecord.alertDate}',
                              ),
                            if (m.alertRecord.sourceDocumentUrl != null &&
                                m.alertRecord.sourceDocumentUrl!
                                    .trim()
                                    .isNotEmpty)
                              _MetaRow(
                                label: 'URL',
                                value: m.alertRecord.sourceDocumentUrl!,
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                  ],

                  // Supplied Medicines List
                  Text(
                    l10n.supplierMedicinesSupplied(
                      assessment.suppliedMedicines.length,
                    ),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (assessment.suppliedMedicines.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        l10n.supplierNoMedicinesLinked,
                        style: textTheme.bodyMedium,
                      ),
                    )
                  else
                    for (final med in assessment.suppliedMedicines)
                      Builder(
                        builder: (context) {
                          final match = assessment.alertForMedicine(med.id);
                          final supplyDt = med.supplyDate ?? med.createdAt;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: match != null
                                    ? AppColors.error.withValues(alpha: 0.45)
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        med.medicineName,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    if (match != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.errorBackground,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          match.alertRecord.alertType,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.error,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${l10n.batchNumberLabel}: ${med.batchNumber} · ${l10n.quantityLabel}: ${med.quantity}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    fontSize: 12.5,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (med.manufacturer.isNotEmpty)
                                  Text(
                                    '${l10n.manufacturerLabel}: ${med.manufacturer}',
                                    style: textTheme.bodyMedium
                                        ?.copyWith(fontSize: 12),
                                  ),
                                Text(
                                  l10n.supplierSupplyDateLabel(
                                    ExpiryCalculator.formatIsoDate(supplyDt),
                                  ),
                                  style: textTheme.bodyMedium
                                      ?.copyWith(fontSize: 12),
                                ),
                                if (med.expiryDate != null)
                                  Text(
                                    '${l10n.expDateLabel}: ${ExpiryCalculator.formatIsoDate(med.expiryDate!)}',
                                    style: textTheme.bodyMedium
                                        ?.copyWith(fontSize: 12),
                                  ),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              InventoryMedicineFormScreen(
                                            existing: med,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                    ),
                                    label: Text(l10n.edit),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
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
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
