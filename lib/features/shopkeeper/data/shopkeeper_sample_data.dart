enum BatchMatchStatus {
  match,
  nearMatch,
}

class ShopkeeperBatchAlert {
  const ShopkeeperBatchAlert({
    required this.medicineName,
    required this.batchNumber,
    required this.status,
    required this.unitsLeft,
  });

  final String medicineName;
  final String batchNumber;
  final BatchMatchStatus status;
  final int unitsLeft;
}

class ShopkeeperExpiringItem {
  const ShopkeeperExpiringItem({
    required this.medicineName,
    required this.batchNumber,
    required this.daysLeft,
    required this.units,
    required this.expiryDate,
  });

  final String medicineName;
  final String batchNumber;
  final int daysLeft;
  final int units;
  final DateTime expiryDate;

  String get timeLeftFormatted {
    if (daysLeft <= 0) return 'Expired';
    final weeks = daysLeft ~/ 7;
    final days = daysLeft % 7;
    if (weeks == 0) {
      return '$days ${days == 1 ? 'day' : 'days'} left';
    }
    if (days == 0) {
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} left';
    }
    return '$weeks ${weeks == 1 ? 'week' : 'weeks'} $days ${days == 1 ? 'day' : 'days'} left';
  }
}

class ShopkeeperPortalAlert {
  const ShopkeeperPortalAlert({
    required this.title,
    required this.subtitle,
    required this.tag,
    required this.isUrgent,
  });

  final String title;
  final String subtitle;
  final String tag;
  final bool isUrgent;
}

class GovernmentAlertRow {
  const GovernmentAlertRow({
    required this.medicine,
    required this.batch,
    required this.reason,
    this.allergyFlag = 'None',
    this.bannedInUae = 'Status unknown',
    this.bannedInUsa = 'Status unknown',
  });

  final String medicine;
  final String batch;
  final String reason;
  final String allergyFlag;
  final String bannedInUae;
  final String bannedInUsa;
}

enum BatchCheckVerdict {
  match,
  nearMatch,
  noAlert,
}

class BatchCheckResult {
  const BatchCheckResult({
    required this.queryBatch,
    required this.verdict,
    this.matchedRow,
  });

  final String queryBatch;
  final BatchCheckVerdict verdict;
  final GovernmentAlertRow? matchedRow;
}

class SupplierMedicineRecord {
  const SupplierMedicineRecord({
    required this.medicineName,
    required this.batchNumber,
    required this.quantity,
    required this.purchaseDate,
  });

  final String medicineName;
  final String batchNumber;
  final int quantity;
  final String purchaseDate;
}

class SampleSupplier {
  const SampleSupplier({
    required this.name,
    required this.phone,
    required this.address,
    required this.hasWarning,
    required this.medicines,
  });

  final String name;
  final String phone;
  final String address;
  final bool hasWarning;
  final List<SupplierMedicineRecord> medicines;
}

class ScanReportEntry {
  const ScanReportEntry({
    required this.medicineName,
    required this.batchNumber,
    required this.scanDate,
    required this.alertStatus,
    required this.bannedInUae,
    required this.bannedInUsa,
    required this.allergyWarning,
  });

  final String medicineName;
  final String batchNumber;
  final String scanDate;
  final String alertStatus;
  final String bannedInUae;
  final String bannedInUsa;
  final String allergyWarning;
}

class ShopkeeperSampleData {
  ShopkeeperSampleData._();

  static const String storeName = 'Sai Medical Store (Sample)';
  static const String latestAlertListVersion = '2026-11';
  static const int supplierWarningsCount = 1;

  static const List<ShopkeeperBatchAlert> batchAlerts = [
    ShopkeeperBatchAlert(
      medicineName: 'Ceftrilax 250',
      batchNumber: 'KVR-2409A',
      status: BatchMatchStatus.match,
      unitsLeft: 12,
    ),
    ShopkeeperBatchAlert(
      medicineName: 'Paratab Plus',
      batchNumber: 'VNDOB12',
      status: BatchMatchStatus.nearMatch,
      unitsLeft: 30,
    ),
  ];

