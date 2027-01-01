import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/localization/app_language.dart';
import 'core/localization/l10n_extensions.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/expiry/data/expiry_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Preload saved locale before first frame so Hindi/Marathi persists immediately
  // after restarting the app or rebooting the phone.
  final storage = SecurePreferencesStorage();
  AppLanguage initialLanguage = AppLanguage.english;
  try {
    final savedCode = await storage.read(AppLanguageNotifier.storageKey);
    initialLanguage = AppLanguage.fromCode(savedCode);
  } catch (_) {}

  final container = ProviderContainer(
    overrides: [
      preferencesStorageProvider.overrideWithValue(storage),
      appLanguageProvider.overrideWith(() => AppLanguageNotifier(initialLanguage)),
    ],
  );

  // Best-effort offline rescheduling of expiry reminders on launch / after
  // device restart, localized to the user's persisted language (EN / HI / MR).
  unawaited(() async {
    try {
      final db = container.read(appDatabaseProvider);
      final items = await db.getAllPurchases();
      if (items.isEmpty) return;
      final l10n = await AppLocalizations.delegate.load(
        Locale(initialLanguage.code),
      );
      await container.read(expiryNotificationManagerProvider).rescheduleAll(
            items: items,
            l10n: l10n,
            localeCode: initialLanguage.code,
          );
    } catch (_) {}
  }());

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const MedicineVerificationApp(),
    ),
  );
}
