import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/audio/tts_audio_service.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/verification/domain/batch_verification_engine.dart';
import 'package:medicine_verification_system/features/verification/domain/verification_models.dart';
import 'package:medicine_verification_system/features/verification/presentation/verification_result_screen.dart';

class _NoopTtsEngine implements TtsEngine {
  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required VoidCallback onCancel,
    required void Function(String message) onError,
  }) async {}

  @override
  Future<bool> isLanguageAvailable(String locale) async => true;

  @override
  Future<bool> pause() async => true;

  @override
  Future<void> setLanguage(String locale) async {}

  @override
  Future<void> setPitch(double pitch) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}
}

void main() {
  const engine = BatchVerificationEngine();
  final sampleRecords = [
    const MedicineAlertRecord(
      alertKey: 'SAMPLE|KVR-2409A',
      medicineName: 'Ceftrilax 250',
      manufacturer: 'Kaveri Formulations Pvt. Ltd.',
      batchNumber: 'KVR-2409A',
      expiryDate: '05/2027',
      alertType: 'NSQ (Sample)',
      alertDate: '2026-11',
      sourceDocument: 'MediGuard sample dataset (NOT official CDSCO)',
      additionalInfo: 'Assay failure (sample fixture).',
      allergyFlag: 'Cephalosporin',
      datasetVersion: 'sample-2026-11',
      isSampleData: true,
    ),
  ];

  Future<void> pumpResult(
    WidgetTester tester,
    MedicineVerificationResult result,
  ) async {
    final audio = TtsAudioService(engine: _NoopTtsEngine());
    addTearDown(audio.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VerificationResultScreen(
            result: result,
            audioService: audio,
            autoPlayOverride: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renders MATCH result with full matching breakdown, audio controls, and source', (tester) async {
    final result = engine.verify(
      query: const MedicineVerificationQuery(
        batchNumber: 'KVR-2409A',
        medicineName: 'Ceftrilax 250',
        manufacturer: 'Kaveri Formulations Pvt. Ltd.',
        expiryDateText: '05/2027',
      ),
      records: sampleRecords,
      datasetVersion: 'sample-2026-11',
      isSampleDataset: true,
    );

    await pumpResult(tester, result);

    expect(find.text('MATCH'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(find.text('Stop'), findsOneWidget);
    expect(find.text('Replay'), findsOneWidget);
    expect(find.text('Matching information'), findsOneWidget);
    expect(find.text('Alert record source'), findsOneWidget);
    expect(find.text('What this result means'), findsOneWidget);
    expect(find.text('Role-based guidance'), findsOneWidget);
    expect(find.textContaining('NOT official CDSCO data'), findsWidgets);
    expect(find.text('Cephalosporin'), findsOneWidget);
  });

  testWidgets('renders NEAR MATCH instructing pharmacist/official verification', (tester) async {
    final result = engine.verify(
      query: const MedicineVerificationQuery(
        batchNumber: 'KVR-2409B',
        medicineName: 'Ceftrilax 250',
        manufacturer: 'Kaveri Formulations Pvt. Ltd.',
      ),
      records: sampleRecords,
      datasetVersion: 'sample-2026-11',
      isSampleDataset: true,
    );

    await pumpResult(tester, result);

    expect(find.text('NEAR MATCH'), findsOneWidget);
    expect(find.text('Partial / fuzzy match'), findsOneWidget);
    expect(find.textContaining('pharmacist'), findsWidgets);
  });

  testWidgets('renders NOT LISTED clearly stating it does NOT mean SAFE or APPROVED', (tester) async {
    final result = engine.verify(
      query: const MedicineVerificationQuery(
        batchNumber: 'XYZ-0001',
        medicineName: 'Unknown Med',
      ),
      records: sampleRecords,
      datasetVersion: 'sample-2026-11',
      isSampleDataset: true,
    );

    await pumpResult(tester, result);

    expect(find.text('NOT LISTED'), findsOneWidget);
    expect(
      find.textContaining('NOT LISTED does NOT mean SAFE or APPROVED'),
      findsWidgets,
    );
    expect(find.textContaining('official CDSCO'), findsWidgets);
  });
}