  static List<ShopkeeperExpiringItem> get expiringItems {
    final today = DateTime.now();
    final baseDate = DateTime(today.year, today.month, today.day);
    return [
      ShopkeeperExpiringItem(
        medicineName: 'Kavecold Relief',
        batchNumber: 'KVR-882D',
        daysLeft: 6,
        units: 8,
        expiryDate: baseDate.add(const Duration(days: 6)),
      ),
      ShopkeeperExpiringItem(
        medicineName: 'Gastromint Gel',
        batchNumber: 'VND-615G',
        daysLeft: 13,
        units: 15,
        expiryDate: baseDate.add(const Duration(days: 13)),
      ),
      ShopkeeperExpiringItem(
        medicineName: 'Paracetamol 500',
        batchNumber: 'PRC-102B',
        daysLeft: 60,
        units: 40,
        expiryDate: baseDate.add(const Duration(days: 60)),
      ),
      ShopkeeperExpiringItem(
        medicineName: 'Azithromycin 250',
        batchNumber: 'AZM-441C',
        daysLeft: 140,
        units: 24,
        expiryDate: baseDate.add(const Duration(days: 140)),
      ),
      ShopkeeperExpiringItem(
        medicineName: 'Metformin 500',
        batchNumber: 'MET-908A',
        daysLeft: 230,
        units: 60,
        expiryDate: baseDate.add(const Duration(days: 230)),
      ),
    ];
  }

  static List<ShopkeeperExpiringItem> get expiringSoonItems =>
      expiringItems.where((item) => item.daysLeft <= 30).toList();

  static const List<ScanReportEntry> recentScanReports = [
    ScanReportEntry(
      medicineName: 'Ceftrilax 250',
      batchNumber: 'KVR-2409A',
      scanDate: '2026-12-30',
      alertStatus: 'Match',
      bannedInUae: 'Unknown',
      bannedInUsa: 'Unknown',
      allergyWarning: 'Cephalosporin',
    ),
    ScanReportEntry(
      medicineName: 'Paratab Plus',
      batchNumber: 'VNDOB12',
      scanDate: '2026-12-29',
      alertStatus: 'Near match',
      bannedInUae: 'No',
      bannedInUsa: 'No',
      allergyWarning: 'None',
    ),
    ScanReportEntry(
      medicineName: 'Kavecold Relief',
      batchNumber: 'KVR-882D',
      scanDate: '2026-12-28',
      alertStatus: 'No alert',
      bannedInUae: 'Yes',
      bannedInUsa: 'No',
      allergyWarning: 'Antihistamine',
    ),
    ScanReportEntry(
      medicineName: 'Gastromint Gel',
      batchNumber: 'VND-615G',
      scanDate: '2026-12-27',
      alertStatus: 'No alert',
      bannedInUae: 'No',
      bannedInUsa: 'No',
      allergyWarning: 'None',
    ),
    ScanReportEntry(
      medicineName: 'Sample Cough Syrup',
      batchNumber: 'SMP-114',
      scanDate: '2026-12-26',
      alertStatus: 'Match',
      bannedInUae: 'Yes',
      bannedInUsa: 'Yes',
      allergyWarning: 'Codeine',
    ),
    ScanReportEntry(
      medicineName: 'Sample Antacid',
      batchNumber: 'SMP-207',
      scanDate: '2026-12-25',
      alertStatus: 'Match',
      bannedInUae: 'Unknown',
      bannedInUsa: 'No',
      allergyWarning: 'None',
    ),
    ScanReportEntry(
      medicineName: 'Amoxiliv 500',
      batchNumber: 'AMX-331K',
      scanDate: '2026-12-24',
      alertStatus: 'No alert',
      bannedInUae: 'No',
      bannedInUsa: 'No',
      allergyWarning: 'Penicillin',
    ),
    ScanReportEntry(
      medicineName: 'Doloril Forte',
      batchNumber: 'DLR-709P',
      scanDate: '2026-12-23',
      alertStatus: 'No alert',
      bannedInUae: 'No',
      bannedInUsa: 'Unknown',
      allergyWarning: 'NSAID',
    ),
  ];

