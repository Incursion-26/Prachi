import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum SupplierRequestStatus {
  newRequest('NEW'),
  accepted('ACCEPTED'),
  responded('RESPONDED'),
  declined('DECLINED');

  const SupplierRequestStatus(this.label);
  final String label;

  static SupplierRequestStatus fromName(String name) {
    return SupplierRequestStatus.values.firstWhere(
      (s) => s.name == name,
      orElse: () => SupplierRequestStatus.newRequest,
    );
  }
}

class SupplierRequest {
  const SupplierRequest({
    required this.id,
    required this.supplierName,
    required this.medicineName,
    required this.region,
    required this.quantity,
    required this.requestedOn,
    required this.status,
    this.companyName = 'Kaveri Labs',
    this.vendorMessage = '',
  });

  final String id;
  final String supplierName;
  final String medicineName;
  final String region;
  final int quantity;
  final String requestedOn;
  final SupplierRequestStatus status;
  final String companyName;
  final String vendorMessage;

  SupplierRequest copyWith({
    SupplierRequestStatus? status,
    String? vendorMessage,
  }) {
    return SupplierRequest(
      id: id,
      supplierName: supplierName,
      medicineName: medicineName,
      region: region,
      quantity: quantity,
      requestedOn: requestedOn,
      status: status ?? this.status,
      companyName: companyName,
      vendorMessage: vendorMessage ?? this.vendorMessage,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'supplierName': supplierName,
        'medicineName': medicineName,
        'region': region,
        'quantity': quantity,
        'requestedOn': requestedOn,
        'status': status.name,
        'companyName': companyName,
        'vendorMessage': vendorMessage,
      };

  factory SupplierRequest.fromJson(Map<String, dynamic> json) {
    return SupplierRequest(
      id: json['id'] as String,
      supplierName: json['supplierName'] as String,
      medicineName: json['medicineName'] as String,
      region: json['region'] as String,
      quantity: json['quantity'] as int,
      requestedOn: json['requestedOn'] as String,
      status: SupplierRequestStatus.fromName(json['status'] as String),
      companyName: (json['companyName'] as String?) ?? 'Kaveri Labs',
      vendorMessage: (json['vendorMessage'] as String?) ?? '',
    );
  }
}

class SupplierRequestsNotifier extends Notifier<List<SupplierRequest>> {
  static const _storage = FlutterSecureStorage();
  static const _key = 'shared_supplier_requests';

  static const _seeded = [
    // 2 New
    SupplierRequest(
      id: 'req_1',
      supplierName: 'Apex Pharma Distributors',
      medicineName: 'Ceftrilax 250',
      region: 'Pune',
      quantity: 200,
      requestedOn: '2026-12-29',
      status: SupplierRequestStatus.newRequest,
    ),
    SupplierRequest(
      id: 'req_2',
      supplierName: 'Sri Balaji Agencies',
      medicineName: 'Kavecold Relief',
      region: 'Pune',
      quantity: 120,
      requestedOn: '2026-12-29',
      status: SupplierRequestStatus.newRequest,
    ),
    // 5 Accepted
    SupplierRequest(
      id: 'req_3',
      supplierName: 'Surya Pharma Distributors',
      medicineName: 'Paratab Plus',
      region: 'Pune',
      quantity: 150,
      requestedOn: '2026-12-27',
      status: SupplierRequestStatus.accepted,
    ),
    SupplierRequest(
      id: 'req_4',
      supplierName: 'Apex Pharma Distributors',
      medicineName: 'Gastromint Gel',
      companyName: 'Vindhya Remedies',
      region: 'Pune',
      quantity: 150,
      requestedOn: '2026-12-26',
      status: SupplierRequestStatus.accepted,
    ),
    SupplierRequest(
      id: 'req_11',
      supplierName: 'Apex Pharma Distributors',
      medicineName: 'Paratab Plus',
      companyName: 'Vindhya Remedies',
      region: 'Pune',
      quantity: 100,
      requestedOn: '2026-12-28',
      status: SupplierRequestStatus.newRequest,
    ),
    SupplierRequest(
      id: 'req_5',
      supplierName: 'MedPlus Wholesale',
      medicineName: 'Amoxiliv 500',
      region: 'Pune',
      quantity: 300,
      requestedOn: '2026-12-25',
      status: SupplierRequestStatus.accepted,
    ),
    SupplierRequest(
      id: 'req_6',
      supplierName: 'Sri Balaji Agencies',
      medicineName: 'Doloril Forte',
      region: 'Pune',
      quantity: 100,
      requestedOn: '2026-12-24',
      status: SupplierRequestStatus.accepted,
    ),
    SupplierRequest(
      id: 'req_7',
      supplierName: 'Surya Pharma Distributors',
      medicineName: 'Ceftrilax 250',
      region: 'Pune',
      quantity: 250,
      requestedOn: '2026-12-22',
      status: SupplierRequestStatus.accepted,
    ),
    // 3 Responded
    SupplierRequest(
      id: 'req_8',
      supplierName: 'Apex Pharma Distributors',
      medicineName: 'Kavecold Relief',
      region: 'Pune',
      quantity: 90,
      requestedOn: '2026-12-21',
      status: SupplierRequestStatus.responded,
      vendorMessage: 'Dispatch scheduled for Monday.',
    ),
    SupplierRequest(
      id: 'req_9',
      supplierName: 'MedPlus Wholesale',
      medicineName: 'Paratab Plus',
      region: 'Pune',
      quantity: 140,
      requestedOn: '2026-12-20',
      status: SupplierRequestStatus.responded,
      vendorMessage: 'Please confirm batch preference.',
    ),
    SupplierRequest(
      id: 'req_10',
      supplierName: 'Sri Balaji Agencies',
      medicineName: 'Gastromint Gel',
      region: 'Pune',
      quantity: 60,
      requestedOn: '2026-12-19',
      status: SupplierRequestStatus.responded,
      vendorMessage: 'Stock ready at Pune depot.',
    ),
  ];

  @override
  List<SupplierRequest> build() {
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
        .map((e) => SupplierRequest.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persist(List<SupplierRequest> list) async {
    await _storage.write(
      key: _key,
      value: jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addRequest({
    required String supplierName,
    required String companyName,
    required String medicineName,
    required int quantity,
    required String region,
    String note = '',
  }) async {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final req = SupplierRequest(
      id: 'req_${now.microsecondsSinceEpoch}',
      supplierName: supplierName,
      companyName: companyName,
      medicineName: medicineName.trim(),
      region: region,
      quantity: quantity,
      requestedOn: '${now.year}-$m-$d',
      status: SupplierRequestStatus.newRequest,
      vendorMessage: note.trim(),
    );
    state = [req, ...state];
    await _persist(state);
  }

  Future<void> updateRequest({
    required String id,
    required SupplierRequestStatus status,
    String message = '',
  }) async {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(status: status, vendorMessage: message)
        else
          r,
    ];
    await _persist(state);
  }
}

final supplierRequestsProvider =
    NotifierProvider<SupplierRequestsNotifier, List<SupplierRequest>>(
  SupplierRequestsNotifier.new,
);
