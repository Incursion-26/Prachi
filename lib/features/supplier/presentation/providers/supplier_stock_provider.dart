import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../shopkeeper/data/shopkeeper_sample_data.dart';

class SupplierStockItem {
  const SupplierStockItem({
    required this.id,
    required this.companyName,
    required this.companyCode,
    required this.medicineName,
    required this.batchNumber,
    required this.quantity,
    required this.expiryDate,
    required this.isAlertMatch,
  });

  final String id;
  final String companyName;
  final String companyCode;
  final String medicineName;
  final String batchNumber;
  final int quantity;
  final String expiryDate;
  final bool isAlertMatch;

  Map<String, dynamic> toJson() => {
        'id': id,
        'companyName': companyName,
        'companyCode': companyCode,
        'medicineName': medicineName,
        'batchNumber': batchNumber,
        'quantity': quantity,
        'expiryDate': expiryDate,
        'isAlertMatch': isAlertMatch,
      };

  factory SupplierStockItem.fromJson(Map<String, dynamic> json) {
    return SupplierStockItem(
      id: json['id'] as String,
      companyName: json['companyName'] as String,
      companyCode: json['companyCode'] as String,
      medicineName: json['medicineName'] as String,
      batchNumber: json['batchNumber'] as String,
      quantity: json['quantity'] as int,
      expiryDate: json['expiryDate'] as String,
      isAlertMatch: json['isAlertMatch'] as bool,
    );
  }
}

class SupplierStockNotifier extends Notifier<List<SupplierStockItem>> {
  static const _storage = FlutterSecureStorage();
  static const _key = 'supplier_stock_items';

  static const _seeded = [
    // Kaveri Labs: 4 medicines, 860 units
    SupplierStockItem(
      id: 'stk_1',
      companyName: 'Kaveri Labs',
      companyCode: 'KVR',
      medicineName: 'Ceftrilax 250',
      batchNumber: 'KVR-2409A',
      quantity: 135,
      expiryDate: '2027-06-15',
      isAlertMatch: true,
    ),
    SupplierStockItem(
      id: 'stk_2',
      companyName: 'Kaveri Labs',
      companyCode: 'KVR',
      medicineName: 'Kavecold Relief',
      batchNumber: 'KVR-882D',
      quantity: 225,
      expiryDate: '2027-01-05',
      isAlertMatch: false,
    ),
    SupplierStockItem(
      id: 'stk_3',
      companyName: 'Kaveri Labs',
      companyCode: 'KVR',
      medicineName: 'Amoxiliv 500',
      batchNumber: 'KVR-310B',
      quantity: 300,
      expiryDate: '2027-08-20',
      isAlertMatch: false,
    ),
    SupplierStockItem(
      id: 'stk_4',
      companyName: 'Kaveri Labs',
      companyCode: 'KVR',
      medicineName: 'Doloril Forte',
      batchNumber: 'KVR-512C',
      quantity: 200,
      expiryDate: '2027-09-10',
      isAlertMatch: false,
    ),
    // Vindhya Remedies: 3 medicines, 540 units
    SupplierStockItem(
      id: 'stk_5',
      companyName: 'Vindhya Remedies',
      companyCode: 'VND',
      medicineName: 'Paratab Plus',
      batchNumber: 'VNDOB12',
      quantity: 150,
      expiryDate: '2027-05-12',
      isAlertMatch: false,
    ),
    SupplierStockItem(
      id: 'stk_6',
      companyName: 'Vindhya Remedies',
      companyCode: 'VND',
      medicineName: 'Gastromint Gel',
      batchNumber: 'VND-615G',
      quantity: 240,
      expiryDate: '2027-01-12',
      isAlertMatch: false,
    ),
    SupplierStockItem(
      id: 'stk_7',
      companyName: 'Vindhya Remedies',
      companyCode: 'VND',
      medicineName: 'CoughEase Syrup',
      batchNumber: 'VND-902K',
      quantity: 150,
      expiryDate: '2027-11-01',
      isAlertMatch: false,
    ),
    // Sample Pharma: 1 medicine, 90 units
    SupplierStockItem(
      id: 'stk_8',
      companyName: 'Sample Pharma',
      companyCode: 'SMP',
      medicineName: 'Sample Antacid',
      batchNumber: 'SMP-900',
      quantity: 90,
      expiryDate: '2027-07-18',
      isAlertMatch: false,
    ),
  ];

  @override
  List<SupplierStockItem> build() {
    _load();
    return _seeded;
  }

  Future<void> _load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) {
      await _persist(_seeded);
      return;
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    state = decoded
        .map((e) => SupplierStockItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persist(List<SupplierStockItem> list) async {
    await _storage.write(
      key: _key,
      value: jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addStock({
    required String companyName,
    required String medicineName,
    required String batchNumber,
    required int quantity,
    required DateTime expiryDate,
  }) async {
    final code = switch (companyName) {
      'Kaveri Labs' => 'KVR',
      'Vindhya Remedies' => 'VND',
      'Sample Pharma' => 'SMP',
      _ => companyName.trim().substring(0, 3).toUpperCase(),
    };

    final check = ShopkeeperSampleData.checkBatch(batchNumber);
    final m = expiryDate.month.toString().padLeft(2, '0');
    final d = expiryDate.day.toString().padLeft(2, '0');

    final item = SupplierStockItem(
      id: 'stk_${DateTime.now().microsecondsSinceEpoch}',
      companyName: companyName.trim(),
      companyCode: code,
      medicineName: medicineName.trim(),
      batchNumber: batchNumber.trim().toUpperCase(),
      quantity: quantity,
      expiryDate: '${expiryDate.year}-$m-$d',
      isAlertMatch: check.verdict == BatchCheckVerdict.match,
    );

    state = [item, ...state];
    await _persist(state);
  }
}

final supplierStockProvider =
    NotifierProvider<SupplierStockNotifier, List<SupplierStockItem>>(
  SupplierStockNotifier.new,
);
