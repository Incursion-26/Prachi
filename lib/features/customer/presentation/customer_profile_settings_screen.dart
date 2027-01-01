import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/localization/widgets/language_settings_card.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/customer_drawer.dart';
import '../widgets/customer_top_bar.dart';
import 'providers/customer_state_provider.dart';

class CustomerProfileSettingsScreen extends ConsumerWidget {
  const CustomerProfileSettingsScreen({super.key});

  Future<void> _showEditDialog(
    BuildContext context,
    WidgetRef ref,
    CustomerProfile profile,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: profile.name);
    final phoneController = TextEditingController(text: profile.phone);
    final ageController = TextEditingController(text: profile.age);
    final cityController = TextEditingController(text: profile.city);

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
                        'Edit profile',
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
                  const Text('Name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your name.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  const Text('Phone (10 digits)'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    validator: (v) {
                      final trimmed = v?.trim() ?? '';
                      if (!RegExp(r'^\d{10}$').hasMatch(trimmed)) {
                        return 'Phone must be 10 digits.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text('Age'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0 || n > 120) {
                        return 'Please enter a valid age.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text('City'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: cityController,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your city.'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await ref
                          .read(customerProfileProvider.notifier)
                          .updateProfile(
                            name: nameController.text,
                            phone: phoneController.text,
                            age: ageController.text,
                            city: cityController.text,
                          );
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profile updated.')),
                        );
                      }
                    },
                    child: const Text('Save changes'),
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
    final profile = ref.watch(customerProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    final l10n = context.l10n;
    return Scaffold(
      key: _scaffoldKey(scaffoldKey),
      drawer: const CustomerDrawer(
        currentItem: CustomerMenuItem.profileAndSettings,
      ),
      body: SafeArea(
        child: Column(
          children: [
            CustomerTopBar(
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
                          _ProfileField(
                            label: l10n.name,
                            value: profile.name,
                            textTheme: textTheme,
                          ),
                          const Divider(height: 24, color: AppColors.border),
                          _ProfileField(
                            label: l10n.phone,
                            value: profile.phone,
                            textTheme: textTheme,
                          ),
                          const Divider(height: 24, color: AppColors.border),
                          _ProfileField(
                            label: l10n.age,
                            value: profile.age,
                            textTheme: textTheme,
                          ),
                          const Divider(height: 24, color: AppColors.border),
                          _ProfileField(
                            label: l10n.city,
                            value: profile.city,
                            textTheme: textTheme,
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

  GlobalKey<ScaffoldState> _scaffoldKey(GlobalKey<ScaffoldState> key) => key;
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.value,
    required this.textTheme,
  });

  final String label;
  final String value;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.bodyMedium?.copyWith(fontSize: 12)),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
