import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
import '../app_language.dart';

/// Reusable offline language, guidance role, and audio settings card embedded
/// across MediGuard's Profile & Settings screens.
class LanguageSettingsCard extends ConsumerWidget {
  const LanguageSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageProvider);
    final role = ref.watch(guidanceRoleProvider);
    final autoRead = ref.watch(autoReadAudioProvider);
    final strings = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.translate_rounded, color: AppColors.primary, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  strings.languageAndAudioTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  strings.offlineTranslationBadge,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            strings.selectLanguage,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: AppLanguage.values.map((lang) {
              final selected = lang == language;
              return ChoiceChip(
                label: Text('${lang.nativeName}${lang == AppLanguage.english ? '' : ' (${lang.englishName})'}'),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
                onSelected: (_) {
                  ref.read(appLanguageProvider.notifier).setLanguage(lang);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          const SizedBox(height: 14),
          Text(
            strings.selectGuidanceRole,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: GuidanceRole.values.map((r) {
              final selected = r == role;
              return ChoiceChip(
                label: Text(strings.roleLabel(r)),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                labelStyle: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
                onSelected: (_) {
                  ref.read(guidanceRoleProvider.notifier).setRole(r);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: AppColors.border),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: autoRead,
            activeThumbColor: AppColors.primary,
            title: Text(
              strings.autoReadToggleLabel,
              style: textTheme.bodyLarge?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              strings.autoReadToggleSubtitle,
              style: textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
            onChanged: (value) {
              ref.read(autoReadAudioProvider.notifier).setEnabled(value);
            },
          ),
        ],
      ),
      ),
    );
  }
}
