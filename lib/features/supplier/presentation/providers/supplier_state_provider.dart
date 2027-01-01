import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SupplierProfile {
  const SupplierProfile({
    required this.businessName,
    required this.ownerName,
    required this.region,
    required this.phone,
  });

  final String businessName;
  final String ownerName;
  final String region;
  final String phone;

  static const defaults = SupplierProfile(
    businessName: 'Apex Pharma Distributors',
    ownerName: 'Vikram Mehta',
    region: 'Pune',
    phone: '9820112233',
  );
}

class SupplierProfileNotifier extends Notifier<SupplierProfile> {
  static const _storage = FlutterSecureStorage();
  static const _businessKey = 'supplier_business_name';
  static const _ownerKey = 'supplier_owner_name';
  static const _regionKey = 'supplier_region';
  static const _phoneKey = 'supplier_phone';

  @override
  SupplierProfile build() {
    _load();
    return SupplierProfile.defaults;
  }

  Future<void> _load() async {
    final business = await _storage.read(key: _businessKey);
    final owner = await _storage.read(key: _ownerKey);
    final region = await _storage.read(key: _regionKey);
    final phone = await _storage.read(key: _phoneKey);
    state = SupplierProfile(
      businessName: (business != null && business.isNotEmpty)
          ? business
          : SupplierProfile.defaults.businessName,
      ownerName: (owner != null && owner.isNotEmpty)
          ? owner
          : SupplierProfile.defaults.ownerName,
      region: (region != null && region.isNotEmpty)
          ? region
          : SupplierProfile.defaults.region,
      phone: (phone != null && phone.isNotEmpty)
          ? phone
          : SupplierProfile.defaults.phone,
    );
  }

  Future<void> updateProfile({
    required String businessName,
    required String ownerName,
    required String region,
    required String phone,
  }) async {
    await _storage.write(key: _businessKey, value: businessName.trim());
    await _storage.write(key: _ownerKey, value: ownerName.trim());
    await _storage.write(key: _regionKey, value: region.trim());
    await _storage.write(key: _phoneKey, value: phone.trim());
    state = SupplierProfile(
      businessName: businessName.trim(),
      ownerName: ownerName.trim(),
      region: region.trim(),
      phone: phone.trim(),
    );
  }
}

final supplierProfileProvider =
    NotifierProvider<SupplierProfileNotifier, SupplierProfile>(
  SupplierProfileNotifier.new,
);

class SupplierReadNotificationsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void markRead(String id) {
    if (!state.contains(id)) {
      state = {...state, id};
    }
  }
}

final supplierReadNotificationsProvider =
    NotifierProvider<SupplierReadNotificationsNotifier, Set<String>>(
  SupplierReadNotificationsNotifier.new,
);
