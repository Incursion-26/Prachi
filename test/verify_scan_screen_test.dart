import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/ocr/domain/ocr_scan_result.dart';
import 'package:medicine_verification_system/features/ocr/presentation/verify_scan_screen.dart';

void main() {
  OcrExtractedData sampleExtracted() {
    return OcrExtractedData(
      medicineName: const ExtractedField<String>(
        value: 'Ceftrilax 250',
        confidence: 0.91,
      ),
      batchNumber: const ExtractedField<String>(
        value: 'KVR-24O9A',
        confidence: 0.44,
        reason: 'Low OCR sharpness on batch code — verify every character',
      ),
      mfgDate: ExtractedField<OcrDateValue>(
        value: OcrDateValue(
          date: DateTime(2025, 4, 1),
          displayText: '04/2025',
          hasDay: false,
        ),
        confidence: 0.85,
      ),
      expDate: ExtractedField<OcrDateValue>.missing(
        'Expiry date not detected — enter manually',
      ),
      manufacturer: const ExtractedField<String>(
        value: 'Kaveri Formulations',
        confidence: 0.82,
      ),
      rawText: 'Ceftrilax 250\nB.No: KVR-24O9A\nMFG: 04/2025',
      warnings: const ['Expiry date could not be read reliably. Please enter it manually.'],
      packagingFormat: MedicinePackagingFormat.strip,
      processingMs: 640,
    );
  }

  Future<VerifiedMedicineScan?> pumpScreen(
    WidgetTester tester,
    OcrExtractedData data,
  ) async {
    VerifiedMedicineScan? returned;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                returned = await Navigator.of(context).push<VerifiedMedicineScan>(
                  MaterialPageRoute(
                    builder: (_) => VerifyScanScreen(extractedData: data),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return returned;
  }

  testWidgets('displays all 5 fields with confidence badges and warnings', (tester) async {
    await pumpScreen(tester, sampleExtracted());

    expect(find.text('Medicine name'), findsOneWidget);
    expect(find.text('Batch number *'), findsOneWidget);
    expect(find.text('Manufacturing date (MFG)'), findsOneWidget);
    expect(find.text('Expiry date (EXP)'), findsOneWidget);
    expect(find.text('Manufacturer'), findsOneWidget);

    expect(find.text('Low — Verify (44%)'), findsOneWidget);
    expect(find.text('Manual entry'), findsOneWidget);
    expect(find.text('High (91%)'), findsOneWidget);
    expect(find.textContaining('2 fields need manual review'), findsOneWidget);

    // Expand raw OCR text inspector.
    await tester.ensureVisible(find.text('View raw OCR text'));
    await tester.tap(find.text('View raw OCR text'));
    await tester.pumpAndSettle();
    expect(find.textContaining('B.No: KVR-24O9A'), findsOneWidget);
  });

  testWidgets('allows editing low-confidence fields and submits corrected scan', (tester) async {
    VerifiedMedicineScan? returned;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                returned = await Navigator.of(context).push<VerifiedMedicineScan>(
                  MaterialPageRoute(
                    builder: (_) => VerifyScanScreen(extractedData: sampleExtracted()),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Fix batch OCR typo KVR-24O9A -> KVR-2409A and fill missing EXP date.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'kvr-2409a');
    await tester.enterText(fields.at(3), '05/2027');

    await tester.tap(find.text('Verify medicine'));
    await tester.pumpAndSettle();

    expect(returned, isNotNull);
    expect(returned!.batchNumber, 'KVR-2409A');
    expect(returned!.expDateText, '05/2027');
    expect(returned!.expDate, DateTime(2027, 5, 31));
    expect(returned!.medicineName, 'Ceftrilax 250');
    expect(returned!.manufacturer, 'Kaveri Formulations');
  });

  testWidgets('blocks submission when batch number is blank', (tester) async {
    await pumpScreen(tester, sampleExtracted());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '');
    await tester.tap(find.text('Verify medicine'));
    await tester.pumpAndSettle();

    expect(
      find.text('Batch number is required for verification.'),
      findsOneWidget,
    );
  });

  testWidgets('rescan closes screen cleanly returning null', (tester) async {
    VerifiedMedicineScan? returned = const VerifiedMedicineScan(
      medicineName: 'Placeholder',
      batchNumber: 'TEMP',
      mfgDateText: '',
      expDateText: '',
      manufacturer: '',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                returned = await Navigator.of(context).push<VerifiedMedicineScan>(
                  MaterialPageRoute(
                    builder: (_) => VerifyScanScreen(extractedData: sampleExtracted()),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rescan'));
    await tester.pumpAndSettle();

    expect(returned, isNull);
  });
}
