import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';
import '../widgets/vendor_drawer.dart';
import '../widgets/vendor_top_bar.dart';
import 'providers/vendor_state_provider.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final requests = ref.watch(supplierRequestsProvider);
    final readIds = ref.watch(vendorReadNotificationsProvider);
    final profile = ref.watch(vendorProfileProvider);

    final newRequests = requests
        .where((r) => r.status == SupplierRequestStatus.newRequest)
        .toList();
    final acceptedCount = requests
        .where((r) => r.status == SupplierRequestStatus.accepted)
        .length;
    final respondedCount = requests
        .where((r) => r.status == SupplierRequestStatus.responded)
        .length;
    const companyAlertsCount = 1;

    final notificationIds = [
      'company_alert_kvr_2409a',
      ...newRequests.map((r) => 'req_${r.id}'),
    ];
    final unreadCount =
        notificationIds.where((id) => !readIds.contains(id)).length;

    return Scaffold(
      key: scaffoldKey,
      drawer: const VendorDrawer(currentItem: VendorMenuItem.home),
      body: SafeArea(
        child: Column(
          children: [
            VendorTopBar(
              subtitle: '${profile.name} (Sample)',
              alertsCount: unreadCount,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () => context.go(VendorMenuItem.notifications.route),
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
                      'Kaveri Labs · Pune region',
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () =>
                          context.go(VendorMenuItem.supplierRequests.route),
                      child: Text(l10n.menuViewSupplierRequests),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                context.go(VendorMenuItem.scanMedicine.route),
                            child: Text(l10n.menuScanMedicine),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go(
                              VendorMenuItem.governmentAlertList.route,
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
                              '${VendorMenuItem.supplierRequests.route}?filter=newRequest',
                            ),
                            child: _VendorStatCard(
                              label: l10n.newRequests,
                              count: newRequests.length,
                              labelColor: AppColors.warning,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => context.go(
                              '${VendorMenuItem.supplierRequests.route}?filter=accepted',
                            ),
                            child: _VendorStatCard(
                              label: l10n.accepted,
                              count: acceptedCount,
                              labelColor: AppColors.primary,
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
                              '${VendorMenuItem.supplierRequests.route}?filter=responded',
                            ),
                            child: _VendorStatCard(
                              label: l10n.responded,
                              count: respondedCount,
                              labelColor: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () =>
                                context.go(VendorMenuItem.companyAlerts.route),
                            child: _VendorStatCard(
                              label: l10n.menuCompanyAlerts,
                              count: companyAlertsCount,
                              labelColor: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _VendorSectionCard(
                      title: l10n.newRequests,
                      actionLabel: l10n.viewAll,
                      onActionTap: () => context.go(
                        '${VendorMenuItem.supplierRequests.route}?filter=newRequest',
                      ),
                      children: newRequests.isEmpty
                          ? [
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Text(
                                  l10n.noNewRequests,
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ]
                          : newRequests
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
                                              r.supplierName,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(fontSize: 15),
                                            ),
                                            Text(
                                              '${r.medicineName} · ${r.region}',
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          const Text(
                                            'NEW',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.warning,
                                            ),
                                          ),
                                          Text(
                                            '${r.quantity} units',
                                            style: textTheme.bodyMedium
                                                ?.copyWith(fontSize: 13),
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
                    _VendorSectionCard(
                      title: l10n.companyBatchAlerts,
                      actionLabel: l10n.openAlerts,
                      onActionTap: () =>
                          context.go(VendorMenuItem.companyAlerts.route),
                      children: [
                        InkWell(
                          onTap: () =>
                              context.go(VendorMenuItem.companyAlerts.route),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ceftrilax 250',
                                      style: textTheme.titleMedium?.copyWith(
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      'KVR-2409A',
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'IN ALERT LIST',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.error,
                                    ),
                                  ),
                                  Text(
                                    '2026-11',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        ),
                      ],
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

class _VendorStatCard extends StatelessWidget {
  const _VendorStatCard({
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

class _VendorSectionCard extends StatelessWidget {
  const _VendorSectionCard({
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
