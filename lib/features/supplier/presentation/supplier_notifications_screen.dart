import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';
import '../data/supplier_sample_data.dart';
import '../widgets/supplier_drawer.dart';
import '../widgets/supplier_top_bar.dart';
import 'providers/supplier_state_provider.dart';
import 'providers/supplier_stock_provider.dart';

class SupplierNotificationsScreen extends ConsumerWidget {
  const SupplierNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final stock = ref.watch(supplierStockProvider);
    final requests = ref.watch(supplierRequestsProvider);
    final readIds = ref.watch(supplierReadNotificationsProvider);

    final matchedStock = stock.where((s) => s.isAlertMatch).toList();
    final vendorReplies = requests
        .where(
          (r) =>
              r.supplierName == SupplierSampleData.supplierName &&
              r.status != SupplierRequestStatus.newRequest,
        )
        .toList();

    final items = [
      ...matchedStock.map(
        (s) => (
          id: 'stock_${s.id}',
          title: '${s.medicineName} (${s.batchNumber})',
          subtitle: '${s.companyName} · Matched on alert list',
          tag: 'MATCHED STOCK',
          isUrgent: true,
          route: '${SupplierMenuItem.companyStockLog.route}?matchedOnly=true',
        ),
      ),
      ...vendorReplies.map(
        (r) => (
          id: 'reply_${r.id}',
          title: '${r.medicineName} (${r.companyName})',
          subtitle: r.vendorMessage.isNotEmpty
              ? 'Vendor: ${r.vendorMessage}'
              : 'Status updated to ${r.status.label}',
          tag: r.status.label,
          isUrgent: r.status == SupplierRequestStatus.declined,
          route: SupplierMenuItem.myRequests.route,
        ),
      ),
    ];

    return Scaffold(
      key: scaffoldKey,
      drawer: const SupplierDrawer(currentItem: SupplierMenuItem.notifications),
      body: SafeArea(
        child: Column(
          children: [
            SupplierTopBar(
              title: 'Notifications',
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isRead = readIds.contains(item.id);
                  return Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () {
                        ref
                            .read(supplierReadNotificationsProvider.notifier)
                            .markRead(item.id);
                        context.push(item.route);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isRead ? AppColors.border : AppColors.primary,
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
                                    item.title,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontSize: 15,
                                      fontWeight: isRead
                                          ? FontWeight.w500
                                          : FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.subtitle,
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
                                color: item.isUrgent
                                    ? AppColors.errorBackground
                                    : AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.tag,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: item.isUrgent
                                      ? AppColors.error
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
