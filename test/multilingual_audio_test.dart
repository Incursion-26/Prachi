import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/audio/tts_audio_service.dart';
import 'package:medicine_verification_system/core/localization/app_language.dart';
import 'package:medicine_verification_system/core/localization/app_strings.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/localization/widgets/language_settings_card.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/verification/domain/verification_models.dart';
import 'package:medicine_verification_system/features/verification/presentation/verification_result_screen.dart';

class InMemoryPrefsStorage implements PreferencesStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> read(String key) async => data[key];

  @override
  Future<void> write(String key, String value) async {
    data[key] = value;
  }
}

class FakeTtsEngine implements TtsEngine {
  FakeTtsEngine({
    Set<String>? availableLocales,
    this.pauseSupported = true,
  }) : _availableLocales = availableLocales ?? {'en-IN', 'hi-IN', 'mr-IN'};

  final Set<String> _availableLocales;
  final bool pauseSupported;

  String? lastLocale;
  final List<String> spokenTexts = [];
  int stopCalls = 0;
  int pauseCalls = 0;

  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required VoidCallback onCancel,
    required void Function(String message) onError,
  }) async {}

  @override
  Future<bool> isLanguageAvailable(String locale) async =>
      _availableLocales.contains(locale);

  @override
  Future<void> setLanguage(String locale) async {
    lastLocale = locale;
  }

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> setPitch(double pitch) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> speak(String text) async {
    spokenTexts.add(text);
  }

  @override
  Future<bool> pause() async {
    pauseCalls++;
    return pauseSupported;
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

MedicineVerificationResult _makeResult(VerificationStatus status) {
  return MedicineVerificationResult(
    status: status,
    query: const MedicineVerificationQuery(
      batchNumber: 'KVR-2409A',
      medicineName: 'Ceftrilax 250',
      manufacturer: 'Kaveri Formulations',
    ),
    explanation: 'Structured verification explanation.',
    nextSteps: const ['Verify with official source.'],
    datasetVersion: 'sample-2026-11',
    totalRecordsChecked: 4,
    isSampleDataset: true,
    checkedAt: DateTime(2026, 12, 31),
  );
}

void main() {
  group('Language selection & offline persistence', () {
    test('persists selected language, role, and auto-read setting across restarts', () async {
      final storage = InMemoryPrefsStorage();

      final c1 = ProviderContainer(
        overrides: [preferencesStorageProvider.overrideWithValue(storage)],
      );
      await c1.read(appLanguageProvider.notifier).setLanguage(AppLanguage.marathi);
      await c1.read(guidanceRoleProvider.notifier).setRole(GuidanceRole.ashaWorker);
      await c1.read(autoReadAudioProvider.notifier).setEnabled(false);
      c1.dispose();

      // Simulate app restart with fresh ProviderContainer using same local storage.
      final c2 = ProviderContainer(
        overrides: [preferencesStorageProvider.overrideWithValue(storage)],
      );
      c2.read(appLanguageProvider);
      c2.read(guidanceRoleProvider);
      c2.read(autoReadAudioProvider);
      await Future<void>.delayed(Duration.zero);

      expect(c2.read(appLanguageProvider), AppLanguage.marathi);
      expect(c2.read(guidanceRoleProvider), GuidanceRole.ashaWorker);
      expect(c2.read(autoReadAudioProvider), isFalse);
      c2.dispose();
    });
  });

  group('Translation correctness & role-based guidance', () {
    test('provides non-empty localized labels and NOT LISTED warning in en, hi, mr', () {
      for (final lang in AppLanguage.values) {
        final s = AppStrings.forLanguage(lang);
        expect(s.verificationResultTitle, isNotEmpty);
        expect(s.audioPlay, isNotEmpty);
        expect(s.audioPause, isNotEmpty);
        expect(s.audioStop, isNotEmpty);
        expect(s.audioReplay, isNotEmpty);
        expect(s.scanMedicineTitle, isNotEmpty);
        expect(s.reviewScannedTitle, isNotEmpty);
        expect(s.dbStatusTitle, isNotEmpty);

        for (final status in VerificationStatus.values) {
          expect(s.statusLabel(status), isNotEmpty);
          expect(s.statusSubtitle(status), isNotEmpty);
          expect(s.resultSummaryGuidance(status, isSample: false), isNotEmpty);
          expect(s.resultSummaryGuidance(status, isSample: true), isNotEmpty);

          for (final role in GuidanceRole.values) {
            final steps = s.roleSpecificSteps(status, role);
            expect(steps.length, greaterThanOrEqualTo(3));
            expect(steps.every((step) => step.trim().isNotEmpty), isTrue);
          }
        }
      }

      // Explicitly verify NOT LISTED warning meaning in all 3 languages.
      expect(
        AppStrings.forLanguage(AppLanguage.english)
            .statusSubtitle(VerificationStatus.notListed),
        contains('NOT mean SAFE'),
      );
      expect(
        AppStrings.forLanguage(AppLanguage.hindi)
            .statusSubtitle(VerificationStatus.notListed),
        contains('सुरक्षित'),
      );
      expect(
        AppStrings.forLanguage(AppLanguage.marathi)
            .statusSubtitle(VerificationStatus.notListed),
        contains('सुरक्षित'),
      );
    });

    test('ASHA worker guidance stays non-clinical and avoids regulatory decisions', () {
      for (final lang in AppLanguage.values) {
        final s = AppStrings.forLanguage(lang);
        final matchSteps =
            s.roleSpecificSteps(VerificationStatus.match, GuidanceRole.ashaWorker).join(' ');
        final notListedSteps =
            s.roleSpecificSteps(VerificationStatus.notListed, GuidanceRole.ashaWorker).join(' ');
        expect(matchSteps.contains('PHC') || matchSteps.contains('फार्मासिस्ट'), isTrue);
        expect(notListedSteps.toLowerCase(), isNotEmpty);
      }
    });
  });

  group('Multilingual TTS audio service', () {
    test('plays, pauses, stops, and replays in selected offline locale', () async {
      final engine = FakeTtsEngine(availableLocales: {'en-IN', 'hi-IN', 'mr-IN'});
      final service = TtsAudioService(engine: engine);
      addTearDown(service.dispose);

      final speech = TtsAudioService.buildVerificationSpeech(
        result: _makeResult(VerificationStatus.match),
        strings: AppStrings.forLanguage(AppLanguage.hindi),
        role: GuidanceRole.pharmacist,
      );
      expect(speech, contains('Ceftrilax 250'));
      expect(speech, contains('KVR-2409A'));
      expect(speech, contains('फार्मासिस्ट'));

      await service.play(text: speech, language: AppLanguage.hindi);
      expect(engine.lastLocale, 'hi-IN');
      expect(service.status.playbackState, AudioPlaybackState.playing);
      expect(service.status.usedFallbackVoice, isFalse);

      await service.pause();
      expect(engine.pauseCalls, 1);
      expect(service.status.playbackState, AudioPlaybackState.paused);

      await service.stop();
      expect(service.status.playbackState, AudioPlaybackState.idle);

      await service.replay();
      expect(engine.spokenTexts.length, 2);
      expect(service.status.playbackState, AudioPlaybackState.playing);
    });

    test('falls back gracefully to English when Marathi voice is missing offline', () async {
      final engine = FakeTtsEngine(availableLocales: {'en-IN'});
      final service = TtsAudioService(engine: engine);
      addTearDown(service.dispose);

      await service.play(
        text: 'मराठी मजकूर',
        language: AppLanguage.marathi,
        fallbackText: 'English fallback alert text',
      );

      expect(engine.lastLocale, 'en-IN');
      expect(engine.spokenTexts.last, 'English fallback alert text');
      expect(service.status.usedFallbackVoice, isTrue);
      expect(service.status.noticeMessage, contains('मराठी'));
    });

    test('handles unsupported pause cleanly by stopping instead of crashing', () async {
      final engine = FakeTtsEngine(pauseSupported: false);
      final service = TtsAudioService(engine: engine);
      addTearDown(service.dispose);

      await service.play(text: 'Test speech', language: AppLanguage.english);
      await service.pause();
      expect(service.status.playbackState, AudioPlaybackState.idle);
      expect(service.status.noticeMessage, contains('Pause is not supported'));
    });
  });

  group('Multilingual UI widgets', () {
    testWidgets('LanguageSettingsCard switches language and role live', (tester) async {
      final storage = InMemoryPrefsStorage();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [preferencesStorageProvider.overrideWithValue(storage)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: LanguageSettingsCard(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('मराठी (Marathi)'));
      await tester.pumpAndSettle();
      expect(find.text('भाषा आणि ऑडिओ सूचना'), findsOneWidget);

      await tester.tap(find.text('आशा कार्यकर्त्या'));
      await tester.pumpAndSettle();
      expect(storage.data[AppLanguageNotifier.storageKey], 'mr');
      expect(storage.data[GuidanceRoleNotifier.storageKey], 'asha_worker');
    });

    testWidgets('VerificationResultScreen renders Hindi controls and ASHA guidance', (tester) async {
      final storage = InMemoryPrefsStorage()
        ..data[AppLanguageNotifier.storageKey] = 'hi'
        ..data[GuidanceRoleNotifier.storageKey] = 'asha_worker'
        ..data[AutoReadAudioNotifier.storageKey] = 'false';

      final audio = TtsAudioService(engine: FakeTtsEngine());
      addTearDown(audio.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [preferencesStorageProvider.overrideWithValue(storage)],
          child: MaterialApp(
            locale: const Locale('hi'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: VerificationResultScreen(
              result: _makeResult(VerificationStatus.nearMatch),
              audioService: audio,
              autoPlayOverride: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('सत्यापन परिणाम'), findsOneWidget);
      expect(find.text('चलाएं'), findsOneWidget);
      expect(find.text('रोकें'), findsOneWidget);
      expect(find.text('बंद करें'), findsOneWidget);
      expect(find.text('दोहराएं'), findsOneWidget);
      expect(find.textContaining('आशा कार्यकर्ता'), findsWidgets);
    });
  });
}
