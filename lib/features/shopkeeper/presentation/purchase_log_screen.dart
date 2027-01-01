import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';
import 'providers/purchases_provider.dart';

class PurchaseLogScreen extends ConsumerWidget {
  const PurchaseLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final purchasesAsync = ref.watch(purchasesProvider);

    return Scaffold(
      key: _scaffoldKey(scaffoldKey),
      drawer: const ShopkeeperDrawer(
        currentItem: ShopkeeperMenuItem.purchaseLog,
      ),
      body: SafeArea(
        child: Column(
          children: [
            ShopkeeperTopBar(
              title: l10n.menuPurchaseLog,
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: purchasesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      '$e',
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
                data: (purchases) {
                  if (purchases.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.expiryEmptyInventory,
                          style: textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: purchases.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = purchases[index];
                      final expiryStr = p.expiryDate == null
                          ? l10n.commonNotSet
                          : '${p.expiryDate!.year}-${p.expiryDate!.month.toString().padLeft(2, '0')}-${p.expiryDate!.day.toString().padLeft(2, '0')}';

                      final (badgeLabel, badgeColor, badgeBg) =
                          switch (p.alertStatus) {
                        'MATCH' => (
                            'MATCH',
                            AppColors.error,
                            AppColors.errorBackground,
                          ),
                        'NEAR_MATCH' => (
                            'NEAR MATCH',
                            AppColors.warning,
                            AppColors.warningBackground,
                          ),
                        _ => (
                            'No alert',
                            AppColors.primary,
                            AppColors.primaryLight,
                          ),
                      };

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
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
                                    p.medicineName,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${p.batchNumber} · ${p.supplier}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Qty: ${p.quantity} · Exp: $expiryStr',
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
                                color: badgeBg,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                badgeLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: badgeColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  GlobalKey<ScaffoldState> _scaffoldKey(GlobalKey<ScaffoldState> key) => key;
}
