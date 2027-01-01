import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../data/customer_sample_data.dart';
import '../widgets/customer_drawer.dart';
import '../widgets/customer_top_bar.dart';
import 'providers/customer_state_provider.dart';

class CustomerDashboardScreen extends ConsumerStatefulWidget {
  const CustomerDashboardScreen({super.key});

  @override
  ConsumerState<CustomerDashboardScreen> createState() =>
      _CustomerDashboardScreenState();
}

class _CustomerDashboardScreenState
    extends ConsumerState<CustomerDashboardScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _showAlertsSheet(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const alerts = CustomerSampleData.alerts;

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
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomerDrawer(currentItem: CustomerMenuItem.home),
      body: SafeArea(
        child: Column(
          children: [
            CustomerTopBar(
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () => _showAlertsSheet(context),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.helloName(CustomerSampleData.greetingName),
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.latestAlertListLoaded(
                        CustomerSampleData.latestAlertListVersion,
                      ),
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () =>
                          context.go(CustomerMenuItem.scanMedicine.route),
                      child: Text(l10n.menuScanMedicine),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => context.go(
                        CustomerMenuItem.governmentAlertList.route,
                      ),
                      child: Text(l10n.menuGovAlertListFull),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => context.go('/customer/add-medicine'),
                      child: Text(l10n.menuAddMedicine),
                    ),
                    const SizedBox(height: 18),
                    _CustomerCard(
                      title: l10n.needsAttention,
                      children: CustomerSampleData.needsAttention
                          .map(
                            (item) => Padding(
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
                                          item.medicineName,
                                          style: textTheme.titleMedium?.copyWith(
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          item.batchNumber,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    item.statusLabel,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: item.isUrgent
                                          ? AppColors.error
                                          : AppColors.warning,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    _CustomerCard(
                      title: l10n.menuMyMedicines,
                      children: ref.watch(customerMedicinesProvider).isEmpty
                          ? [
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Text(
                                  l10n.noActiveMedicines,
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ]
                          : ref
                              .watch(customerMedicinesProvider)
                              .map(
                                (item) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.medicineName,
                                              style: textTheme.titleMedium
                                                  ?.copyWith(fontSize: 15),
                                            ),
                                            Text(
                                              item.expiryLabel,
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(fontSize: 13),
                                            ),
                                          ],
                                        ),
                                      ),
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(88, 38),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed: () async {
                                          final confirmed =
                                              await showDialog<bool>(
                                            context: context,
                                            builder: (dialogContext) =>
                                                AlertDialog(
                                              title: Text(
                                                l10n.markAsFinishedTitle,
                                              ),
                                              content: Text(
                                                l10n.removeFromMyMedicines(
                                                  item.medicineName,
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.of(dialogContext)
                                                          .pop(false),
                                                  child: Text(l10n.cancel),
                                                ),
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.of(dialogContext)
                                                          .pop(true),
                                                  child: Text(l10n.finished),
                                                ),
                                              ],
                                            ),
                                          );
                                          if (confirmed == true) {
                                            await ref
                                                .read(
                                                  customerMedicinesProvider
                                                      .notifier,
                                                )
                                                .removeMedicine(item.id);
                                          }
                                        },
                                        child: Text(l10n.finished),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                    ),
                    const SizedBox(height: 14),
                    _CustomerCard(
                      title: l10n.recentScans,
                      children: ref
                          .watch(customerScanHistoryProvider)
                          .map(
                            (scan) => Padding(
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
                                          scan.medicineName,
                                          style: textTheme.titleMedium?.copyWith(
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          scan.batchNumber,
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    scan.statusLabel,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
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

class _CustomerCard extends StatelessWidget {
  const _CustomerCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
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
