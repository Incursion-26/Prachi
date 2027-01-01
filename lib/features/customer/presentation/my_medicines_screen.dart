import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/customer_drawer.dart';
import '../widgets/customer_top_bar.dart';
import 'providers/customer_state_provider.dart';

class MyMedicinesScreen extends ConsumerWidget {
  const MyMedicinesScreen({super.key});

  Future<void> _confirmFinish(
    BuildContext context,
    WidgetRef ref,
    SavedCustomerMedicine item,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.custMarkFinishedTitle),
        content: Text(l10n.custMarkFinishedBody(item.medicineName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.custFinishedBtn),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(customerMedicinesProvider.notifier).removeMedicine(item.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final medicines = ref.watch(customerMedicinesProvider);

    return Scaffold(
      key: scaffoldKey,
      drawer: const CustomerDrawer(currentItem: CustomerMenuItem.myMedicines),
      body: SafeArea(
        child: Column(
          children: [
            CustomerTopBar(
              title: l10n.menuMyMedicines,
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton(
                      onPressed: () => context.go('/customer/add-medicine'),
                      child: Text(l10n.expiryAddMedicine),
                    ),
                    const SizedBox(height: 16),
                    if (medicines.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            l10n.custMyMedicinesEmpty,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      )
                    else
                      ...medicines.map((item) {
                        final Color statusColor = switch (item.alertStatus) {
                          'MATCH' => AppColors.error,
                          'NEAR MATCH' => AppColors.warning,
                          _ => AppColors.primary,
                        };
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.medicineName,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.batchNumber} · Qty: ${item.quantity}',
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.expiryLabel,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.alertStatus,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(88, 38),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                ),
                                onPressed: () =>
                                    _confirmFinish(context, ref, item),
                                child: Text(l10n.custFinishedBtn),
                              ),
                            ],
                          ),
                        );
                      }),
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
