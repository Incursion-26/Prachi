import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shopkeeper/presentation/providers/purchases_provider.dart';
import '../../../shopkeeper/presentation/providers/suppliers_provider.dart';
import '../../../verification/data/alert_database_repository.dart';
import '../../domain/supplier_risk_models.dart';

final supplierRiskEvaluatorProvider = Provider<SupplierRiskEvaluator>((ref) {
  return SupplierRiskEvaluator(
    engine: ref.watch(batchVerificationEngineProvider),
  );
});

/// Automatically recomputes supplier indicators whenever suppliers, inventory
/// medicines, or official alert records change (including after PDF/CSV/JSON
/// imports).
final supplierDashboardProvider = FutureProvider<SupplierDashboardData>((ref) async {
  final suppliers = await ref.watch(suppliersProvider.future);
  final medicines = await ref.watch(purchasesProvider.future);
  final alerts = await ref.watch(medicineAlertsProvider.future);
  final evaluator = ref.watch(supplierRiskEvaluatorProvider);

  return evaluator.evaluate(
    suppliers: suppliers,
    medicines: medicines,
    allAlerts: alerts,
  );
});
