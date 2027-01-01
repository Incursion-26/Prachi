import 'package:flutter/material.dart';

import '../../expiry/presentation/medicine_inventory_screen.dart';

class ExpiryRemindersScreen extends StatelessWidget {
  const ExpiryRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MedicineInventoryScreen(isCustomer: false);
  }
}
