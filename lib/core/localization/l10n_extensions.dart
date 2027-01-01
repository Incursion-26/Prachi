import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../../features/auth/domain/user_role.dart';
import '../../features/customer/widgets/customer_drawer.dart';
import '../../features/ocr/domain/ocr_scan_result.dart';
import '../../features/shopkeeper/widgets/shopkeeper_drawer.dart';
import '../../features/supplier/widgets/supplier_drawer.dart';
import '../../features/vendor/widgets/vendor_drawer.dart';
import '../../l10n/generated/app_localizations.dart';

export '../../l10n/generated/app_localizations.dart';

/// Delegates wired to `package:flutter_localizations` so `flutter/material.dart`
/// widgets (PopupMenuButton, AlertDialog, DatePicker, etc.) receive proper
/// English, Hindi, and Marathi MaterialLocalizations in Flutter 3.50+.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

extension BuildContextL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension UserRoleL10n on UserRole {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        UserRole.vendor => l10n.userRoleVendor,
        UserRole.supplier => l10n.userRoleSupplier,
        UserRole.shopkeeper => l10n.userRoleShopkeeper,
        UserRole.customer => l10n.userRoleCustomer,
      };

  String localizedSubtitle(AppLocalizations l10n) => switch (this) {
        UserRole.vendor => l10n.userRoleVendorSubtitle,
        UserRole.supplier => l10n.userRoleSupplierSubtitle,
        UserRole.shopkeeper => l10n.userRoleShopkeeperSubtitle,
        UserRole.customer => l10n.userRoleCustomerSubtitle,
      };
}

extension PackagingFormatL10n on MedicinePackagingFormat {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        MedicinePackagingFormat.auto => l10n.packagingAuto,
        MedicinePackagingFormat.strip => l10n.packagingStrip,
        MedicinePackagingFormat.bottle => l10n.packagingBottle,
        MedicinePackagingFormat.carton => l10n.packagingCarton,
      };
}

extension ShopkeeperMenuItemL10n on ShopkeeperMenuItem {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        ShopkeeperMenuItem.home => l10n.home,
        ShopkeeperMenuItem.scanMedicine => l10n.menuScanMedicine,
        ShopkeeperMenuItem.addPurchase => l10n.menuAddPurchase,
        ShopkeeperMenuItem.purchaseLog => l10n.menuPurchaseLog,
        ShopkeeperMenuItem.governmentAlertList => l10n.menuGovAlertList,
        ShopkeeperMenuItem.suppliers => l10n.menuSuppliers,
        ShopkeeperMenuItem.expiryReminders => l10n.menuExpiryReminders,
        ShopkeeperMenuItem.reports => l10n.menuReports,
        ShopkeeperMenuItem.profileAndSettings => l10n.profileAndSettings,
      };
}

extension CustomerMenuItemL10n on CustomerMenuItem {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        CustomerMenuItem.home => l10n.home,
        CustomerMenuItem.scanMedicine => l10n.menuScanMedicine,
        CustomerMenuItem.myMedicines => l10n.menuMyMedicines,
        CustomerMenuItem.governmentAlertList => l10n.menuGovAlertList,
        CustomerMenuItem.myAllergies => l10n.menuMyAllergies,
        CustomerMenuItem.expiryReminders => l10n.menuExpiryReminders,
        CustomerMenuItem.scanHistory => l10n.menuScanHistory,
        CustomerMenuItem.profileAndSettings => l10n.profileAndSettings,
      };
}

extension VendorMenuItemL10n on VendorMenuItem {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        VendorMenuItem.home => l10n.home,
        VendorMenuItem.supplierRequests => l10n.menuSupplierRequests,
        VendorMenuItem.scanMedicine => l10n.menuScanMedicine,
        VendorMenuItem.governmentAlertList => l10n.menuGovAlertList,
        VendorMenuItem.companyAlerts => l10n.menuCompanyAlerts,
        VendorMenuItem.notifications => l10n.menuNotifications,
        VendorMenuItem.profileAndSettings => l10n.profileAndSettings,
      };
}

extension SupplierMenuItemL10n on SupplierMenuItem {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
        SupplierMenuItem.home => l10n.home,
        SupplierMenuItem.companyStockLog => l10n.menuCompanyStockLog,
        SupplierMenuItem.requestMedicines => l10n.menuRequestMedicines,
        SupplierMenuItem.myRequests => l10n.menuMyRequests,
        SupplierMenuItem.scanMedicine => l10n.menuScanMedicine,
        SupplierMenuItem.governmentAlertList => l10n.menuGovAlertList,
        SupplierMenuItem.notifications => l10n.menuNotifications,
        SupplierMenuItem.profileAndSettings => l10n.profileAndSettings,
      };
}
