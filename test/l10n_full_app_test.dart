import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:medicine_verification_system/core/localization/app_language.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/auth/presentation/screens/auth_choice_screen.dart';
import 'package:medicine_verification_system/features/auth/presentation/screens/login_screen.dart';
import 'package:medicine_verification_system/features/auth/presentation/screens/register_screen.dart';
import 'package:medicine_verification_system/features/auth/presentation/screens/role_selection_screen.dart';

class _MemStorage implements PreferencesStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

bool _containsDevanagari(String text) =>
    RegExp(r'[\u0900-\u097F]').hasMatch(text);

void main() {
  group('Official ARB generated AppLocalizations', () {
    test('en, hi, and mr locales load properly with Devanagari scripts', () async {
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final hi = await AppLocalizations.delegate.load(const Locale('hi'));
      final mr = await AppLocalizations.delegate.load(const Locale('mr'));

      expect(en.whoAreYou, 'Who are you?');
      expect(_containsDevanagari(hi.whoAreYou), isTrue);
      expect(_containsDevanagari(mr.whoAreYou), isTrue);

      // Verify Marathi is genuinely Marathi, not copied from Hindi.
      expect(mr.whoAreYou, isNot(hi.whoAreYou));
      expect(mr.menuScanMedicine, isNot(hi.menuScanMedicine));
      expect(mr.verificationResultTitle, isNot(hi.verificationResultTitle));
      expect(mr.statusNotListedSubtitle, isNot(hi.statusNotListedSubtitle));
      expect(mr.cancel, isNot(hi.cancel));
      expect(mr.edit, isNot(hi.edit));
      expect(mr.home, isNot(hi.home));
      expect(mr.checkMedicine, isNot(hi.checkMedicine));
      expect(mr.dashboard, isNot(en.dashboard));
    });

    test('unsupported stored language code falls back cleanly to English', () {
      expect(AppLanguage.fromCode('xx'), AppLanguage.english);
      expect(AppLanguage.fromCode(null), AppLanguage.english);
      expect(AppLanguage.fromCode('hi'), AppLanguage.hindi);
      expect(AppLanguage.fromCode('mr'), AppLanguage.marathi);
    });

    test('AppTheme configures Devanagari font fallback for Hindi and Marathi', () {
      expect(
        AppTheme.lightTheme.textTheme.bodyMedium?.fontFamilyFallback,
        contains('Noto Sans Devanagari'),
      );
    });
  });

  group('App-wide live locale switching & navigation persistence', () {
    Widget buildHarness(PreferencesStorage storage, AppLanguage initial) {
      final router = GoRouter(
        initialLocation: '/roles',
        routes: [
          GoRoute(
            path: '/roles',
            builder: (_, _) => const RoleSelectionScreen(),
          ),
          GoRoute(
            path: '/auth-choice',
            builder: (_, _) => const AuthChoiceScreen(),
          ),
          GoRoute(
            path: '/login',
            builder: (_, _) => const LoginScreen(),
          ),
          GoRoute(
            path: '/register',
            builder: (_, _) => const RegisterScreen(),
          ),
        ],
      );

      return ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
          appLanguageProvider.overrideWith(() => AppLanguageNotifier(initial)),
        ],
        child: Consumer(
          builder: (_, ref, _) {
            final lang = ref.watch(appLanguageProvider);
            return MaterialApp.router(
              locale: Locale(lang.code),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: appLocalizationsDelegates,
              theme: AppTheme.lightTheme,
              routerConfig: router,
            );
          },
        ),
      );
    }

    testWidgets('switching to Hindi updates RoleSelection and persists across navigation', (tester) async {
      final storage = _MemStorage();
      await tester.pumpWidget(buildHarness(storage, AppLanguage.english));
      await tester.pumpAndSettle();

      expect(find.text('Who are you?'), findsOneWidget);

      // Open entry-screen language selector and pick Hindi.
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('हिंदी (Hindi)'));
      await tester.pumpAndSettle();

      expect(find.text('आपकी भूमिका क्या है?'), findsOneWidget);
      expect(find.text('दुकानदार'), findsOneWidget);
      expect(storage.values[AppLanguageNotifier.storageKey], 'hi');

      // Navigate to AuthChoice -> Login and confirm Hindi stays active.
      await tester.tap(find.text('दुकानदार'));
      await tester.pumpAndSettle();
      expect(find.text('साइन इन करें या नया खाता बनाएं'), findsOneWidget);

      await tester.tap(find.text('लॉगिन'));
      await tester.pumpAndSettle();
      expect(find.text('पुनः स्वागत है'), findsOneWidget);
      expect(find.text('ईमेल'), findsOneWidget);
      expect(find.text('पासवर्ड'), findsOneWidget);
    });

    testWidgets('launches immediately in persisted Marathi locale', (tester) async {
      final storage = _MemStorage()..values[AppLanguageNotifier.storageKey] = 'mr';
      await tester.pumpWidget(buildHarness(storage, AppLanguage.marathi));
      await tester.pumpAndSettle();

      expect(find.text('तुम्ही कोण आहात?'), findsOneWidget);
      expect(find.text('पुढे जाण्यासाठी तुमची भूमिका निवडा'), findsOneWidget);
      expect(find.text('दुकानदार'), findsOneWidget);

      await tester.tap(find.text('दुकानदार'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('नोंदणी (नवीन वापरकर्ता)'));
      await tester.pumpAndSettle();
      expect(find.text('तुमचे खाते तयार करा'), findsOneWidget);
      expect(find.text('पूर्ण नाव'), findsOneWidget);
    });
  });
}
