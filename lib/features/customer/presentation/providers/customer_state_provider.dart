import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../shopkeeper/data/shopkeeper_sample_data.dart';
import '../../data/customer_sample_data.dart';

class CustomerAllergiesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ['Cephalosporin', 'Penicillin'];

  void addAllergy(String ingredient) {
    final trimmed = ingredient.trim();
    if (trimmed.isEmpty || state.contains(trimmed)) return;
    state = [...state, trimmed];
  }

  void removeAllergy(String ingredient) {
    state = state.where((a) => a != ingredient).toList();
  }
}

final customerAllergiesProvider =
    NotifierProvider<CustomerAllergiesNotifier, List<String>>(
  CustomerAllergiesNotifier.new,
);

class CustomerScanHistoryNotifier extends Notifier<List<CustomerRecentScan>> {
  @override
  List<CustomerRecentScan> build() => List.of(CustomerSampleData.recentScans);

  void addScan(CustomerRecentScan scan) {
    state = [scan, ...state];
  }
}

final customerScanHistoryProvider =
    NotifierProvider<CustomerScanHistoryNotifier, List<CustomerRecentScan>>(
  CustomerScanHistoryNotifier.new,
);

class SavedCustomerMedicine {
  const SavedCustomerMedicine({
    required this.id,
    required this.medicineName,
    required this.batchNumber,
    required this.quantity,
    required this.expiryLabel,
    required this.alertStatus,
  });

  final String id;
  final String medicineName;
  final String batchNumber;
  final int quantity;
  final String expiryLabel;
  final String alertStatus;

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicineName': medicineName,
        'batchNumber': batchNumber,
        'quantity': quantity,
        'expiryLabel': expiryLabel,
        'alertStatus': alertStatus,
      };

  factory SavedCustomerMedicine.fromJson(Map<String, dynamic> json) {
    return SavedCustomerMedicine(
      id: json['id'] as String,
      medicineName: json['medicineName'] as String,
      batchNumber: json['batchNumber'] as String,
      quantity: json['quantity'] as int,
      expiryLabel: json['expiryLabel'] as String,
      alertStatus: json['alertStatus'] as String,
    );
  }
}

class CustomerMedicinesNotifier extends Notifier<List<SavedCustomerMedicine>> {
  static const _storage = FlutterSecureStorage();
  static const _key = 'customer_saved_medicines';

  static const _defaults = [
    SavedCustomerMedicine(
      id: 'paratab',
      medicineName: 'Paratab Plus',
      batchNumber: 'VNDOB12',
      quantity: 10,
      expiryLabel: 'Expires 2027-08',
      alertStatus: 'NEAR MATCH',
    ),
    SavedCustomerMedicine(
      id: 'gastromint',
      medicineName: 'Gastromint Gel',
      batchNumber: 'VND-615G',
      quantity: 1,
      expiryLabel: 'Expires 2027-03',
      alertStatus: 'No alert',
    ),
  ];

  @override
  List<SavedCustomerMedicine> build() {
    _load();
    return _defaults;
  }

  Future<void> _load() async {
    final raw = await _storage.read(key: _key);
    if (raw == null || raw.isEmpty) return;
    final decoded = jsonDecode(raw) as List<dynamic>;
    state = decoded
        .map((e) => SavedCustomerMedicine.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persist() async {
    await _storage.write(
      key: _key,
      value: jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  Future<BatchCheckVerdict> addMedicine({
    required String batchNumber,
    required String medicineName,
    required int quantity,
    required DateTime expiryDate,
  }) async {
    final check = ShopkeeperSampleData.checkBatch(batchNumber);
    final alertStatus = switch (check.verdict) {
      BatchCheckVerdict.match => 'MATCH',
      BatchCheckVerdict.nearMatch => 'NEAR MATCH',
      BatchCheckVerdict.noAlert => 'No alert',
    };
    final m = expiryDate.month.toString().padLeft(2, '0');
    final d = expiryDate.day.toString().padLeft(2, '0');

    final item = SavedCustomerMedicine(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      medicineName: medicineName.trim(),
      batchNumber: batchNumber.trim().toUpperCase(),
      quantity: quantity,
      expiryLabel: 'Expires ${expiryDate.year}-$m-$d',
      alertStatus: alertStatus,
    );

    state = [item, ...state];
    await _persist();
    return check.verdict;
  }

  Future<void> removeMedicine(String id) async {
    state = state.where((m) => m.id != id).toList();
    await _persist();
  }
}

final customerMedicinesProvider =
    NotifierProvider<CustomerMedicinesNotifier, List<SavedCustomerMedicine>>(
  CustomerMedicinesNotifier.new,
);

class CustomerProfile {
  const CustomerProfile({
    required this.name,
    required this.phone,
    required this.age,
    required this.city,
  });

  final String name;
  final String phone;
  final String age;
  final String city;

  static const defaults = CustomerProfile(
    name: 'Priya Sharma',
    phone: '9876543210',
    age: '29',
    city: 'Pune',
  );
}

class CustomerProfileNotifier extends Notifier<CustomerProfile> {
  static const _storage = FlutterSecureStorage();
  static const _nameKey = 'customer_profile_name';
  static const _phoneKey = 'customer_profile_phone';
  static const _ageKey = 'customer_profile_age';
  static const _cityKey = 'customer_profile_city';

  @override
  CustomerProfile build() {
    _load();
    return CustomerProfile.defaults;
  }

  Future<void> _load() async {
    final name = await _storage.read(key: _nameKey);
    final phone = await _storage.read(key: _phoneKey);
    final age = await _storage.read(key: _ageKey);
    final city = await _storage.read(key: _cityKey);
    state = CustomerProfile(
      name: (name != null && name.isNotEmpty)
          ? name
          : CustomerProfile.defaults.name,
      phone: (phone != null && phone.isNotEmpty)
          ? phone
          : CustomerProfile.defaults.phone,
      age: (age != null && age.isNotEmpty) ? age : CustomerProfile.defaults.age,
      city: (city != null && city.isNotEmpty)
          ? city
          : CustomerProfile.defaults.city,
    );
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    required String age,
    required String city,
  }) async {
    await _storage.write(key: _nameKey, value: name.trim());
    await _storage.write(key: _phoneKey, value: phone.trim());
    await _storage.write(key: _ageKey, value: age.trim());
    await _storage.write(key: _cityKey, value: city.trim());
    state = CustomerProfile(
      name: name.trim(),
      phone: phone.trim(),
      age: age.trim(),
      city: city.trim(),
    );
  }
}

final customerProfileProvider =
    NotifierProvider<CustomerProfileNotifier, CustomerProfile>(
  CustomerProfileNotifier.new,
);
