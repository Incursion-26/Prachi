import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../shared/data/supplier_requests_store.dart';
import '../widgets/vendor_drawer.dart';
import '../widgets/vendor_top_bar.dart';

class SupplierRequestsScreen extends ConsumerStatefulWidget {
  const SupplierRequestsScreen({
    super.key,
    this.initialFilter,
  });

  final String? initialFilter;

  @override
  ConsumerState<SupplierRequestsScreen> createState() =>
      _SupplierRequestsScreenState();
}

class _SupplierRequestsScreenState
    extends ConsumerState<SupplierRequestsScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late String _selectedFilter;

  static const _filters = [
    ('all', 'All'),
    ('newRequest', 'New'),
    ('accepted', 'Accepted'),
    ('responded', 'Responded'),
    ('declined', 'Declined'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter ?? 'all';
  }

  @override
  void didUpdateWidget(covariant SupplierRequestsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialFilter != oldWidget.initialFilter &&
        widget.initialFilter != null) {
      _selectedFilter = widget.initialFilter!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final allRequests = ref.watch(supplierRequestsProvider);

    final filtered = _selectedFilter == 'all'
        ? allRequests
        : allRequests
            .where((r) => r.status.name == _selectedFilter)
            .toList();

    return Scaffold(
      key: _scaffoldKey,
      drawer: const VendorDrawer(currentItem: VendorMenuItem.supplierRequests),
      body: SafeArea(
        child: Column(
          children: [
            VendorTopBar(
              title: 'Supplier requests',
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final (key, label) = _filters[index];
                  final isSelected = _selectedFilter == key;
                  return ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    selectedColor: AppColors.primaryLight,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                    onSelected: (_) => setState(() => _selectedFilter = key),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'No requests in this category.',
                        style: textTheme.bodyMedium,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = filtered[index];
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

                        return Material(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => context.push('/vendor/requests/${r.id}'),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.supplierName,
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${r.medicineName} · ${r.quantity} units · ${r.region}',
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Requested on ${r.requestedOn}',
                                          style: textTheme.bodyMedium?.copyWith(
                                            fontSize: 12,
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
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      r.status.label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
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
