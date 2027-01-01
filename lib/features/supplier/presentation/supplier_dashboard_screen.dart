import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';
import '../data/supplier_sample_data.dart';
import '../widgets/supplier_drawer.dart';
import '../widgets/supplier_top_bar.dart';
import 'providers/supplier_state_provider.dart';
import 'providers/supplier_stock_provider.dart';

class SupplierDashboardScreen extends ConsumerWidget {
  const SupplierDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final allRequests = ref.watch(supplierRequestsProvider);
    final allStock = ref.watch(supplierStockProvider);

    final apexRequests = allRequests
        .where((r) => r.supplierName == SupplierSampleData.supplierName)
        .toList();
    final pendingCount = apexRequests
        .where((r) => r.status == SupplierRequestStatus.newRequest)
        .length;

    final companyMap = <String, ({String code, int count, int units})>{};
    for (final s in allStock) {
      final prev = companyMap[s.companyName];
      companyMap[s.companyName] = (
        code: s.companyCode,
        count: (prev?.count ?? 0) + 1,
        units: (prev?.units ?? 0) + s.quantity,
      );
    }
    final matchedBatchesCount = allStock.where((s) => s.isAlertMatch).length;
    final readIds = ref.watch(supplierReadNotificationsProvider);
    final notificationIds = [
      ...allStock.where((s) => s.isAlertMatch).map((s) => 'stock_${s.id}'),
      ...apexRequests
          .where((r) => r.status != SupplierRequestStatus.newRequest)
          .map((r) => 'reply_${r.id}'),
    ];
    final unreadCount =
        notificationIds.where((id) => !readIds.contains(id)).length;

    return Scaffold(
      key: scaffoldKey,
      drawer: const SupplierDrawer(currentItem: SupplierMenuItem.home),
      body: SafeArea(
        child: Column(
          children: [
            SupplierTopBar(
              alertsCount: unreadCount,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () =>
                  context.go(SupplierMenuItem.notifications.route),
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
                        SupplierSampleData.latestAlertListVersion,
                      ),
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => context.go(
                              SupplierMenuItem.requestMedicines.route,
                            ),
                            child: Text(l10n.menuRequestMedicines),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go(
                              SupplierMenuItem.companyStockLog.route,
                            ),
                            child: Text(l10n.menuAddStock),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go(
                              SupplierMenuItem.scanMedicine.route,
                            ),
                            child: Text(l10n.menuScanMedicine),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go(
                              SupplierMenuItem.governmentAlertList.route,
                            ),
                            child: Text(l10n.menuAlertList),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.overview,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => context.go(
                              SupplierMenuItem.companyStockLog.route,
                            ),
                            child: _SupplierStatCard(
                              label: l10n.companies,
                              count: companyMap.length,
                              labelColor: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => context.go(
                              SupplierMenuItem.companyStockLog.route,
                            ),
                            child: _SupplierStatCard(
                              label: l10n.medicinesInStock,
                              count: allStock.length,
                              labelColor: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => context.go(
                              SupplierMenuItem.myRequests.route,
                            ),
                            child: _SupplierStatCard(
                              label: l10n.pendingRequests,
                              count: pendingCount,
                              labelColor: AppColors.warning,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => context.go(
                              '${SupplierMenuItem.companyStockLog.route}?matchedOnly=true',
                            ),
                            child: _SupplierStatCard(
                              label: l10n.matchedBatches,
                              count: matchedBatchesCount,
                              labelColor: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _SupplierSectionCard(
                      title: l10n.stockByCompany,
                      actionLabel: l10n.viewStockLog,
                      onActionTap: () => context.go(
                        SupplierMenuItem.companyStockLog.route,
                      ),
                      children: companyMap.entries
                          .map(
                            (e) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.key,
                                          style: textTheme.titleMedium
                                              ?.copyWith(fontSize: 15),
                                        ),
                                        Text(
                                          e.value.code,
                                          style: textTheme.bodyMedium
                                              ?.copyWith(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${e.value.count} ${e.value.count == 1 ? 'medicine' : 'medicines'}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Text(
                                        '${e.value.units} units',
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    _SupplierSectionCard(
                      title: l10n.menuMyRequests,
                      actionLabel: l10n.viewAll,
                      onActionTap: () => context.go(
                        SupplierMenuItem.myRequests.route,
                      ),
                      children: apexRequests
                          .take(2)
                          .map(
                            (r) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.medicineName,
                                          style: textTheme.titleMedium
                                              ?.copyWith(fontSize: 15),
                                        ),
                                        Text(
                                          '${r.companyName} · ${r.quantity} units',
                                          style: textTheme.bodyMedium
                                              ?.copyWith(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    r.status == SupplierRequestStatus.newRequest
                                        ? 'PENDING'
                                        : r.status.label,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: r.status ==
                                              SupplierRequestStatus.newRequest
                                          ? AppColors.warning
                                          : AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

class _SupplierStatCard extends StatelessWidget {
  const _SupplierStatCard({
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

class _SupplierSectionCard extends StatelessWidget {
  const _SupplierSectionCard({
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
