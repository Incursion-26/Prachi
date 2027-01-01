import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../expiry/presentation/inventory_medicine_form_screen.dart';
import '../../suppliers/domain/supplier_risk_models.dart';
import '../../suppliers/presentation/providers/supplier_risk_provider.dart';
import '../../suppliers/presentation/supplier_detail_screen.dart';
import '../../suppliers/presentation/supplier_form_sheet.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';

/// Evidence-only Supplier Risk Monitoring & Management Dashboard backed by
/// offline SQLite (`Suppliers`, `Purchases`, `MedicineAlerts`).
///
/// Never displays fake suppliers, fake risk scores, or unverified fraud labels.
class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchCtrl = TextEditingController();
  SupplierFilter _filter = SupplierFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openAddOrEditSupplier({SupplierRiskAssessment? target}) async {
    final l10n = context.l10n;
    final saved = await showSupplierFormSheet(
      context,
      ref,
      existing: target?.supplier,
    );
    if (saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.supplierSavedMsg)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final dashboardAsync = ref.watch(supplierDashboardProvider);

    return Scaffold(
      key: _scaffoldKey,
      drawer: const ShopkeeperDrawer(
        currentItem: ShopkeeperMenuItem.suppliers,
      ),
      body: SafeArea(
        child: Column(
          children: [
            ShopkeeperTopBar(
              title: l10n.supplierDashboardTitle,
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: dashboardAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('$e', style: textTheme.bodyMedium),
                  ),
                ),
                data: (data) {
                  final q = _query.trim().toLowerCase();
                  final filtered = data.assessments.where((a) {
                    final matchesFilter = switch (_filter) {
                      SupplierFilter.all => true,
                      SupplierFilter.alertMatches =>
                        a.status == SupplierIndicatorStatus.alertMatchFound,
                      SupplierFilter.noAlertsFound => a.status ==
                          SupplierIndicatorStatus.noOfficialAlertsFound,
                      SupplierFilter.insufficientInfo => a.status ==
                          SupplierIndicatorStatus.insufficientInformation,
                    };
                    if (!matchesFilter) return false;
                    if (q.isEmpty) return true;
                    return a.supplier.name.toLowerCase().contains(q) ||
                        a.supplier.phone.toLowerCase().contains(q) ||
                        a.supplier.referenceId.toLowerCase().contains(q);
                  }).toList();

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Dashboard Counters Strip
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StatTile(
                              label: l10n.supplierStatTotal,
                              count: data.totalSuppliers,
                              color: AppColors.textPrimary,
                              bg: AppColors.surface,
                              selected: _filter == SupplierFilter.all,
                              onTap: () =>
                                  setState(() => _filter = SupplierFilter.all),
                            ),
                            _StatTile(
                              label: l10n.supplierStatAlertMatches,
                              count: data.suppliersWithOfficialAlerts,
                              color: AppColors.error,
                              bg: AppColors.errorBackground,
                              selected: _filter == SupplierFilter.alertMatches,
                              onTap: () => setState(
                                () => _filter = SupplierFilter.alertMatches,
                              ),
                            ),
                            _StatTile(
                              label: l10n.supplierStatAffectedBatches,
                              count: data.affectedBatchCount,
                              color: AppColors.error,
                              bg: AppColors.errorBackground,
                              selected: false,
                              onTap: () => setState(
                                () => _filter = SupplierFilter.alertMatches,
                              ),
                            ),
                            _StatTile(
                              label: l10n.supplierStatInsufficient,
                              count: data.suppliersInsufficientInfo,
                              color: AppColors.warning,
                              bg: AppColors.warningBackground,
                              selected:
                                  _filter == SupplierFilter.insufficientInfo,
                              onTap: () => setState(
                                () => _filter = SupplierFilter.insufficientInfo,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Honesty & Transparency Banner
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.warningBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                size: 17,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  data.hasOfficialAlertRecords
                                      ? l10n.supplierTransparencyBanner
                                      : l10n.supplierNoOfficialDbNotice,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        ElevatedButton.icon(
                          onPressed: () => _openAddOrEditSupplier(),
                          icon: const Icon(Icons.add_business_outlined, size: 18),
                          label: Text(l10n.supplierAddButton),
                        ),
                        const SizedBox(height: 14),

                        if (data.totalSuppliers > 0) ...[
                          TextField(
                            controller: _searchCtrl,
                            onChanged: (v) => setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: l10n.supplierSearchHint,
                              prefixIcon: const Icon(Icons.search, size: 20),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _searchCtrl.clear();
                                        setState(() => _query = '');
                                      },
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _FilterChip(
                                label: l10n.supplierFilterAll,
                                selected: _filter == SupplierFilter.all,
                                onSelected: () =>
                                    setState(() => _filter = SupplierFilter.all),
                              ),
                              _FilterChip(
                                label: l10n.supplierFilterAlertMatches,
                                selected:
                                    _filter == SupplierFilter.alertMatches,
                                onSelected: () => setState(
                                  () => _filter = SupplierFilter.alertMatches,
                                ),
                              ),
                              _FilterChip(
                                label: l10n.supplierFilterNoAlerts,
                                selected:
                                    _filter == SupplierFilter.noAlertsFound,
                                onSelected: () => setState(
                                  () => _filter = SupplierFilter.noAlertsFound,
                                ),
                              ),
                              _FilterChip(
                                label: l10n.supplierFilterInsufficient,
                                selected:
                                    _filter == SupplierFilter.insufficientInfo,
                                onSelected: () => setState(
                                  () =>
                                      _filter = SupplierFilter.insufficientInfo,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                        ],

                        if (data.totalSuppliers == 0)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.local_shipping_outlined,
                                  size: 38,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.supplierEmptyTitle,
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.supplierEmptyBody,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          )
                        else if (filtered.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              l10n.supplierEmptyFiltered,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                          )
                        else
                          for (final assessment in filtered)
                            _SupplierSummaryCard(
                              assessment: assessment,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => SupplierDetailScreen(
                                      supplierId: assessment.supplier.id,
                                    ),
                                  ),
                                );
                              },
                              onEdit: () =>
                                  _openAddOrEditSupplier(target: assessment),
                            ),

                        // Unknown supplier medicines bucket
                        if (data.unknownSupplierMedicines.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Material(
                            color: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                              side: const BorderSide(color: AppColors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ExpansionTile(
                              title: Text(
                                l10n.supplierUnknownSectionTitle(
                                  data.unknownSupplierMedicines.length,
                                ),
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                l10n.supplierUnknownSectionHint,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              children: [
                                for (final med in data.unknownSupplierMedicines)
                                  ListTile(
                                    dense: true,
                                    title: Text(
                                      med.medicineName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${l10n.batchNumberLabel}: ${med.batchNumber}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    trailing: TextButton(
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
                                      child: Text(l10n.edit),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color color;
  final Color bg;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minWidth: 82),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.5 : 1.0,
          ),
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
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      visualDensity: VisualDensity.compact,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? Colors.white : AppColors.textPrimary,
      ),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
      onSelected: (_) => onSelected(),
    );
  }
}

class _SupplierSummaryCard extends StatelessWidget {
  const _SupplierSummaryCard({
    required this.assessment,
    required this.onTap,
    required this.onEdit,
  });

  final SupplierRiskAssessment assessment;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final s = assessment.supplier;

    final (label, fg, bg) = switch (assessment.status) {
      SupplierIndicatorStatus.alertMatchFound => (
          l10n.supplierStatusAlertMatch,
          AppColors.error,
          AppColors.errorBackground,
        ),
      SupplierIndicatorStatus.noOfficialAlertsFound => (
          l10n.supplierStatusNoAlerts,
          AppColors.primary,
          AppColors.primaryLight,
        ),
      SupplierIndicatorStatus.insufficientInformation => (
          l10n.supplierStatusInsufficient,
          AppColors.warning,
          AppColors.warningBackground,
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: assessment.status == SupplierIndicatorStatus.alertMatchFound
                ? AppColors.error.withValues(alpha: 0.45)
                : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        s.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: fg.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: fg,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
                if (s.phone.isNotEmpty || s.referenceId.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (s.phone.isNotEmpty) s.phone,
                      if (s.referenceId.isNotEmpty) 'ID: ${s.referenceId}',
                    ].join(' · '),
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.supplierMedicinesSupplied(
                        assessment.suppliedMedicines.length,
                      ),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (assessment.affectedBatchCount > 0)
                      Text(
                        l10n.supplierAffectedBatchesCount(
                          assessment.affectedBatchCount,
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: onTap,
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: Text(l10n.supplierViewDetails),
                    ),
                    TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: Text(l10n.edit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
