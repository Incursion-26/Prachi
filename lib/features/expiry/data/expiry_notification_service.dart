import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/localization/l10n_extensions.dart';
import '../../auth/data/app_database.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../domain/expiry_models.dart';

/// Abstraction over platform local notifications so expiry scheduling logic can
/// be unit-tested deterministically without Android device channels.
abstract class LocalNotificationClient {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<bool> areNotificationsEnabled();

  Future<void> schedule({
    required ScheduledExpiryReminder reminder,
    required String channelName,
    required String channelDescription,
  });

  Future<void> cancel(int notificationId);
}

/// Real offline Android/cross-platform implementation powered by
/// `flutter_local_notifications` and `timezone`.
class FlutterLocalNotificationsClient implements LocalNotificationClient {
  FlutterLocalNotificationsClient([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String channelId = 'mediguard_expiry_reminders';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    tz_data.initializeTimeZones();
    // Best-effort local timezone mapping using system offset so offline devices
    // without network time services still schedule at accurate local wall time.
    final nowOffset = DateTime.now().timeZoneOffset;
    tz.Location? matched;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      final candidate = tz.TZDateTime.now(loc);
      if (candidate.timeZoneOffset == nowOffset) {
        matched = loc;
        break;
      }
    }
    if (matched != null) {
      tz.setLocalLocation(matched);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);

    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {
      // Unsupported platform (e.g. headless unit test runner).
    }
  }

  @override
  Future<bool> requestPermissions() async {
    await initialize();
    if (kIsWeb || !Platform.isAndroid) return true;

    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission() ?? true;
      // Optional exact-alarm request (Android 14+); falls back to inexact alarm
      // automatically inside [schedule] if denied.
      await android?.requestExactAlarmsPermission();
      return granted;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    await initialize();
    if (kIsWeb || !Platform.isAndroid) return true;

    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.areNotificationsEnabled() ?? true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> schedule({
    required ScheduledExpiryReminder reminder,
    required String channelName,
    required String channelDescription,
  }) async {
    await initialize();
    if (kIsWeb || !_initialized) return;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: reminder.type == ExpiryReminderType.onExpiryDate
            ? Importance.high
            : Importance.defaultImportance,
        priority: reminder.type == ExpiryReminderType.onExpiryDate
            ? Priority.high
            : Priority.defaultPriority,
        styleInformation: BigTextStyleInformation(reminder.body),
      ),
    );

    final tzDate = tz.TZDateTime.from(reminder.scheduledAt, tz.local);

    try {
      await _plugin.zonedSchedule(
        id: reminder.notificationId,
        title: reminder.title,
        body: reminder.body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'expiry:${reminder.medicineId}:${reminder.type.key}',
      );
    } catch (_) {
      // Android 14+ blocks exact alarms when user hasn't granted
      // SCHEDULE_EXACT_ALARM; fall back gracefully to inexact alarm so offline
      // reminders still fire reliably.
      try {
        await _plugin.zonedSchedule(
          id: reminder.notificationId,
          title: reminder.title,
          body: reminder.body,
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'expiry:${reminder.medicineId}:${reminder.type.key}',
        );
      } catch (_) {}
    }
  }

  @override
  Future<void> cancel(int notificationId) async {
    await initialize();
    if (kIsWeb || !_initialized) return;
    try {
      await _plugin.cancel(id: notificationId);
    } catch (_) {}
  }
}

/// Coordinates deterministic SQLite notification logs and local notification
/// scheduling for saved medicines.
class ExpiryNotificationManager {
  const ExpiryNotificationManager({
    required AppDatabase database,
    required this._client,
  }) : _db = database;

  final AppDatabase _db;
  final LocalNotificationClient _client;

  Future<bool> requestPermissions() => _client.requestPermissions();

  Future<bool> areNotificationsEnabled() => _client.areNotificationsEnabled();

  /// Replaces any previously scheduled notifications for [item] with freshly
  /// calculated reminders (30d, 7d, expiry day). Prevents duplicates using
  /// deterministic notification IDs persisted in `ExpiryNotificationLogs`.
  ///
  /// Returns the count of newly scheduled future reminders.
  Future<int> syncMedicineNotifications({
    required Purchase item,
    required AppLocalizations l10n,
    required String localeCode,
    DateTime? now,
  }) async {
    // Always clear previous slots first so edited expiry dates never leave
    // stale or duplicate notifications behind.
    await cancelMedicineNotifications(item.id);

    final reminders = ExpiryCalculator.buildRemindersForMedicine(
      medicineId: item.id,
      medicineName: item.medicineName,
      batchNumber: item.batchNumber,
      expiryDate: item.expiryDate,
      l10n: l10n,
      localeCode: localeCode,
      now: now,
    );

    if (reminders.isEmpty) return 0;

    final scheduledIds = <int>{};
    var count = 0;

    for (final reminder in reminders) {
      if (!scheduledIds.add(reminder.notificationId)) continue;

      await _client.schedule(
        reminder: reminder,
        channelName: l10n.expiryNotifChannelName,
        channelDescription: l10n.expiryNotifChannelDesc,
      );
      await _db.upsertExpiryNotificationLog(
        notificationId: reminder.notificationId,
        medicineId: reminder.medicineId,
        reminderType: reminder.type.key,
        scheduledFor: reminder.scheduledAt,
        title: reminder.title,
        body: reminder.body,
        localeCode: reminder.localeCode,
      );
      count++;
    }

    return count;
  }

  /// Cancels all 3 reminder slots for [medicineId] and removes SQLite logs.
  Future<void> cancelMedicineNotifications(int medicineId) async {
    for (final id in ExpiryCalculator.allNotificationIdsFor(medicineId)) {
      await _client.cancel(id);
    }
    await _db.deleteNotificationLogsForMedicine(medicineId);
  }

  /// Re-syncs all saved medicines (e.g., on app launch after reboot or when the
  /// user switches between English, Hindi, and Marathi).
  Future<int> rescheduleAll({
    required List<Purchase> items,
    required AppLocalizations l10n,
    required String localeCode,
    DateTime? now,
  }) async {
    await _client.initialize();
    var totalScheduled = 0;
    for (final item in items) {
      totalScheduled += await syncMedicineNotifications(
        item: item,
        l10n: l10n,
        localeCode: localeCode,
        now: now,
      );
    }
    return totalScheduled;
  }

  Future<List<ExpiryNotificationLog>> getAllScheduledLogs() {
    return _db.getAllExpiryNotificationLogs();
  }
}

final localNotificationClientProvider = Provider<LocalNotificationClient>((ref) {
  return FlutterLocalNotificationsClient();
});

final expiryNotificationManagerProvider =
    Provider<ExpiryNotificationManager>((ref) {
  return ExpiryNotificationManager(
    database: ref.watch(appDatabaseProvider),
    client: ref.watch(localNotificationClientProvider),
  );
});

final scheduledExpiryLogsProvider =
    FutureProvider<List<ExpiryNotificationLog>>((ref) {
  return ref.watch(expiryNotificationManagerProvider).getAllScheduledLogs();
});

final notificationsEnabledProvider = FutureProvider<bool>((ref) {
  return ref.watch(expiryNotificationManagerProvider).areNotificationsEnabled();
});
