import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';
import '../data/supplier_sample_data.dart';
import '../widgets/supplier_drawer.dart';
import '../widgets/supplier_top_bar.dart';

class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final allRequests = ref.watch(supplierRequestsProvider);

    final myRequests = allRequests
        .where((r) => r.supplierName == SupplierSampleData.supplierName)
        .toList();

    return Scaffold(
      key: scaffoldKey,
      drawer: const SupplierDrawer(currentItem: SupplierMenuItem.myRequests),
      body: SafeArea(
        child: Column(
          children: [
            SupplierTopBar(
              title: 'My requests',
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: myRequests.isEmpty
                  ? Center(
                      child: Text(
                        'No requests sent yet.',
                        style: textTheme.bodyMedium,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: myRequests.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = myRequests[index];
                        final statusLabel =
                            r.status == SupplierRequestStatus.newRequest
                                ? 'PENDING'
                                : r.status.label;
                        final (statusColor, statusBg) = switch (r.status) {
                          SupplierRequestStatus.newRequest => (
                              AppColors.warning,
                              AppColors.warningBackground,
                            ),
                          SupplierRequestStatus.accepted => (
                              AppColors.primary,
                              AppColors.primaryLight,
                            ),
                          SupplierRequestStatus.declined => (
                              AppColors.error,
                              AppColors.errorBackground,
                            ),
                          SupplierRequestStatus.responded => (
                              AppColors.textSecondary,
                              AppColors.background,
                            ),
                        };

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.medicineName,
                                      style: textTheme.titleMedium,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${r.companyName} · ${r.quantity} units · ${r.region}',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                'Requested on ${r.requestedOn}',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                              if (r.vendorMessage.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Vendor: ${r.vendorMessage}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                      color: AppColors.textPrimary,
                                    ),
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
