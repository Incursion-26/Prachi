import 'package:flutter/material.dart';

import '../../history/presentation/verification_history_screen.dart';

class ScanHistoryScreen extends StatelessWidget {
  const ScanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VerificationHistoryScreen(isCustomer: true);
  }
}
