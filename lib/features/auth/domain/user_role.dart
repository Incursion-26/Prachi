import 'package:flutter/material.dart';

enum UserRole {
  vendor(
    id: 'vendor',
    label: 'Vendor',
    subtitle: 'Manufacturer or primary distributor',
    icon: Icons.factory_outlined,
    demoEmail: 'vendor@demo.com',
    demoPassword: 'Vendor@123',
    demoName: 'Demo Vendor',
    demoPhone: '9876543210',
  ),
  supplier(
    id: 'supplier',
    label: 'Supplier',
    subtitle: 'Wholesale distributor & stockist',
    icon: Icons.local_shipping_outlined,
    demoEmail: 'supplier@demo.com',
    demoPassword: 'Supplier@123',
    demoName: 'Demo Supplier',
    demoPhone: '9876543211',
  ),
  shopkeeper(
    id: 'shopkeeper',
    label: 'Shopkeeper',
    subtitle: 'Retail pharmacy or medical store',
    icon: Icons.storefront_outlined,
    demoEmail: 'shopkeeper@demo.com',
    demoPassword: 'Shop@123',
    demoName: 'Demo Shopkeeper',
    demoPhone: '9876543212',
  ),
  customer(
    id: 'customer',
    label: 'Customer',
    subtitle: 'Verify medicines before use',
    icon: Icons.person_outline,
    demoEmail: 'customer@demo.com',
    demoPassword: 'Customer@123',
    demoName: 'Demo Customer',
    demoPhone: '9876543213',
  );

  const UserRole({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.demoEmail,
    required this.demoPassword,
    required this.demoName,
    required this.demoPhone,
  });

  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final String demoEmail;
  final String demoPassword;
  final String demoName;
  final String demoPhone;

  static UserRole fromId(String id) {
    return UserRole.values.firstWhere(
      (role) => role.id == id,
      orElse: () => UserRole.customer,
    );
  }
}
