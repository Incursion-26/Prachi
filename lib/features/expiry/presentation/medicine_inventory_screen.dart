import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/app_database.dart';
import '../../customer/widgets/customer_drawer.dart';
import '../../customer/widgets/customer_top_bar.dart';
import '../../shopkeeper/presentation/providers/purchases_provider.dart';
import '../../shopkeeper/widgets/shopkeeper_drawer.dart';
import '../../shopkeeper/widgets/shopkeeper_top_bar.dart';
import '../data/expiry_notification_service.dart';
import '../domain/expiry_models.dart';
import 'inventory_medicine_form_screen.dart';

/// Unified, offline-first Medicine Inventory & Expiry Tracking Dashboard
/// shared by Shopkeeper and Customer portals.
///
/// Uses only real SQLite records (zero fake medicine or supplier records),
/// supports full EN / HI / MR localization, clear status badges, search &
/// filters, editing, deletion with automatic notification cancellation, and
/// offline local reminder scheduling (30d, 7d, expiry day).
class MedicineInventoryScreen extends ConsumerStatefulWidget {
  const MedicineInventoryScreen({
    super.key,
    this.isCustomer = false,
  });

  final bool isCustomer;

  @override
  ConsumerState<MedicineInventoryScreen> createState() =>
      _MedicineInventoryScreenState();
}

