import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extensions.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/customer_drawer.dart';
import '../widgets/customer_top_bar.dart';
import 'providers/customer_state_provider.dart';

class MyAllergiesScreen extends ConsumerStatefulWidget {
  const MyAllergiesScreen({super.key});

  @override
  ConsumerState<MyAllergiesScreen> createState() => _MyAllergiesScreenState();
}

class _MyAllergiesScreenState extends ConsumerState<MyAllergiesScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addAllergy() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(customerAllergiesProvider.notifier).addAllergy(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final allergies = ref.watch(customerAllergiesProvider);
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const CustomerDrawer(currentItem: CustomerMenuItem.myAllergies),
      body: SafeArea(
        child: Column(
          children: [
            CustomerTopBar(
              title: l10n.menuMyAllergies,
              subtitle: null,
              showAlertsButton: false,
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.custAllergyAddLabel,
                      style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              hintText: l10n.custAllergyHint,
                            ),
                            onSubmitted: (_) => _addAllergy(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(80, 48),
                          ),
                          onPressed: _addAllergy,
                          child: Text(l10n.custAllergyAddBtn),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ...allergies.map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item,
                                style: textTheme.titleMedium,
                              ),
                            ),
                            IconButton(
                              onPressed: () => ref
                                  .read(customerAllergiesProvider.notifier)
                                  .removeAllergy(item),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
