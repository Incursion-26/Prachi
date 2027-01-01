import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/data/app_database.dart';
import '../../customer/widgets/customer_drawer.dart';
import '../../customer/widgets/customer_top_bar.dart';
import '../../shopkeeper/widgets/shopkeeper_drawer.dart';
import '../../shopkeeper/widgets/shopkeeper_top_bar.dart';
import '../data/verification_history_repository.dart';
import 'verification_report_detail_screen.dart';

/// Unified offline Verification History & Reports screen shared by Shopkeeper
/// (`/shopkeeper/reports`) and Customer (`/customer/scan-history`).
class VerificationHistoryScreen extends ConsumerStatefulWidget {
  const VerificationHistoryScreen({
    super.key,
    this.isCustomer = false,
  });

  final bool isCustomer;

  @override
  ConsumerState<VerificationHistoryScreen> createState() =>
      _VerificationHistoryScreenState();
}

class _VerificationHistoryScreenState
    extends ConsumerState<VerificationHistoryScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'ALL';
  bool _newestFirst = true;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final historyAsync = ref.watch(verificationHistoryProvider);

    return Scaffold(
      key: _scaffoldKey,
      drawer: widget.isCustomer
          ? const CustomerDrawer(currentItem: CustomerMenuItem.scanHistory)
          : const ShopkeeperDrawer(currentItem: ShopkeeperMenuItem.reports),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.isCustomer)
              CustomerTopBar(
                title: l10n.historyScreenTitle,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              )
            else
              ShopkeeperTopBar(
                title: l10n.historyScreenTitle,
                subtitle: null,
                showAlertsButton: false,
                onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                onAlertsTap: () {},
              ),
            Expanded(
              child: historyAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      l10n.historyErrorLoad,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
                data: (rows) {
                  final q = _query.trim().toLowerCase();
                  final filtered = rows.where((r) {
                    if (_statusFilter != 'ALL' &&
                        r.status.toUpperCase() != _statusFilter) {
                      return false;
                    }
                    if (q.isEmpty) return true;
                    return r.medicineName.toLowerCase().contains(q) ||
                        r.batchNumber.toLowerCase().contains(q) ||
                        r.manufacturer.toLowerCase().contains(q);
                  }).toList()
                    ..sort((a, b) {
                      final cmp = a.verifiedAt.compareTo(b.verifiedAt);
                      return _newestFirst ? -cmp : cmp;
                    });

                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Total count + sort toggle header
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n.historyTotalRecords(rows.length),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                              ),
                              onPressed: () =>
                                  setState(() => _newestFirst = !_newestFirst),
                              icon: Icon(
                                _newestFirst
                                    ? Icons.arrow_downward_rounded
                                    : Icons.arrow_upward_rounded,
                                size: 15,
                              ),
                              label: Text(
                                _newestFirst
                                    ? l10n.historySortNewest
                                    : l10n.historySortOldest,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Search bar
                        TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          decoration: InputDecoration(
                            hintText: l10n.historySearchHint,
                            prefixIcon: const Icon(Icons.search, size: 20),
                            suffixIcon: _query.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchCtrl.clear();
                                      setState(() => _query = '');
                                    },
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Status filter chips
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final entry in [
                              ('ALL', l10n.historyFilterAll),
                              ('MATCH', l10n.statusMatch),
                              ('NEAR MATCH', l10n.statusNearMatch),
                              ('NOT LISTED', l10n.statusNotListed),
                            ])
                              ChoiceChip(
                                label: Text(entry.$2),
                                selected: _statusFilter == entry.$1,
                                visualDensity: VisualDensity.compact,
                                selectedColor: AppColors.primary,
                                backgroundColor: AppColors.surface,
                                labelStyle: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _statusFilter == entry.$1
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                                side: BorderSide(
                                  color: _statusFilter == entry.$1
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                                onSelected: (_) =>
                                    setState(() => _statusFilter = entry.$1),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        if (rows.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.history_rounded,
                                  size: 38,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  l10n.historyEmptyTitle,
                                  textAlign: TextAlign.center,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.historyEmptyBody,
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          )
                        else if (filtered.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              l10n.historyEmptyFiltered,
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium,
                            ),
                          )
                        else
                          for (final item in filtered)
                            _HistoryCard(
                              entry: item,
                              onTap: () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        VerificationReportDetailScreen(
                                      entry: item,
                                    ),
                                  ),
                                );
                              },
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.entry,
    required this.onTap,
  });

  final VerificationHistoryData entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final statusUpper = entry.status.toUpperCase();

    final (fg, bg) = switch (statusUpper) {
      'MATCH' => (AppColors.error, AppColors.errorBackground),
      'NEAR MATCH' => (AppColors.warning, AppColors.warningBackground),
      _ => (AppColors.textPrimary, AppColors.background),
    };

    final dt = entry.verifiedAt;
    final dateStr =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: statusUpper == 'NOT LISTED'
                ? AppColors.border
                : fg.withValues(alpha: 0.45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        entry.medicineName.isEmpty
                            ? l10n.notProvided
                            : entry.medicineName,
                        softWrap: true,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: statusUpper == 'NOT LISTED'
                              ? AppColors.border
                              : fg.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        statusUpper,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.batchNumberLabel}: ${entry.batchNumber}',
                  softWrap: true,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (entry.manufacturer.isNotEmpty)
                  Text(
                    '${l10n.manufacturerLabel}: ${entry.manufacturer}',
                    softWrap: true,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 10,
                  runSpacing: 2,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      dateStr,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 11.5),
                    ),
                    Text(
                      l10n.historyViewReport,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