class _MedicineInventoryScreenState
    extends ConsumerState<MedicineInventoryScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchCtrl = TextEditingController();
  InventoryExpiryFilter _filter = InventoryExpiryFilter.all;
  String _query = '';
  bool _isRescheduling = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openForm({Purchase? existing}) async {
    await Navigator.of(context).push<Purchase>(
      MaterialPageRoute(
        builder: (_) => InventoryMedicineFormScreen(existing: existing),
      ),
    );
    if (mounted) {
      ref.invalidate(scheduledExpiryLogsProvider);
    }
  }

  Future<void> _confirmDelete(Purchase item) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.expiryDeleteConfirmTitle),
        content: Text(
          l10n.expiryDeleteConfirmBody(item.medicineName, item.batchNumber),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.expiryDeleteMedicine),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref
        .read(expiryNotificationManagerProvider)
        .cancelMedicineNotifications(item.id);
    await ref.read(purchasesProvider.notifier).deleteMedicineItem(item.id);
    ref.invalidate(scheduledExpiryLogsProvider);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.expiryDeletedMessage)),
    );
  }

  Future<void> _enableNotifications() async {
    final manager = ref.read(expiryNotificationManagerProvider);
    await manager.requestPermissions();
    ref.invalidate(notificationsEnabledProvider);
    await _rescheduleAll();
  }

  Future<void> _rescheduleAll() async {
    if (_isRescheduling) return;
    setState(() => _isRescheduling = true);
    try {
      final items = ref.read(purchasesProvider).value ?? [];
      final l10n = context.l10n;
      final localeCode = ref.read(appLanguageProvider).code;
      final count = await ref
          .read(expiryNotificationManagerProvider)
          .rescheduleAll(
            items: items,
            l10n: l10n,
            localeCode: localeCode,
          );
      ref.invalidate(scheduledExpiryLogsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.expiryNotifRescheduledMsg(count))),
      );
    } finally {
      if (mounted) setState(() => _isRescheduling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final itemsAsync = ref.watch(purchasesProvider);
    final logsAsync = ref.watch(scheduledExpiryLogsProvider);
    final enabledAsync = ref.watch(notificationsEnabledProvider);
    final now = DateTime.now();

    return Scaffold(
      key: _scaffoldKey,
      drawer: widget.isCustomer
          ? const CustomerDrawer(currentItem: CustomerMenuItem.expiryReminders)
          : const ShopkeeperDrawer(
              currentItem: ShopkeeperMenuItem.expiryReminders,
            ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.isCustomer)
              CustomerTopBar(
                title: l10n.inventoryDashboardTitle,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else
              ShopkeeperTopBar(
                title: l10n.inventoryDashboardTitle,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              ),
            Expanded(
              child: itemsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('$e', style: textTheme.bodyMedium),
                  ),
                ),
                data: (items) {
                  final expiredCount = items
                      .where(
                        (p) =>
                            ExpiryCalculator.calculateStatus(
                              p.expiryDate,
                              now: now,
                            ) ==
                            ExpiryStatus.expired,
                      )
                      .length;
                  final expiringSoonCount = items
                      .where(
                        (p) =>
                            ExpiryCalculator.calculateStatus(
                              p.expiryDate,
                              now: now,
                            ) ==
                            ExpiryStatus.expiringSoon,
                      )
                      .length;
                  final unknownCount = items
                      .where(
                        (p) =>
                            ExpiryCalculator.calculateStatus(
                              p.expiryDate,
                              now: now,
                            ) ==
                            ExpiryStatus.unknown,
                      )
                      .length;

                  final q = _query.trim().toLowerCase();
                  final filtered = items.where((p) {
                    final status = ExpiryCalculator.calculateStatus(
                      p.expiryDate,
                      now: now,
                    );
                    final matchesFilter = switch (_filter) {
                      InventoryExpiryFilter.all => true,
                      InventoryExpiryFilter.expiringSoon =>
                        status == ExpiryStatus.expiringSoon,
                      InventoryExpiryFilter.expired =>
                        status == ExpiryStatus.expired,
                      InventoryExpiryFilter.unknown =>
                        status == ExpiryStatus.unknown,
                    };
                    if (!matchesFilter) return false;
                    if (q.isEmpty) return true;
                    return p.medicineName.toLowerCase().contains(q) ||
                        p.batchNumber.toLowerCase().contains(q) ||
                        p.manufacturer.toLowerCase().contains(q) ||
                        p.supplier.toLowerCase().contains(q);
                  }).toList()
                    ..sort(
                      (a, b) => ExpiryCalculator.compareByExpiry(
                        a.expiryDate,
                        b.expiryDate,
                        now: now,
                      ),
                    );

                  final scheduledCount = logsAsync.value?.length ?? 0;
                  final notifEnabled = enabledAsync.value ?? true;

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Summary count strip
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _CountCard(
                              label: l10n.inventoryTabAll,
                              count: items.length,
                              color: AppColors.textPrimary,
                              bg: AppColors.surface,
                              selected: _filter == InventoryExpiryFilter.all,
                              onTap: () => setState(
                                () => _filter = InventoryExpiryFilter.all,
                              ),
                            ),
                            _CountCard(
                              label: l10n.inventoryTabExpiringSoon,
                              count: expiringSoonCount,
                              color: AppColors.warning,
                              bg: AppColors.warningBackground,
                              selected:
                                  _filter == InventoryExpiryFilter.expiringSoon,
                              onTap: () => setState(
                                () => _filter =
                                    InventoryExpiryFilter.expiringSoon,
                              ),
                            ),
                            _CountCard(
                              label: l10n.inventoryTabExpired,
                              count: expiredCount,
                              color: AppColors.error,
                              bg: AppColors.errorBackground,
                              selected:
                                  _filter == InventoryExpiryFilter.expired,
                              onTap: () => setState(
                                () => _filter = InventoryExpiryFilter.expired,
                              ),
                            ),
                            _CountCard(
                              label: l10n.inventoryTabUnknown,
                              count: unknownCount,
                              color: AppColors.textSecondary,
                              bg: AppColors.background,
                              selected:
                                  _filter == InventoryExpiryFilter.unknown,
                              onTap: () => setState(
                                () => _filter = InventoryExpiryFilter.unknown,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Honest safety disclaimer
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
                                  l10n.expirySafetyDisclaimer,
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

                        // Offline Notification Status Card
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.notifications_active_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      l10n.expiryNotifCardTitle,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                notifEnabled
                                    ? l10n.expiryNotifScheduledCount(
                                        scheduledCount,
                                      )
                                    : l10n.expiryNotifPermissionNeeded,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (!notifEnabled)
                                    OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 38),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                      ),
                                      onPressed: _isRescheduling
                                          ? null
                                          : _enableNotifications,
                                      icon: const Icon(
                                        Icons.notifications_outlined,
                                        size: 16,
                                      ),
                                      label: Text(
                                        l10n.expiryNotifEnableButton,
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    ),
                                  OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                    onPressed: _isRescheduling
                                        ? null
                                        : _rescheduleAll,
                                    icon: _isRescheduling
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.sync_rounded,
                                            size: 16,
                                          ),
                                    label: Text(
                                      l10n.expiryNotifRescheduleButton,
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Action buttons (Add medicine + Scan with OCR)
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final addBtn = ElevatedButton.icon(
                              onPressed: () => _openForm(),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(
                                l10n.expiryAddMedicine,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                            final scanBtn = OutlinedButton.icon(
                              onPressed: () => context.go(
                                widget.isCustomer
                                    ? CustomerMenuItem.scanMedicine.route
                                    : ShopkeeperMenuItem.scanMedicine.route,
                              ),
                              icon: const Icon(
                                Icons.document_scanner_outlined,
                                size: 18,
                              ),
                              label: Text(
                                l10n.expiryScanWithOcr,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                            if (constraints.maxWidth >= 340) {
                              return Row(
                                children: [
                                  Expanded(child: addBtn),
                                  const SizedBox(width: 8),
                                  Expanded(child: scanBtn),
                                ],
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                addBtn,
                                const SizedBox(height: 8),
                                scanBtn,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        // Search bar
                        TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: l10n.expirySearchHint,
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    tooltip: l10n.expiryClear,
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _query = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Inventory list sorted by expiry date
                        if (items.isEmpty)
                          _EmptyStateCard(text: l10n.expiryEmptyInventory)
                        else if (filtered.isEmpty)
                          _EmptyStateCard(text: l10n.expiryEmptyFiltered)
                        else
                          for (final item in filtered)
                            _InventoryItemCard(
                              item: item,
                              now: now,
                              onEdit: () => _openForm(existing: item),
                              onDelete: () => _confirmDelete(item),
                            ),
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

class _CountCard extends StatelessWidget {
  const _CountCard({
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
        constraints: const BoxConstraints(minWidth: 78),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 1.6 : 1.0,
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

class _InventoryItemCard extends StatelessWidget {
  const _InventoryItemCard({
    required this.item,
    required this.now,
    required this.onEdit,
    required this.onDelete,
  });

  final Purchase item;
  final DateTime now;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final status = ExpiryCalculator.calculateStatus(item.expiryDate, now: now);
    final days = ExpiryCalculator.daysRemaining(item.expiryDate, now: now);

    final (statusLabel, fg, bg, countdownText) = switch (status) {
      ExpiryStatus.expired => (
          l10n.expiryStatusExpired,
          AppColors.error,
          AppColors.errorBackground,
          l10n.expiryDaysOverdue((days ?? 0).abs()),
        ),
      ExpiryStatus.expiringSoon => (
          l10n.expiryStatusExpiringSoon,
          AppColors.warning,
          AppColors.warningBackground,
          l10n.expiryDaysRemaining(days ?? 0),
        ),
      ExpiryStatus.safeDateRange => (
          l10n.expiryStatusSafeRange,
          AppColors.primary,
          AppColors.primaryLight,
          l10n.expiryDaysRemaining(days ?? 0),
        ),
      ExpiryStatus.unknown => (
          l10n.expiryStatusUnknown,
          AppColors.textSecondary,
          AppColors.background,
          l10n.expiryDateNotSet,
        ),
    };

    final borderColor = switch (status) {
      ExpiryStatus.expired => AppColors.error.withValues(alpha: 0.45),
      ExpiryStatus.expiringSoon => AppColors.warning.withValues(alpha: 0.45),
      _ => AppColors.border,
    };

    final alertBadgeColor = switch (item.alertStatus) {
      'MATCH' => AppColors.error,
      'NEAR_MATCH' => AppColors.warning,
      _ => AppColors.textSecondary,
    };
    final alertBadgeText = switch (item.alertStatus) {
      'MATCH' => l10n.expiryVerificationAlertBadge(l10n.statusMatch),
      'NEAR_MATCH' => l10n.expiryVerificationAlertBadge(l10n.statusNearMatch),
      _ => l10n.expiryNoAlertInLocalDb,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 1.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.medicineName,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: fg.withValues(alpha: 0.35)),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            [
              '${l10n.batchNumberLabel}: ${item.batchNumber}',
              '${l10n.quantityLabel}: ${item.quantity}',
            ].join(' · '),
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (item.manufacturer.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              '${l10n.manufacturerLabel}: ${item.manufacturer}',
              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
          if (item.supplier.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              '${l10n.supplierLabel}: ${item.supplier}',
              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
          if (item.mfgDate != null) ...[
            const SizedBox(height: 2),
            Text(
              '${l10n.mfgDateLabel}: ${ExpiryCalculator.formatIsoDate(item.mfgDate!)}',
              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
          const SizedBox(height: 2),
          Text(
            item.expiryDate != null
                ? '${l10n.expDateLabel}: ${ExpiryCalculator.formatIsoDate(item.expiryDate!)} · $countdownText'
                : countdownText,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.expiryDateAdded(
              ExpiryCalculator.formatIsoDate(item.createdAt),
            ),
            style: textTheme.bodyMedium?.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 4),
          Text(
            alertBadgeText,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: alertBadgeColor,
            ),
          ),
          if (item.notes != null && item.notes!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              item.notes!,
              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(l10n.edit),
              ),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                icon: const Icon(Icons.delete_outline, size: 16),
                label: Text(l10n.expiryDeleteMedicine),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            size: 36,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
