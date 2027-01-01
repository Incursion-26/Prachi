import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class VendorProfile {
  const VendorProfile({
    required this.name,
    required this.company,
    required this.region,
    required this.phone,
  });

  final String name;
  final String company;
  final String region;
  final String phone;

  static const defaults = VendorProfile(
    name: 'Arjun',
    company: 'Kaveri Labs',
    region: 'Pune region',
    phone: '9822011223',
  );
}

class VendorProfileNotifier extends Notifier<VendorProfile> {
  static const _storage = FlutterSecureStorage();
  static const _nameKey = 'vendor_profile_name';
  static const _phoneKey = 'vendor_profile_phone';

  @override
  VendorProfile build() {
    _load();
    return VendorProfile.defaults;
  }

  Future<void> _load() async {
    final name = await _storage.read(key: _nameKey);
    final phone = await _storage.read(key: _phoneKey);
    state = VendorProfile(
      name: (name != null && name.isNotEmpty)
          ? name
          : VendorProfile.defaults.name,
      company: VendorProfile.defaults.company,
      region: VendorProfile.defaults.region,
      phone: (phone != null && phone.isNotEmpty)
          ? phone
          : VendorProfile.defaults.phone,
    );
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    await _storage.write(key: _nameKey, value: trimmedName);
    await _storage.write(key: _phoneKey, value: trimmedPhone);
    state = VendorProfile(
      name: trimmedName,
      company: state.company,
      region: state.region,
      phone: trimmedPhone,
    );
  }
}

final vendorProfileProvider =
    NotifierProvider<VendorProfileNotifier, VendorProfile>(
  VendorProfileNotifier.new,
);

class VendorReadNotificationsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void markRead(String id) {
    if (!state.contains(id)) {
      state = {...state, id};
    }
  }
}

final vendorReadNotificationsProvider =
    NotifierProvider<VendorReadNotificationsNotifier, Set<String>>(
  VendorReadNotificationsNotifier.new,
);
