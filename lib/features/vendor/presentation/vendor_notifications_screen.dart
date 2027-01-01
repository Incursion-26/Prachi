import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';
import '../widgets/vendor_drawer.dart';
import '../widgets/vendor_top_bar.dart';
import 'providers/vendor_state_provider.dart';

class VendorNotificationsScreen extends ConsumerWidget {
  const VendorNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final requests = ref.watch(supplierRequestsProvider);
    final readIds = ref.watch(vendorReadNotificationsProvider);

    final newRequests = requests
        .where((r) => r.status == SupplierRequestStatus.newRequest)
        .toList();

    final items = [
      (
        id: 'company_alert_kvr_2409a',
        title: 'Ceftrilax 250 (KVR-2409A)',
        subtitle: 'In CDSCO NSQ alert list 2026-11 · Assay',
        tag: 'IN ALERT LIST',
        isUrgent: true,
        route: VendorMenuItem.companyAlerts.route,
      ),
      ...newRequests.map(
        (r) => (
          id: 'req_${r.id}',
          title: '${r.supplierName} (${r.medicineName})',
          subtitle: '${r.quantity} units · ${r.region} · ${r.requestedOn}',
          tag: 'NEW REQUEST',
          isUrgent: false,
          route: '${VendorMenuItem.supplierRequests.route}/${r.id}',
        ),
      ),
    ];

    return Scaffold(
      key: scaffoldKey,
      drawer: const VendorDrawer(currentItem: VendorMenuItem.notifications),
      body: SafeArea(
        child: Column(
          children: [
            VendorTopBar(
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
                            .read(vendorReadNotificationsProvider.notifier)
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
                                    : AppColors.warningBackground,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.tag,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: item.isUrgent
                                      ? AppColors.error
                                      : AppColors.warning,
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
