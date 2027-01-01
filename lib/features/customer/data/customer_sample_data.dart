class CustomerAlertItem {
  const CustomerAlertItem({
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

class CustomerAttentionItem {
  const CustomerAttentionItem({
    required this.medicineName,
    required this.batchNumber,
    required this.statusLabel,
    required this.isUrgent,
  });

  final String medicineName;
  final String batchNumber;
  final String statusLabel;
  final bool isUrgent;
}

class CustomerMedicineItem {
  const CustomerMedicineItem({
    required this.id,
    required this.medicineName,
    required this.expiryLabel,
  });

  final String id;
  final String medicineName;
  final String expiryLabel;
}

class CustomerRecentScan {
  const CustomerRecentScan({
    required this.medicineName,
    required this.batchNumber,
    required this.statusLabel,
  });

  final String medicineName;
  final String batchNumber;
  final String statusLabel;
}

class CustomerSampleData {
  CustomerSampleData._();

  static const String customerSubtitle = 'Priya (Sample)';
  static const String greetingName = 'Priya';
  static const String latestAlertListVersion = '2026-11';

  static const List<CustomerAlertItem> alerts = [
    CustomerAlertItem(
      title: 'Ceftrilax 250 (KVR-2409A)',
      subtitle: 'Matched on CDSCO NSQ alert list 2026-11',
      tag: 'MATCH',
      isUrgent: true,
    ),
    CustomerAlertItem(
      title: 'Kavecold Relief (KVR-882D)',
      subtitle: 'Expiring in 6 days',
      tag: '6 DAYS LEFT',
      isUrgent: false,
    ),
    CustomerAlertItem(
      title: 'Ceftrilax 250',
      subtitle: 'Allergy warning: Cephalosporin',
      tag: 'ALLERGY',
      isUrgent: false,
    ),
  ];

  static const List<CustomerAttentionItem> needsAttention = [
    CustomerAttentionItem(
      medicineName: 'Ceftrilax 250',
      batchNumber: 'KVR-2409A',
      statusLabel: 'MATCH',
      isUrgent: true,
    ),
    CustomerAttentionItem(
      medicineName: 'Kavecold Relief',
      batchNumber: 'KVR-882D',
      statusLabel: '6 days left',
      isUrgent: false,
    ),
  ];

  static const List<CustomerMedicineItem> initialMyMedicines = [
    CustomerMedicineItem(
      id: 'paratab',
      medicineName: 'Paratab Plus',
      expiryLabel: 'Expires 2027-08',
    ),
    CustomerMedicineItem(
      id: 'gastromint',
      medicineName: 'Gastromint Gel',
      expiryLabel: 'Expires 2027-03',
    ),
  ];

  static const List<CustomerRecentScan> recentScans = [
    CustomerRecentScan(
      medicineName: 'Sample Antacid',
      batchNumber: 'SMP-900',
      statusLabel: 'No alert found',
    ),
  ];
}
