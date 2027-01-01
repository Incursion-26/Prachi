import 'package:flutter/material.dart';

import '../../history/presentation/verification_history_screen.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const VerificationHistoryScreen(isCustomer: false);
  }
}
