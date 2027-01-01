import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medicine_verification_system/core/localization/app_language.dart';
import 'package:medicine_verification_system/core/localization/l10n_extensions.dart';
import 'package:medicine_verification_system/core/theme/app_theme.dart';
import 'package:medicine_verification_system/features/auth/data/app_database.dart';
import 'package:medicine_verification_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:medicine_verification_system/features/expiry/data/expiry_notification_service.dart';
import 'package:medicine_verification_system/features/expiry/domain/expiry_models.dart';
import 'package:medicine_verification_system/features/expiry/presentation/inventory_medicine_form_screen.dart';
import 'package:medicine_verification_system/features/expiry/presentation/medicine_inventory_screen.dart';
import 'package:medicine_verification_system/features/ocr/domain/ocr_scan_result.dart';

class _FakeNotificationClient implements LocalNotificationClient {
  bool initialized = false;
  bool permissionsRequested = false;
  bool enabled = true;
  final Map<int, ScheduledExpiryReminder> scheduled = {};
  final List<int> cancelledIds = [];

  @override
  Future<void> initialize() async {
    initialized = true;
  }

  @override
  Future<bool> requestPermissions() async {
    permissionsRequested = true;
    return enabled;
  }

  @override
  Future<bool> areNotificationsEnabled() async => enabled;

  @override
  Future<void> schedule({
    required ScheduledExpiryReminder reminder,
    required String channelName,
    required String channelDescription,
  }) async {
    scheduled[reminder.notificationId] = reminder;
  }

  @override
  Future<void> cancel(int notificationId) async {
    cancelledIds.add(notificationId);
    scheduled.remove(notificationId);
  }
}

bool _hasDevanagari(String text) => RegExp(r'[\u0900-\u097F]').hasMatch(text);

