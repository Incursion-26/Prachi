import 'package:flutter/material.dart';

import '../../expiry/presentation/medicine_inventory_screen.dart';

class CustomerExpiryRemindersScreen extends StatelessWidget {
  const CustomerExpiryRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MedicineInventoryScreen(isCustomer: true);
  }
}
