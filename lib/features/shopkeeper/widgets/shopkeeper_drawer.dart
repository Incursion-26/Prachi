import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../presentation/providers/shopkeeper_profile_provider.dart';

enum ShopkeeperMenuItem {
  home('Home', '/shopkeeper'),
  scanMedicine('Scan medicine', '/shopkeeper/scan'),
  addPurchase('Add purchase', '/shopkeeper/add-purchase'),
  purchaseLog('Purchase log', '/shopkeeper/purchase-log'),
  governmentAlertList('Government alert list', '/shopkeeper/alerts-list'),
  suppliers('Suppliers', '/shopkeeper/suppliers'),
  expiryReminders('Expiry reminders', '/shopkeeper/expiry-reminders'),
  reports('Reports', '/shopkeeper/reports'),
  profileAndSettings('Profile and settings', '/shopkeeper/profile');

  const ShopkeeperMenuItem(this.label, this.route);
  final String label;
  final String route;
}

class ShopkeeperDrawer extends ConsumerWidget {
  const ShopkeeperDrawer({
    super.key,
    required this.currentItem,
  });

  final ShopkeeperMenuItem currentItem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final shopName = ref.watch(shopkeeperProfileProvider).shopName;

    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.shopkeeperPortal,
                    style: textTheme.headlineSmall?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    shopName,
                    style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...ShopkeeperMenuItem.values.map((item) {
              final isSelected = item == currentItem;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Material(
                  color: isSelected
                      ? AppColors.primaryLight
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () {
                      Navigator.of(context).pop();
                      if (!isSelected) {
                        context.go(item.route);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Text(
                        item.localizedLabel(l10n),
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () async {
                  Navigator.of(context).pop();
                  ref.read(selectedRoleProvider.notifier).select(null);
                  await ref.read(authProvider.notifier).logout();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  child: Text(
                    l10n.logout,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
