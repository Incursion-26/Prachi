import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/localization/widgets/language_settings_card.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/shopkeeper_drawer.dart';
import '../widgets/shopkeeper_top_bar.dart';
import 'providers/shopkeeper_profile_provider.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    ShopkeeperProfile profile,
  ) async {
    final formKey = GlobalKey<FormState>();
    final shopController = TextEditingController(text: profile.shopName);
    final ownerController = TextEditingController(text: profile.ownerName);
    final addressController = TextEditingController(text: profile.address);

    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        l10n.editProfile,
                        style: Theme.of(sheetContext).textTheme.headlineSmall,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.shopName),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: shopController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.errorShopNameEmpty
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.ownerName),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: ownerController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.errorOwnerNameEmpty
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.shopAddress),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: addressController,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.errorShopAddressEmpty
                        : null,
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await ref
                          .read(shopkeeperProfileProvider.notifier)
                          .updateProfile(
                            shopName: shopController.text,
                            ownerName: ownerController.text,
                            address: addressController.text,
                          );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.profileUpdated)),
                        );
                      }
                    },
                    child: Text(l10n.saveChanges),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final profile = ref.watch(shopkeeperProfileProvider);
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      key: scaffoldKey,
      drawer: const ShopkeeperDrawer(
        currentItem: ShopkeeperMenuItem.profileAndSettings,
      ),
      body: SafeArea(
        child: Column(
          children: [
            ShopkeeperTopBar(
              title: l10n.profileAndSettings,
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
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.shopName,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.shopName,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.ownerName,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.ownerName,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.shopAddress,
                            style: textTheme.bodyMedium?.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            profile.address,
                            style: textTheme.bodyLarge?.copyWith(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _showEditDialog(context, ref, profile),
                      child: Text(l10n.edit),
                    ),
                    const SizedBox(height: 18),
                    const LanguageSettingsCard(),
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