void main() {
  late AppLocalizations en;
  late AppLocalizations hi;
  late AppLocalizations mr;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
    hi = await AppLocalizations.delegate.load(const Locale('hi'));
    mr = await AppLocalizations.delegate.load(const Locale('mr'));
  });

  group('ExpiryCalculator domain rules', () {
    final now = DateTime(2027, 1, 10, 8, 0);

    test('schedules 30-day, 7-day, and expiry-day reminders for future expiry', () {
      final exp = DateTime(2027, 3, 15);
      final reminders = ExpiryCalculator.buildRemindersForMedicine(
        medicineId: 5,
        medicineName: 'Amoxicillin 500mg',
        batchNumber: 'amx-2701',
        expiryDate: exp,
        l10n: en,
        localeCode: 'en',
        now: now,
      );

      expect(reminders.length, 3);
      expect(reminders[0].type, ExpiryReminderType.thirtyDaysBefore);
      expect(reminders[0].scheduledAt, DateTime(2027, 2, 13, 9, 0));
      expect(reminders[0].title, contains('Amoxicillin 500mg'));
      expect(reminders[0].body, contains('AMX-2701'));

      expect(reminders[1].type, ExpiryReminderType.sevenDaysBefore);
      expect(reminders[1].scheduledAt, DateTime(2027, 3, 8, 9, 0));

      expect(reminders[2].type, ExpiryReminderType.onExpiryDate);
      expect(reminders[2].scheduledAt, DateTime(2027, 3, 15, 9, 0));

      // Deterministic IDs prevent collisions.
      expect(reminders.map((r) => r.notificationId).toSet().length, 3);
      expect(reminders[0].notificationId, 51);
      expect(reminders[1].notificationId, 52);
      expect(reminders[2].notificationId, 53);
    });

    test('skips 30-day reminder when only 20 days remain (keeps 7d and expiry day)', () {
      final exp = DateTime(2027, 1, 30);
      final reminders = ExpiryCalculator.buildRemindersForMedicine(
        medicineId: 2,
        medicineName: 'Cetirizine 10mg',
        batchNumber: 'CET02',
        expiryDate: exp,
        l10n: en,
        localeCode: 'en',
        now: now,
      );

      expect(
        reminders.map((r) => r.type).toList(),
        [ExpiryReminderType.sevenDaysBefore, ExpiryReminderType.onExpiryDate],
      );
      expect(reminders[0].scheduledAt, DateTime(2027, 1, 23, 9, 0));
      expect(reminders[1].scheduledAt, DateTime(2027, 1, 30, 9, 0));
    });

    test('schedules only expiry-day reminder when expiring today before 09:00', () {
      final reminders = ExpiryCalculator.buildRemindersForMedicine(
        medicineId: 3,
        medicineName: 'TodayMed',
        batchNumber: 'TOD01',
        expiryDate: DateTime(2027, 1, 10),
        l10n: en,
        localeCode: 'en',
        now: DateTime(2027, 1, 10, 8, 0),
      );
      expect(reminders.length, 1);
      expect(reminders.first.type, ExpiryReminderType.onExpiryDate);
    });

    test('returns empty reminders for already expired, missing, or invalid dates', () {
      expect(
        ExpiryCalculator.buildRemindersForMedicine(
          medicineId: 1,
          medicineName: 'OldMed',
          batchNumber: 'OLD1',
          expiryDate: DateTime(2027, 1, 9),
          l10n: en,
          localeCode: 'en',
          now: now,
        ),
        isEmpty,
      );
      expect(
        ExpiryCalculator.buildRemindersForMedicine(
          medicineId: 1,
          medicineName: 'NoExpMed',
          batchNumber: 'NOEXP',
          expiryDate: null,
          l10n: en,
          localeCode: 'en',
          now: now,
        ),
        isEmpty,
      );
      expect(
        ExpiryCalculator.buildRemindersForMedicine(
          medicineId: 1,
          medicineName: 'BadYearMed',
          batchNumber: 'BAD1',
          expiryDate: DateTime(1900, 1, 1),
          l10n: en,
          localeCode: 'en',
          now: now,
        ),
        isEmpty,
      );
    });

    test('classifies status accurately and avoids calling safeDateRange medically safe', () {
      expect(
        ExpiryCalculator.calculateStatus(DateTime(2027, 1, 9), now: now),
        ExpiryStatus.expired,
      );
      expect(
        ExpiryCalculator.calculateStatus(DateTime(2027, 1, 10), now: now),
        ExpiryStatus.expiringSoon,
      );
      expect(
        ExpiryCalculator.calculateStatus(DateTime(2027, 2, 9), now: now),
        ExpiryStatus.expiringSoon,
      );
      expect(
        ExpiryCalculator.calculateStatus(DateTime(2027, 2, 10), now: now),
        ExpiryStatus.safeDateRange,
      );
      expect(
        ExpiryCalculator.calculateStatus(null, now: now),
        ExpiryStatus.unknown,
      );
      expect(
        en.expiryStatusSafeRange.toLowerCase(),
        isNot(contains('safe')),
      );
      expect(en.expirySafetyDisclaimer.toLowerCase(), contains('not guarantee'));
    });

    test('generates localized EN, HI, and MR notification messages', () {
      final exp = DateTime(2027, 3, 15);
      final hiRem = ExpiryCalculator.buildRemindersForMedicine(
        medicineId: 7,
        medicineName: 'Paracetamol',
        batchNumber: 'PCM7',
        expiryDate: exp,
        l10n: hi,
        localeCode: 'hi',
        now: now,
      );
      final mrRem = ExpiryCalculator.buildRemindersForMedicine(
        medicineId: 7,
        medicineName: 'Paracetamol',
        batchNumber: 'PCM7',
        expiryDate: exp,
        l10n: mr,
        localeCode: 'mr',
        now: now,
      );

      expect(_hasDevanagari(hiRem.first.title), isTrue);
      expect(_hasDevanagari(hiRem.first.body), isTrue);
      expect(_hasDevanagari(mrRem.first.title), isTrue);
      expect(_hasDevanagari(mrRem.first.body), isTrue);
      expect(mrRem.first.body, isNot(hiRem.first.body));
      expect(mr.expiryStatusExpired, isNot(hi.expiryStatusExpired));
    });
  });

  group('SQLite persistence & ExpiryNotificationManager', () {
    late AppDatabase db;
    late _FakeNotificationClient client;
    late ExpiryNotificationManager manager;
    final now = DateTime(2027, 1, 10, 8, 0);

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      client = _FakeNotificationClient();
      manager = ExpiryNotificationManager(database: db, client: client);
    });

    tearDown(() async {
      await db.close();
    });

    test('persists full medicine metadata including nullable expiry date', () async {
      final idWithExp = await db.insertPurchase(
        batchNumber: 'INV-001',
        medicineName: 'Pantoprazole 40mg',
        manufacturer: 'Alpha Pharma',
        supplier: 'City Distributor',
        quantity: 12,
        mfgDate: DateTime(2026, 6, 1),
        expiryDate: DateTime(2027, 5, 31),
        alertStatus: 'NONE',
        notes: 'Shelf B',
      );
      final idNoExp = await db.insertPurchase(
        batchNumber: 'INV-002',
        medicineName: 'Mystery Syrup',
        manufacturer: 'Beta Labs',
        supplier: '',
        quantity: 1,
        expiryDate: null,
        alertStatus: 'NONE',
      );

      final item1 = await db.getPurchaseById(idWithExp);
      final item2 = await db.getPurchaseById(idNoExp);

      expect(item1, isNotNull);
      expect(item1!.manufacturer, 'Alpha Pharma');
      expect(item1.mfgDate, DateTime(2026, 6, 1));
      expect(item1.expiryDate, DateTime(2027, 5, 31));
      expect(item1.supplier, 'City Distributor');
      expect(item1.notes, 'Shelf B');

      expect(item2, isNotNull);
      expect(item2!.expiryDate, isNull);
    });

    test('prevents duplicate notifications, recalculates on edit, and cancels on delete', () async {
      final id = await db.insertPurchase(
        batchNumber: 'DUP-01',
        medicineName: 'TestTab',
        expiryDate: DateTime(2027, 3, 20),
        alertStatus: 'NONE',
      );
      final item = (await db.getPurchaseById(id))!;

      // First schedule -> 3 reminders.
      final firstCount = await manager.syncMedicineNotifications(
        item: item,
        l10n: en,
        localeCode: 'en',
        now: now,
      );
      expect(firstCount, 3);
      expect(client.scheduled.length, 3);
      expect((await db.getAllExpiryNotificationLogs()).length, 3);

      // Re-syncing the same medicine must NOT create duplicate notifications.
      final secondCount = await manager.syncMedicineNotifications(
        item: item,
        l10n: en,
        localeCode: 'en',
        now: now,
      );
      expect(secondCount, 3);
      expect(client.scheduled.length, 3);
      expect((await db.getAllExpiryNotificationLogs()).length, 3);

      // Editing expiry date to 15 days away recalculates -> only 7d + expiry day remain.
      await db.updatePurchase(
        id: id,
        batchNumber: item.batchNumber,
        medicineName: item.medicineName,
        supplier: item.supplier,
        quantity: item.quantity,
        expiryDate: DateTime(2027, 1, 25),
        alertStatus: item.alertStatus,
      );
      final edited = (await db.getPurchaseById(id))!;
      final editedCount = await manager.syncMedicineNotifications(
        item: edited,
        l10n: en,
        localeCode: 'en',
        now: now,
      );
      expect(editedCount, 2);
      expect(client.scheduled.length, 2);
      expect(
        client.scheduled.values.map((r) => r.scheduledAt).toList(),
        [DateTime(2027, 1, 18, 9, 0), DateTime(2027, 1, 25, 9, 0)],
      );

      // Editing expiry date to null clears all pending notifications.
      await db.updatePurchase(
        id: id,
        batchNumber: item.batchNumber,
        medicineName: item.medicineName,
        supplier: item.supplier,
        quantity: item.quantity,
        expiryDate: null,
        alertStatus: item.alertStatus,
      );
      final cleared = (await db.getPurchaseById(id))!;
      final clearedCount = await manager.syncMedicineNotifications(
        item: cleared,
        l10n: en,
        localeCode: 'en',
        now: now,
      );
      expect(clearedCount, 0);
      expect(client.scheduled, isEmpty);
      expect(await db.getAllExpiryNotificationLogs(), isEmpty);

      // Delete cancels pending notifications and removes SQLite row.
      await manager.cancelMedicineNotifications(id);
      await db.deletePurchase(id);
      expect(await db.getPurchaseById(id), isNull);
    });
  });

  group('MedicineInventoryScreen & OCR pre-fill widgets', () {
    testWidgets('renders expiry categories without overflow on narrow phone and supports filters', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeClient = _FakeNotificationClient();
      addTearDown(db.close);

      final today = ExpiryCalculator.dateOnly(DateTime.now());
      await db.insertPurchase(
        batchNumber: 'EXP1',
        medicineName: 'ExpiredMed',
        expiryDate: today.subtract(const Duration(days: 5)),
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'SOON1',
        medicineName: 'SoonMed',
        expiryDate: today.add(const Duration(days: 10)),
        alertStatus: 'NONE',
      );
      await db.insertPurchase(
        batchNumber: 'UNK1',
        medicineName: 'UnknownExpMed',
        expiryDate: null,
        alertStatus: 'NONE',
      );

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            localNotificationClientProvider.overrideWithValue(fakeClient),
            appLanguageProvider.overrideWith(
              () => AppLanguageNotifier(AppLanguage.english),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const MedicineInventoryScreen(isCustomer: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ExpiredMed'), findsOneWidget);
      expect(find.text('SoonMed'), findsOneWidget);
      expect(find.text('UnknownExpMed'), findsOneWidget);
      expect(find.textContaining('does NOT guarantee'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap "Expired" count card filter.
      await tester.tap(find.text('Expired').first);
      await tester.pumpAndSettle();
      expect(find.text('ExpiredMed'), findsOneWidget);
      expect(find.text('SoonMed'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('InventoryMedicineFormScreen pre-fills OCR scan details cleanly in Hindi', (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      final fakeClient = _FakeNotificationClient();
      addTearDown(db.close);

      final scan = VerifiedMedicineScan(
        medicineName: 'Cefixime 200',
        batchNumber: 'CFX-2027',
        manufacturer: 'Delta Pharma',
        mfgDateText: '06/2026',
        expDateText: '12/2027',
        mfgDate: DateTime(2026, 6, 1),
        expDate: DateTime(2027, 12, 31),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            localNotificationClientProvider.overrideWithValue(fakeClient),
            appLanguageProvider.overrideWith(
              () => AppLanguageNotifier(AppLanguage.hindi),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('hi'),
            theme: AppTheme.lightTheme,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InventoryMedicineFormScreen(initialScan: scan),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(hi.expiryOcrPrefillBanner), findsOneWidget);
      expect(find.text('Cefixime 200'), findsOneWidget);
      expect(find.text('CFX-2027'), findsOneWidget);
      expect(find.text('Delta Pharma'), findsOneWidget);
      expect(find.text('2026-06-01'), findsOneWidget);
      expect(find.text('2027-12-31'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
