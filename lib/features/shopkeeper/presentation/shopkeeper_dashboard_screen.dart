import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../data/shopkeeper_sample_data.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';
import 'providers/purchases_provider.dart';

class ShopkeeperDashboardScreen extends ConsumerWidget {
  const ShopkeeperDashboardScreen({super.key});

  void _showAlertsSheet(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final alerts = ShopkeeperSampleData.allAlerts;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      context.l10n.alertsCount(alerts.length),
                      style: textTheme.headlineSmall,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...alerts.map(
                  (alert) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alert.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                alert.subtitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: alert.isUrgent
                                ? AppColors.errorBackground
                                : AppColors.warningBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            alert.tag,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: alert.isUrgent
                                  ? AppColors.error
                                  : AppColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final savedPurchases = ref.watch(purchasesProvider).value ?? [];

    final savedMatches = savedPurchases
        .where((p) => p.alertStatus == 'MATCH')
        .map(
          (p) => ShopkeeperBatchAlert(
            medicineName: p.medicineName,
            batchNumber: p.batchNumber,
            status: BatchMatchStatus.match,
            unitsLeft: p.quantity,
          ),
        );
    final savedNearMatches = savedPurchases
        .where((p) => p.alertStatus == 'NEAR_MATCH')
        .map(
          (p) => ShopkeeperBatchAlert(
            medicineName: p.medicineName,
            batchNumber: p.batchNumber,
            status: BatchMatchStatus.nearMatch,
            unitsLeft: p.quantity,
          ),
        );
    final allBatchAlerts = [
      ...ShopkeeperSampleData.batchAlerts,
      ...savedMatches,
      ...savedNearMatches,
    ];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final savedExpiring = savedPurchases.where((p) {
      if (p.expiryDate == null) return false;
      final exp = DateTime(
        p.expiryDate!.year,
        p.expiryDate!.month,
        p.expiryDate!.day,
      );
      final days = exp.difference(today).inDays;
      return days >= 0 && days <= 30;
    }).map(
      (p) => ShopkeeperExpiringItem(
        medicineName: p.medicineName,
        batchNumber: p.batchNumber,
        daysLeft: DateTime(
          p.expiryDate!.year,
          p.expiryDate!.month,
          p.expiryDate!.day,
        ).difference(today).inDays,
        units: p.quantity,
        expiryDate: p.expiryDate!,
      ),
    );
    final allExpiring = [
      ...ShopkeeperSampleData.expiringSoonItems,
      ...savedExpiring,
    ]..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    final matchedCount = allBatchAlerts
        .where((b) => b.status == BatchMatchStatus.match)
        .length;
    final nearMatchCount = allBatchAlerts
        .where((b) => b.status == BatchMatchStatus.nearMatch)
        .length;
    final expiringCount = allExpiring.length;

    return Scaffold(
      key: scaffoldKey,
      drawer: const ShopkeeperDrawer(currentItem: ShopkeeperMenuItem.home),
      body: SafeArea(
        child: Column(
          children: [
            ShopkeeperTopBar(
              useProfileShopName: true,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () => _showAlertsSheet(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashboard,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.latestAlertListLoaded(
                        ShopkeeperSampleData.latestAlertListVersion,
                      ),
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => context.go(
                              ShopkeeperMenuItem.scanMedicine.route,
                            ),
                            child: Text(l10n.menuScanMedicine),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go(
                              ShopkeeperMenuItem.addPurchase.route,
                            ),
                            child: Text(l10n.menuAddPurchase),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => context.go(
                        ShopkeeperMenuItem.governmentAlertList.route,
                      ),
                      child: Text(l10n.menuGovAlertListFull),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.needsAction,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: l10n.matchedBatches,
                            count: matchedCount,
                            labelColor: AppColors.error,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: l10n.nearMatches,
                            count: nearMatchCount,
                            labelColor: AppColors.warning,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: l10n.expiringIn30Days,
                            count: expiringCount,
                            labelColor: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: l10n.supplierWarnings,
                            count: ShopkeeperSampleData.supplierWarningsCount,
                            labelColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _SectionCard(
                      title: l10n.matchedAndNearMatches,
                      actionLabel: l10n.openAlerts,
                      onActionTap: () => _showAlertsSheet(context),
                      children: allBatchAlerts
                          .map(
                            (item) => _BatchAlertRow(item: item),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: l10n.expiringSoon,
                      actionLabel: l10n.viewAll,
                      onActionTap: () => context.go(
                        ShopkeeperMenuItem.expiryReminders.route,
                      ),
                      children: allExpiring
                          .map(
                            (item) => _ExpiringRow(item: item),
                          )
                          .toList(),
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
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.labelColor,
  });

  final String label;
  final int count;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: textTheme.headlineMedium?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
    required this.children,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                InkWell(
                  onTap: onActionTap,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      actionLabel,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          ...List.generate(children.length, (index) {
            return Column(
              children: [
                children[index],
                if (index < children.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _BatchAlertRow extends StatelessWidget {
  const _BatchAlertRow({required this.item});

  final ShopkeeperBatchAlert item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isMatch = item.status == BatchMatchStatus.match;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.medicineName,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.batchNumber,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                isMatch ? context.l10n.statusMatch : context.l10n.statusNearMatch,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isMatch ? AppColors.error : AppColors.warning,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.unitsLeft(item.unitsLeft),
                style: textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExpiringRow extends StatelessWidget {
  const _ExpiringRow({required this.item});

  final ShopkeeperExpiringItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isUrgent = item.daysLeft <= 7;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.medicineName,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.batchNumber,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                context.l10n.daysLeft(item.daysLeft),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isUrgent ? AppColors.error : AppColors.warning,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.unitsCount(item.units),
                style: textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
