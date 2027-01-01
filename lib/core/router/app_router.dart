import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/user_role.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/auth_choice_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/customer/presentation/add_medicine_screen.dart';
import '../../features/customer/presentation/customer_dashboard_screen.dart';
import '../../features/customer/presentation/customer_expiry_reminders_screen.dart';
import '../../features/customer/presentation/customer_profile_settings_screen.dart';
import '../../features/customer/presentation/my_allergies_screen.dart';
import '../../features/customer/presentation/my_medicines_screen.dart';
import '../../features/customer/presentation/scan_history_screen.dart';
import '../../features/customer/widgets/customer_drawer.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/supplier/presentation/company_stock_log_screen.dart';
import '../../features/supplier/presentation/my_requests_screen.dart';
import '../../features/supplier/presentation/request_medicines_screen.dart';
import '../../features/supplier/presentation/supplier_dashboard_screen.dart';
import '../../features/supplier/presentation/supplier_notifications_screen.dart';
import '../../features/supplier/presentation/supplier_profile_settings_screen.dart';
import '../../features/supplier/widgets/supplier_drawer.dart';
import '../../features/vendor/presentation/company_alerts_screen.dart';
import '../../features/vendor/presentation/request_details_screen.dart';
import '../../features/vendor/presentation/supplier_requests_screen.dart';
import '../../features/vendor/presentation/vendor_dashboard_screen.dart';
import '../../features/vendor/presentation/vendor_notifications_screen.dart';
import '../../features/vendor/presentation/vendor_profile_settings_screen.dart';
import '../../features/vendor/widgets/vendor_drawer.dart';
import '../../features/shopkeeper/presentation/add_purchase_screen.dart';
import '../../features/shopkeeper/presentation/expiry_reminders_screen.dart';
import '../../features/shopkeeper/presentation/government_alert_list_screen.dart';
import '../../features/shopkeeper/presentation/profile_settings_screen.dart';
import '../../features/shopkeeper/presentation/purchase_log_screen.dart';
import '../../features/shopkeeper/presentation/reports_screen.dart';
import '../../features/shopkeeper/presentation/scan_medicine_screen.dart';
import '../../features/shopkeeper/presentation/shopkeeper_dashboard_screen.dart';
import '../../features/shopkeeper/presentation/suppliers_screen.dart';
import '../../features/shopkeeper/widgets/shopkeeper_drawer.dart';

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    initialLocation: '/roles',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      if (authState.isInitializing) return null;

      final isLoggedIn = authState.isAuthenticated;
      final location = state.matchedLocation;
      final isAuthRoute = location == '/roles' ||
          location == '/auth-choice' ||
          location == '/login' ||
          location == '/register';

      if (isLoggedIn && isAuthRoute) {
        return switch (authState.user!.role) {
          UserRole.shopkeeper => '/shopkeeper',
          UserRole.customer => '/customer',
          UserRole.vendor => '/vendor',
          UserRole.supplier => '/supplier',
        };
      }
      if (!isLoggedIn &&
          (location == '/home' ||
              location.startsWith('/shopkeeper') ||
              location.startsWith('/customer') ||
              location.startsWith('/vendor') ||
              location.startsWith('/supplier'))) {
        return '/roles';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/roles',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/auth-choice',
        builder: (context, state) => const AuthChoiceScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/shopkeeper',
        builder: (context, state) => const ShopkeeperDashboardScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.scanMedicine.route,
        builder: (context, state) => const ScanMedicineScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.addPurchase.route,
        builder: (context, state) => const AddPurchaseScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.purchaseLog.route,
        builder: (context, state) => const PurchaseLogScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.governmentAlertList.route,
        builder: (context, state) => const GovernmentAlertListScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.suppliers.route,
        builder: (context, state) => const SuppliersScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.expiryReminders.route,
        builder: (context, state) => const ExpiryRemindersScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.reports.route,
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: ShopkeeperMenuItem.profileAndSettings.route,
        builder: (context, state) => const ProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/customer',
        builder: (context, state) => const CustomerDashboardScreen(),
      ),
      GoRoute(
        path: CustomerMenuItem.scanMedicine.route,
        builder: (context, state) => const ScanMedicineScreen(isCustomer: true),
      ),
      GoRoute(
        path: CustomerMenuItem.myMedicines.route,
        builder: (context, state) => const MyMedicinesScreen(),
      ),
      GoRoute(
        path: '/customer/add-medicine',
        builder: (context, state) => const AddMedicineScreen(),
      ),
      GoRoute(
        path: CustomerMenuItem.governmentAlertList.route,
        builder: (context, state) =>
            const GovernmentAlertListScreen(isCustomer: true),
      ),
      GoRoute(
        path: CustomerMenuItem.myAllergies.route,
        builder: (context, state) => const MyAllergiesScreen(),
      ),
      GoRoute(
        path: CustomerMenuItem.expiryReminders.route,
        builder: (context, state) => const CustomerExpiryRemindersScreen(),
      ),
      GoRoute(
        path: CustomerMenuItem.scanHistory.route,
        builder: (context, state) => const ScanHistoryScreen(),
      ),
      GoRoute(
        path: CustomerMenuItem.profileAndSettings.route,
        builder: (context, state) => const CustomerProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/vendor',
        builder: (context, state) => const VendorDashboardScreen(),
      ),
      GoRoute(
        path: VendorMenuItem.supplierRequests.route,
        builder: (context, state) => SupplierRequestsScreen(
          initialFilter: state.uri.queryParameters['filter'],
        ),
      ),
      GoRoute(
        path: '${VendorMenuItem.supplierRequests.route}/:id',
        builder: (context, state) => RequestDetailsScreen(
          requestId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: VendorMenuItem.scanMedicine.route,
        builder: (context, state) => const ScanMedicineScreen(isVendor: true),
      ),
      GoRoute(
        path: VendorMenuItem.governmentAlertList.route,
        builder: (context, state) =>
            const GovernmentAlertListScreen(isVendor: true),
      ),
      GoRoute(
        path: VendorMenuItem.companyAlerts.route,
        builder: (context, state) => const CompanyAlertsScreen(),
      ),
      GoRoute(
        path: VendorMenuItem.notifications.route,
        builder: (context, state) => const VendorNotificationsScreen(),
      ),
      GoRoute(
        path: VendorMenuItem.profileAndSettings.route,
        builder: (context, state) => const VendorProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/supplier',
        builder: (context, state) => const SupplierDashboardScreen(),
      ),
      GoRoute(
        path: SupplierMenuItem.companyStockLog.route,
        builder: (context, state) => CompanyStockLogScreen(
          matchedOnly: state.uri.queryParameters['matchedOnly'] == 'true',
        ),
      ),
      GoRoute(
        path: SupplierMenuItem.requestMedicines.route,
        builder: (context, state) => const RequestMedicinesScreen(),
      ),
      GoRoute(
        path: SupplierMenuItem.myRequests.route,
        builder: (context, state) => const MyRequestsScreen(),
      ),
      GoRoute(
        path: SupplierMenuItem.scanMedicine.route,
        builder: (context, state) => const ScanMedicineScreen(isSupplier: true),
      ),
      GoRoute(
        path: SupplierMenuItem.governmentAlertList.route,
        builder: (context, state) =>
            const GovernmentAlertListScreen(isSupplier: true),
      ),
      GoRoute(
        path: SupplierMenuItem.notifications.route,
        builder: (context, state) => const SupplierNotificationsScreen(),
      ),
      GoRoute(
        path: SupplierMenuItem.profileAndSettings.route,
        builder: (context, state) => const SupplierProfileSettingsScreen(),
      ),
    ],
  );
});
