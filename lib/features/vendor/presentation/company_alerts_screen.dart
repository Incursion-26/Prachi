import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../widgets/vendor_drawer.dart';
import '../widgets/vendor_top_bar.dart';

class CompanyAlertsScreen extends StatelessWidget {
  const CompanyAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = GlobalKey<ScaffoldState>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      key: scaffoldKey,
      drawer: const VendorDrawer(currentItem: VendorMenuItem.companyAlerts),
      body: SafeArea(
        child: Column(
          children: [
            VendorTopBar(
              title: 'Company alerts',
              subtitle: 'Kaveri Labs',
              showAlertsButton: false,
              onMenuTap: () => scaffoldKey.currentState?.openDrawer(),
              onAlertsTap: () {},
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ceftrilax 250',
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Batch: KVR-2409A',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Reason: Assay',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'IN ALERT LIST',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.error,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '2026-11',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
