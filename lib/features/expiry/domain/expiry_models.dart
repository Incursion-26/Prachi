import '../../../l10n/generated/app_localizations.dart';

/// Expiry classification for saved inventory medicines.
///
/// IMPORTANT: [safeDateRange] ONLY indicates that the printed expiry date is
/// more than 30 days in the future — it NEVER guarantees a medicine is safe,
/// genuine, or approved.
enum ExpiryStatus {
  expired,
  expiringSoon,
  safeDateRange,
  unknown,
}

/// Filter tabs shown on the Medicine Inventory & Expiry dashboard.
enum InventoryExpiryFilter {
  all,
  expiringSoon,
  expired,
  unknown,
}

/// Smart reminder schedule milestones required by MediGuard.
enum ExpiryReminderType {
  thirtyDaysBefore(daysBefore: 30, idSlot: 1, key: '30_days'),
  sevenDaysBefore(daysBefore: 7, idSlot: 2, key: '7_days'),
  onExpiryDate(daysBefore: 0, idSlot: 3, key: 'expiry_day');

  const ExpiryReminderType({
    required this.daysBefore,
    required this.idSlot,
    required this.key,
  });

  final int daysBefore;
  final int idSlot;
  final String key;

  /// Deterministic notification ID scoped to `(medicineId, reminderType)`.
  /// Guarantees zero duplicate notifications for the same medicine milestone.
  int notificationIdFor(int medicineId) => medicineId * 10 + idSlot;
}

/// Concrete reminder payload computed for local scheduling and audit logging.
class ScheduledExpiryReminder {
  const ScheduledExpiryReminder({
    required this.notificationId,
    required this.medicineId,
    required this.type,
    required this.scheduledAt,
    required this.title,
    required this.body,
    required this.localeCode,
  });

  final int notificationId;
  final int medicineId;
  final ExpiryReminderType type;
  final DateTime scheduledAt;
  final String title;
  final String body;
  final String localeCode;
}

/// Pure-Dart domain calculator for expiry status, sorting, and reminder times.
class ExpiryCalculator {
  const ExpiryCalculator._();

  static const int expiringSoonThresholdDays = 30;
  static const int defaultReminderHour = 9;
  static const int defaultReminderMinute = 0;

  /// Normalizes a [DateTime] to midnight in local calendar coordinates.
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Formats a [DateTime] cleanly as `YYYY-MM-DD`.
  static String formatIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns whether a parsed expiry date is plausible (sanity guard against
  /// obviously corrupted values like year 1900 or 2200).
  static bool isValidExpiryDate(DateTime? expiryDate) {
    if (expiryDate == null) return false;
    return expiryDate.year >= 2000 && expiryDate.year <= 2100;
  }

  /// Calendar days between [now] and [expiryDate].
  /// Returns `null` when [expiryDate] is missing or invalid.
  /// Negative values indicate the medicine expired that many days ago.
  static int? daysRemaining(DateTime? expiryDate, {DateTime? now}) {
    if (!isValidExpiryDate(expiryDate)) return null;
    final ref = dateOnly(now ?? DateTime.now());
    final exp = dateOnly(expiryDate!);
    return exp.difference(ref).inDays;
  }

  /// Classifies a medicine into [ExpiryStatus].
  static ExpiryStatus calculateStatus(DateTime? expiryDate, {DateTime? now}) {
    final days = daysRemaining(expiryDate, now: now);
    if (days == null) return ExpiryStatus.unknown;
    if (days < 0) return ExpiryStatus.expired;
    if (days <= expiringSoonThresholdDays) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.safeDateRange;
  }

  /// All 3 deterministic notification IDs reserved for [medicineId].
  static List<int> allNotificationIdsFor(int medicineId) =>
      ExpiryReminderType.values
          .map((t) => t.notificationIdFor(medicineId))
          .toList(growable: false);

  /// Builds valid upcoming local reminders (30 days before, 7 days before, and
  /// on the expiry date at 09:00 local time) using localized [l10n] text.
  ///
  /// Rules:
  /// - Returns empty list when [expiryDate] is missing or invalid.
  /// - Returns empty list when medicine is already expired (before today).
  /// - Skips any reminder milestone whose scheduled time is already in the past.
  ///   (Special case: if the medicine expires *today* and it is already after
  ///   09:00, skips it rather than firing an overdue immediate alarm repeatedly.)
  static List<ScheduledExpiryReminder> buildRemindersForMedicine({
    required int medicineId,
    required String medicineName,
    required String batchNumber,
    required DateTime? expiryDate,
    required AppLocalizations l10n,
    required String localeCode,
    DateTime? now,
    int reminderHour = defaultReminderHour,
    int reminderMinute = defaultReminderMinute,
  }) {
    if (!isValidExpiryDate(expiryDate)) return const [];

    final current = now ?? DateTime.now();
    final today = dateOnly(current);
    final expDay = dateOnly(expiryDate!);

    // Already expired before today -> do not schedule reminders.
    if (expDay.isBefore(today)) return const [];

    final cleanName = medicineName.trim().isEmpty ? batchNumber : medicineName.trim();
    final cleanBatch = batchNumber.trim().toUpperCase();
    final dateLabel = formatIsoDate(expDay);

    final reminders = <ScheduledExpiryReminder>[];

    for (final type in ExpiryReminderType.values) {
      final targetDay = expDay.subtract(Duration(days: type.daysBefore));
      final scheduledAt = DateTime(
        targetDay.year,
        targetDay.month,
        targetDay.day,
        reminderHour,
        reminderMinute,
      );

      // Skip reminder milestones already in the past.
      if (!scheduledAt.isAfter(current)) continue;

      final (title, body) = switch (type) {
        ExpiryReminderType.thirtyDaysBefore => (
            l10n.expiryNotifTitle30(cleanName),
            l10n.expiryNotifBody30(cleanBatch, dateLabel),
          ),
        ExpiryReminderType.sevenDaysBefore => (
            l10n.expiryNotifTitle7(cleanName),
            l10n.expiryNotifBody7(cleanBatch, dateLabel),
          ),
        ExpiryReminderType.onExpiryDate => (
            l10n.expiryNotifTitle0(cleanName),
            l10n.expiryNotifBody0(cleanBatch, dateLabel),
          ),
      };

      reminders.add(
        ScheduledExpiryReminder(
          notificationId: type.notificationIdFor(medicineId),
          medicineId: medicineId,
          type: type,
          scheduledAt: scheduledAt,
          title: title,
          body: body,
          localeCode: localeCode,
        ),
      );
    }

    return reminders;
  }

  /// Comparator ordering medicines by urgency:
  /// 1. Expired (most recently or long overdue sorted by earliest expiry date)
  /// 2. Expiring soon (ascending days left)
  /// 3. Safe date range (> 30 days left, earliest expiry first)
  /// 4. Unknown / missing expiry date (placed last)
  static int compareByExpiry(DateTime? a, DateTime? b, {DateTime? now}) {
    final aValid = isValidExpiryDate(a);
    final bValid = isValidExpiryDate(b);
    if (!aValid && !bValid) return 0;
    if (!aValid) return 1;
    if (!bValid) return -1;
    return dateOnly(a!).compareTo(dateOnly(b!));
  }
}