  static const List<SampleSupplier> sampleSuppliers = [
    SampleSupplier(
      name: 'Apex Pharma Distributors',
      phone: '9820112233',
      address: 'Andheri East, Mumbai',
      hasWarning: true,
      medicines: [
        SupplierMedicineRecord(
          medicineName: 'Ceftrilax 250',
          batchNumber: 'KVR-2409A',
          quantity: 12,
          purchaseDate: '2026-11-18',
        ),
        SupplierMedicineRecord(
          medicineName: 'Paratab Plus',
          batchNumber: 'VNDOB12',
          quantity: 30,
          purchaseDate: '2026-11-20',
        ),
      ],
    ),
    SampleSupplier(
      name: 'Sri Balaji Agencies',
      phone: '9845098765',
      address: 'Jayanagar, Bengaluru',
      hasWarning: false,
      medicines: [
        SupplierMedicineRecord(
          medicineName: 'Kavecold Relief',
          batchNumber: 'KVR-882D',
          quantity: 8,
          purchaseDate: '2026-11-22',
        ),
        SupplierMedicineRecord(
          medicineName: 'Gastromint Gel',
          batchNumber: 'VND-615G',
          quantity: 15,
          purchaseDate: '2026-11-24',
        ),
      ],
    ),
  ];

  static const List<GovernmentAlertRow> governmentAlertRows = [
    GovernmentAlertRow(
      medicine: 'Ceftrilax 250',
      batch: 'KVR-2409A',
      reason: 'Assay',
      allergyFlag: 'Cephalosporin',
    ),
    GovernmentAlertRow(
      medicine: 'Paratab Plus',
      batch: 'VND0812',
      reason: 'Dissolution',
      allergyFlag: 'None',
    ),
    GovernmentAlertRow(
      medicine: 'Sample Cough Syrup',
      batch: 'SMP-114',
      reason: 'Impurity',
      allergyFlag: 'None',
    ),
    GovernmentAlertRow(
      medicine: 'Sample Antacid',
      batch: 'SMP-207',
      reason: 'Description',
      allergyFlag: 'None',
    ),
  ];

  static String _normalizeLookAlikes(String input) {
    return input
        .trim()
        .toUpperCase()
        .replaceAll('O', '0')
        .replaceAll('B', '8')
        .replaceAll('I', '1');
  }

  static BatchCheckResult checkBatch(String rawBatch) {
    final cleaned = rawBatch.trim().toUpperCase();
    for (final row in governmentAlertRows) {
      if (row.batch.toUpperCase() == cleaned) {
        return BatchCheckResult(
          queryBatch: rawBatch.trim(),
          verdict: BatchCheckVerdict.match,
          matchedRow: row,
        );
      }
    }

    final normalizedInput = _normalizeLookAlikes(rawBatch);
    for (final row in governmentAlertRows) {
      if (_normalizeLookAlikes(row.batch) == normalizedInput) {
        return BatchCheckResult(
          queryBatch: rawBatch.trim(),
          verdict: BatchCheckVerdict.nearMatch,
          matchedRow: row,
        );
      }
    }

    return BatchCheckResult(
      queryBatch: rawBatch.trim(),
      verdict: BatchCheckVerdict.noAlert,
    );
  }

  static int get matchedBatchesCount => batchAlerts
      .where((item) => item.status == BatchMatchStatus.match)
      .length;

  static int get nearMatchesCount => batchAlerts
      .where((item) => item.status == BatchMatchStatus.nearMatch)
      .length;

  static int get expiringIn30DaysCount =>
      expiringItems.where((item) => item.daysLeft <= 30).length;

  static int get totalAlertsCount =>
      matchedBatchesCount + nearMatchesCount + supplierWarningsCount;

  static List<ShopkeeperPortalAlert> get allAlerts => [
        ...batchAlerts.map(
          (b) => ShopkeeperPortalAlert(
            title: '${b.medicineName} (${b.batchNumber})',
            subtitle: '${b.unitsLeft} left in stock',
            tag: b.status == BatchMatchStatus.match ? 'MATCH' : 'NEAR MATCH',
            isUrgent: b.status == BatchMatchStatus.match,
          ),
        ),
        const ShopkeeperPortalAlert(
          title: 'Supplier warning: Kaveri Formulations',
          subtitle: '1 batch flagged in CDSCO NSQ list 2026-11',
          tag: 'SUPPLIER',
          isUrgent: false,
        ),
      ];
}
