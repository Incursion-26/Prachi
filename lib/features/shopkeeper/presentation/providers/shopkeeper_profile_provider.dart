import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ShopkeeperProfile {
  const ShopkeeperProfile({
    required this.shopName,
    required this.ownerName,
    required this.address,
  });

  final String shopName;
  final String ownerName;
  final String address;

  static const defaults = ShopkeeperProfile(
    shopName: 'Sai Medical Store',
    ownerName: 'Ramesh Kumar',
    address: 'Shop 14, MG Road, Pune',
  );
}

class ShopkeeperProfileNotifier extends Notifier<ShopkeeperProfile> {
  static const _storage = FlutterSecureStorage();
  static const _shopNameKey = 'shopkeeper_shop_name';
  static const _ownerNameKey = 'shopkeeper_owner_name';
  static const _addressKey = 'shopkeeper_address';

  @override
  ShopkeeperProfile build() {
    _load();
    return ShopkeeperProfile.defaults;
  }

  Future<void> _load() async {
    final shopName = await _storage.read(key: _shopNameKey);
    final ownerName = await _storage.read(key: _ownerNameKey);
    final address = await _storage.read(key: _addressKey);
    state = ShopkeeperProfile(
      shopName: (shopName != null && shopName.isNotEmpty)
          ? shopName
          : ShopkeeperProfile.defaults.shopName,
      ownerName: (ownerName != null && ownerName.isNotEmpty)
          ? ownerName
          : ShopkeeperProfile.defaults.ownerName,
      address: (address != null && address.isNotEmpty)
          ? address
          : ShopkeeperProfile.defaults.address,
    );
  }

  Future<void> updateProfile({
    required String shopName,
    required String ownerName,
    required String address,
  }) async {
    final trimmedShop = shopName.trim();
    final trimmedOwner = ownerName.trim();
    final trimmedAddress = address.trim();

    await _storage.write(key: _shopNameKey, value: trimmedShop);
    await _storage.write(key: _ownerNameKey, value: trimmedOwner);
    await _storage.write(key: _addressKey, value: trimmedAddress);

    state = ShopkeeperProfile(
      shopName: trimmedShop,
      ownerName: trimmedOwner,
      address: trimmedAddress,
    );
  }
}

final shopkeeperProfileProvider =
    NotifierProvider<ShopkeeperProfileNotifier, ShopkeeperProfile>(
  ShopkeeperProfileNotifier.new,
);
