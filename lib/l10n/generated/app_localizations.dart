import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MediGuard'**
  String get appTitle;

  /// No description provided for @appFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine Verification System'**
  String get appFullTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'CDSCO NSQ Batch Check'**
  String get appSubtitle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @alertsCount.
  ///
  /// In en, this message translates to:
  /// **'Alerts ({count})'**
  String alertsCount(int count);

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @openAlerts.
  ///
  /// In en, this message translates to:
  /// **'Open alerts'**
  String get openAlerts;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get overview;

  /// No description provided for @needsAction.
  ///
  /// In en, this message translates to:
  /// **'NEEDS ACTION'**
  String get needsAction;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// No description provided for @latestAlertListLoaded.
  ///
  /// In en, this message translates to:
  /// **'Latest alert list loaded: {version}'**
  String latestAlertListLoaded(String version);

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline ready'**
  String get offlineReady;

  /// No description provided for @languageAndAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Language & audio alerts'**
  String get languageAndAudioTitle;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'App & voice language'**
  String get selectLanguage;

  /// No description provided for @selectGuidanceRole.
  ///
  /// In en, this message translates to:
  /// **'Guidance role'**
  String get selectGuidanceRole;

  /// No description provided for @autoReadToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-read verification result aloud'**
  String get autoReadToggleLabel;

  /// No description provided for @autoReadToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uses offline device voices when available'**
  String get autoReadToggleSubtitle;

  /// No description provided for @rolePharmacist.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist'**
  String get rolePharmacist;

  /// No description provided for @roleAshaWorker.
  ///
  /// In en, this message translates to:
  /// **'ASHA Worker'**
  String get roleAshaWorker;

  /// No description provided for @roleShopkeeper.
  ///
  /// In en, this message translates to:
  /// **'Shopkeeper'**
  String get roleShopkeeper;

  /// No description provided for @userRoleVendor.
  ///
  /// In en, this message translates to:
  /// **'Vendor'**
  String get userRoleVendor;

  /// No description provided for @userRoleVendorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer or primary distributor'**
  String get userRoleVendorSubtitle;

  /// No description provided for @userRoleSupplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get userRoleSupplier;

  /// No description provided for @userRoleSupplierSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wholesale distributor & stockist'**
  String get userRoleSupplierSubtitle;

  /// No description provided for @userRoleShopkeeper.
  ///
  /// In en, this message translates to:
  /// **'Shopkeeper'**
  String get userRoleShopkeeper;

  /// No description provided for @userRoleShopkeeperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Retail pharmacy or medical store'**
  String get userRoleShopkeeperSubtitle;

  /// No description provided for @userRoleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get userRoleCustomer;

  /// No description provided for @userRoleCustomerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify medicines before use'**
  String get userRoleCustomerSubtitle;

  /// No description provided for @whoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get whoAreYou;

  /// No description provided for @selectRoleToContinue.
  ///
  /// In en, this message translates to:
  /// **'Select your role to continue'**
  String get selectRoleToContinue;

  /// No description provided for @backToRoles.
  ///
  /// In en, this message translates to:
  /// **'Back to roles'**
  String get backToRoles;

  /// No description provided for @changeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRole;

  /// No description provided for @selectedRole.
  ///
  /// In en, this message translates to:
  /// **'Selected Role'**
  String get selectedRole;

  /// No description provided for @signInOrCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in or create an account'**
  String get signInOrCreateAccount;

  /// No description provided for @continueAsRole.
  ///
  /// In en, this message translates to:
  /// **'Continue as {role} to access your portal.'**
  String continueAsRole(String role);

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @registerNewUser.
  ///
  /// In en, this message translates to:
  /// **'Register (New User)'**
  String get registerNewUser;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @roleLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'{role} Login'**
  String roleLoginTitle(String role);

  /// No description provided for @roleRegistrationTitle.
  ///
  /// In en, this message translates to:
  /// **'{role} Registration'**
  String roleRegistrationTitle(String role);

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeName(String name);

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String helloName(String name);

  /// No description provided for @signInToRoleAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your {role} account'**
  String signInToRoleAccount(String role);

  /// No description provided for @createYourAccount.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createYourAccount;

  /// No description provided for @registeringAsRole.
  ///
  /// In en, this message translates to:
  /// **'Registering as {role}'**
  String registeringAsRole(String role);

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @enterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get enterPasswordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get fullNameHint;

  /// No description provided for @phoneNumber10Digits.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (10 digits)'**
  String get phoneNumber10Digits;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @passwordMin8.
  ///
  /// In en, this message translates to:
  /// **'Password (min 8 characters)'**
  String get passwordMin8;

  /// No description provided for @minimum8CharsHint.
  ///
  /// In en, this message translates to:
  /// **'Minimum 8 characters'**
  String get minimum8CharsHint;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @reenterPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get reenterPasswordHint;

  /// No description provided for @demoBadge.
  ///
  /// In en, this message translates to:
  /// **'DEMO'**
  String get demoBadge;

  /// No description provided for @demoCredentialsFor.
  ///
  /// In en, this message translates to:
  /// **'{role} demo credentials:'**
  String demoCredentialsFor(String role);

  /// No description provided for @useDemoAccount.
  ///
  /// In en, this message translates to:
  /// **'Use demo account'**
  String get useDemoAccount;

  /// No description provided for @accountCreatedLogin.
  ///
  /// In en, this message translates to:
  /// **'Account created! Please login with your credentials.'**
  String get accountCreatedLogin;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWentWrong;

  /// No description provided for @errorEmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get errorEmailEmpty;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get errorPasswordEmpty;

  /// No description provided for @errorPasswordMin8.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get errorPasswordMin8;

  /// No description provided for @errorConfirmPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get errorConfirmPasswordEmpty;

  /// No description provided for @errorPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get errorPasswordsMismatch;

  /// No description provided for @errorFullNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get errorFullNameEmpty;

  /// No description provided for @errorPhoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your 10-digit phone number.'**
  String get errorPhoneEmpty;

  /// No description provided for @errorPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be exactly 10 digits.'**
  String get errorPhoneInvalid;

  /// No description provided for @errorNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get errorNameEmpty;

  /// No description provided for @errorAgeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid age.'**
  String get errorAgeInvalid;

  /// No description provided for @errorCityEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your city.'**
  String get errorCityEmpty;

  /// No description provided for @errorShopNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter shop name.'**
  String get errorShopNameEmpty;

  /// No description provided for @errorOwnerNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter owner name.'**
  String get errorOwnerNameEmpty;

  /// No description provided for @errorShopAddressEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter shop address.'**
  String get errorShopAddressEmpty;

  /// No description provided for @errorBusinessNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter business name.'**
  String get errorBusinessNameEmpty;

  /// No description provided for @errorRegionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter region.'**
  String get errorRegionEmpty;

  /// No description provided for @profileAndSettings.
  ///
  /// In en, this message translates to:
  /// **'Profile and settings'**
  String get profileAndSettings;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileUpdated;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Owner name'**
  String get ownerName;

  /// No description provided for @shopAddress.
  ///
  /// In en, this message translates to:
  /// **'Shop address'**
  String get shopAddress;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get age;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessName;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @rolePortal.
  ///
  /// In en, this message translates to:
  /// **'{role} Portal'**
  String rolePortal(String role);

  /// No description provided for @shopkeeperPortal.
  ///
  /// In en, this message translates to:
  /// **'Shopkeeper Portal'**
  String get shopkeeperPortal;

  /// No description provided for @customerPortal.
  ///
  /// In en, this message translates to:
  /// **'Customer Portal'**
  String get customerPortal;

  /// No description provided for @vendorPortal.
  ///
  /// In en, this message translates to:
  /// **'Vendor Portal'**
  String get vendorPortal;

  /// No description provided for @supplierPortal.
  ///
  /// In en, this message translates to:
  /// **'Supplier Portal'**
  String get supplierPortal;

  /// No description provided for @menuScanMedicine.
  ///
  /// In en, this message translates to:
  /// **'Scan medicine'**
  String get menuScanMedicine;

  /// No description provided for @menuAddPurchase.
  ///
  /// In en, this message translates to:
  /// **'Add purchase'**
  String get menuAddPurchase;

  /// No description provided for @menuPurchaseLog.
  ///
  /// In en, this message translates to:
  /// **'Purchase log'**
  String get menuPurchaseLog;

  /// No description provided for @menuGovAlertList.
  ///
  /// In en, this message translates to:
  /// **'Government alert list'**
  String get menuGovAlertList;

  /// No description provided for @menuGovAlertListFull.
  ///
  /// In en, this message translates to:
  /// **'Government alert list (table and PDF)'**
  String get menuGovAlertListFull;

  /// No description provided for @menuSuppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get menuSuppliers;

  /// No description provided for @menuExpiryReminders.
  ///
  /// In en, this message translates to:
  /// **'Expiry reminders'**
  String get menuExpiryReminders;

  /// No description provided for @menuReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get menuReports;

  /// No description provided for @menuMyMedicines.
  ///
  /// In en, this message translates to:
  /// **'My medicines'**
  String get menuMyMedicines;

  /// No description provided for @menuAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get menuAddMedicine;

  /// No description provided for @menuMyAllergies.
  ///
  /// In en, this message translates to:
  /// **'My allergies'**
  String get menuMyAllergies;

  /// No description provided for @menuScanHistory.
  ///
  /// In en, this message translates to:
  /// **'Scan history'**
  String get menuScanHistory;

  /// No description provided for @menuSupplierRequests.
  ///
  /// In en, this message translates to:
  /// **'Supplier requests'**
  String get menuSupplierRequests;

  /// No description provided for @menuCompanyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Company alerts'**
  String get menuCompanyAlerts;

  /// No description provided for @menuNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get menuNotifications;

  /// No description provided for @menuCompanyStockLog.
  ///
  /// In en, this message translates to:
  /// **'Company stock log'**
  String get menuCompanyStockLog;

  /// No description provided for @menuRequestMedicines.
  ///
  /// In en, this message translates to:
  /// **'Request medicines'**
  String get menuRequestMedicines;

  /// No description provided for @menuMyRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get menuMyRequests;

  /// No description provided for @menuAlertList.
  ///
  /// In en, this message translates to:
  /// **'Alert list'**
  String get menuAlertList;

  /// No description provided for @menuAddStock.
  ///
  /// In en, this message translates to:
  /// **'Add stock'**
  String get menuAddStock;

  /// No description provided for @menuViewSupplierRequests.
  ///
  /// In en, this message translates to:
  /// **'View supplier requests'**
  String get menuViewSupplierRequests;

  /// No description provided for @matchedBatches.
  ///
  /// In en, this message translates to:
  /// **'Matched batches'**
  String get matchedBatches;

  /// No description provided for @nearMatches.
  ///
  /// In en, this message translates to:
  /// **'Near matches'**
  String get nearMatches;

  /// No description provided for @expiringIn30Days.
  ///
  /// In en, this message translates to:
  /// **'Expiring in 30 days'**
  String get expiringIn30Days;

  /// No description provided for @supplierWarnings.
  ///
  /// In en, this message translates to:
  /// **'Supplier warnings'**
  String get supplierWarnings;

  /// No description provided for @matchedAndNearMatches.
  ///
  /// In en, this message translates to:
  /// **'Matched and near matches'**
  String get matchedAndNearMatches;

  /// No description provided for @expiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get expiringSoon;

  /// No description provided for @recentScans.
  ///
  /// In en, this message translates to:
  /// **'Recent scans'**
  String get recentScans;

  /// No description provided for @noActiveMedicines.
  ///
  /// In en, this message translates to:
  /// **'No active medicines.'**
  String get noActiveMedicines;

  /// No description provided for @markAsFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as finished?'**
  String get markAsFinishedTitle;

  /// No description provided for @removeFromMyMedicines.
  ///
  /// In en, this message translates to:
  /// **'Remove {medicine} from My medicines?'**
  String removeFromMyMedicines(String medicine);

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @newRequests.
  ///
  /// In en, this message translates to:
  /// **'New requests'**
  String get newRequests;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @responded.
  ///
  /// In en, this message translates to:
  /// **'Responded'**
  String get responded;

  /// No description provided for @noNewRequests.
  ///
  /// In en, this message translates to:
  /// **'No new requests.'**
  String get noNewRequests;

  /// No description provided for @companyBatchAlerts.
  ///
  /// In en, this message translates to:
  /// **'Company batch alerts'**
  String get companyBatchAlerts;

  /// No description provided for @companies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get companies;

  /// No description provided for @medicinesInStock.
  ///
  /// In en, this message translates to:
  /// **'Medicines in stock'**
  String get medicinesInStock;

  /// No description provided for @pendingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending requests'**
  String get pendingRequests;

  /// No description provided for @stockByCompany.
  ///
  /// In en, this message translates to:
  /// **'Stock by company'**
  String get stockByCompany;

  /// No description provided for @viewStockLog.
  ///
  /// In en, this message translates to:
  /// **'View stock log'**
  String get viewStockLog;

  /// No description provided for @unitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String unitsLeft(int count);

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} days left'**
  String daysLeft(int count);

  /// No description provided for @unitsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String unitsCount(int count);

  /// No description provided for @offlineOcr.
  ///
  /// In en, this message translates to:
  /// **'Offline OCR'**
  String get offlineOcr;

  /// No description provided for @captureAndScan.
  ///
  /// In en, this message translates to:
  /// **'Capture & scan'**
  String get captureAndScan;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @packagingAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get packagingAuto;

  /// No description provided for @packagingStrip.
  ///
  /// In en, this message translates to:
  /// **'Strip'**
  String get packagingStrip;

  /// No description provided for @packagingBottle.
  ///
  /// In en, this message translates to:
  /// **'Bottle'**
  String get packagingBottle;

  /// No description provided for @packagingCarton.
  ///
  /// In en, this message translates to:
  /// **'Carton'**
  String get packagingCarton;

  /// No description provided for @alignFrameHint.
  ///
  /// In en, this message translates to:
  /// **'Align {format} inside frame · tap to focus'**
  String alignFrameHint(String format);

  /// No description provided for @typeOrPasteBatch.
  ///
  /// In en, this message translates to:
  /// **'Or type / paste batch number'**
  String get typeOrPasteBatch;

  /// No description provided for @checkMedicine.
  ///
  /// In en, this message translates to:
  /// **'Check medicine'**
  String get checkMedicine;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @scannedVerifiedDetails.
  ///
  /// In en, this message translates to:
  /// **'Scanned & verified details'**
  String get scannedVerifiedDetails;

  /// No description provided for @batchRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter or scan a batch number.'**
  String get batchRequiredError;

  /// No description provided for @startingCamera.
  ///
  /// In en, this message translates to:
  /// **'Starting camera...'**
  String get startingCamera;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is required to scan medicine packaging.'**
  String get cameraPermissionRequired;

  /// No description provided for @cameraPermissionPermanent.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is permanently denied. Enable it in Settings or pick a photo from Gallery.'**
  String get cameraPermissionPermanent;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera preview unavailable. Please retry or pick a photo.'**
  String get cameraUnavailable;

  /// No description provided for @grantCameraPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant camera permission'**
  String get grantCameraPermission;

  /// No description provided for @openAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get openAppSettings;

  /// No description provided for @retryCamera.
  ///
  /// In en, this message translates to:
  /// **'Retry camera'**
  String get retryCamera;

  /// No description provided for @detailsOnlyCustomer.
  ///
  /// In en, this message translates to:
  /// **'Details only. Nothing is saved to My medicines.'**
  String get detailsOnlyCustomer;

  /// No description provided for @detailsOnlyShopkeeper.
  ///
  /// In en, this message translates to:
  /// **'Details only. Nothing is added to your purchase log.'**
  String get detailsOnlyShopkeeper;

  /// No description provided for @ocrErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Offline text recognition failed. Try again or type the batch number manually.'**
  String get ocrErrorGeneric;

  /// No description provided for @verificationErrorDb.
  ///
  /// In en, this message translates to:
  /// **'Offline verification could not access the local alert database. Please retry.'**
  String get verificationErrorDb;

  /// No description provided for @reviewScannedTitle.
  ///
  /// In en, this message translates to:
  /// **'Review scanned details'**
  String get reviewScannedTitle;

  /// No description provided for @onDeviceOcrComplete.
  ///
  /// In en, this message translates to:
  /// **'On-device OCR complete'**
  String get onDeviceOcrComplete;

  /// No description provided for @medicineNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medicineNameLabel;

  /// No description provided for @batchNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch number'**
  String get batchNumberLabel;

  /// No description provided for @mfgDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacturing date (MFG)'**
  String get mfgDateLabel;

  /// No description provided for @expDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (EXP)'**
  String get expDateLabel;

  /// No description provided for @manufacturerLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get manufacturerLabel;

  /// No description provided for @rescan.
  ///
  /// In en, this message translates to:
  /// **'Rescan'**
  String get rescan;

  /// No description provided for @verifyMedicine.
  ///
  /// In en, this message translates to:
  /// **'Verify medicine'**
  String get verifyMedicine;

  /// No description provided for @viewRawOcrText.
  ///
  /// In en, this message translates to:
  /// **'View raw OCR text'**
  String get viewRawOcrText;

  /// No description provided for @noTextCaptured.
  ///
  /// In en, this message translates to:
  /// **'No text captured'**
  String get noTextCaptured;

  /// No description provided for @linesRecognized.
  ///
  /// In en, this message translates to:
  /// **'{count} lines recognized'**
  String linesRecognized(int count);

  /// No description provided for @batchRequiredForVerification.
  ///
  /// In en, this message translates to:
  /// **'Batch number is required for verification.'**
  String get batchRequiredForVerification;

  /// No description provided for @fieldsNeedReview.
  ///
  /// In en, this message translates to:
  /// **'{count} field(s) need manual review before verifying'**
  String fieldsNeedReview(int count);

  /// No description provided for @allFieldsHighConfidence.
  ///
  /// In en, this message translates to:
  /// **'All fields read with high confidence — please confirm'**
  String get allFieldsHighConfidence;

  /// No description provided for @verificationResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification result'**
  String get verificationResultTitle;

  /// No description provided for @doneScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Done / Scan again'**
  String get doneScanAgain;

  /// No description provided for @statusMatch.
  ///
  /// In en, this message translates to:
  /// **'MATCH'**
  String get statusMatch;

  /// No description provided for @statusNearMatch.
  ///
  /// In en, this message translates to:
  /// **'NEAR MATCH'**
  String get statusNearMatch;

  /// No description provided for @statusNotListed.
  ///
  /// In en, this message translates to:
  /// **'NOT LISTED'**
  String get statusNotListed;

  /// No description provided for @statusMatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Matching alert record found — do not use or dispense until verified'**
  String get statusMatchSubtitle;

  /// No description provided for @statusNearMatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Some details resemble an alert record — manual review required'**
  String get statusNearMatchSubtitle;

  /// No description provided for @statusNotListedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'NOT LISTED does NOT mean SAFE or APPROVED'**
  String get statusNotListedSubtitle;

  /// No description provided for @sampleDatasetBadge.
  ///
  /// In en, this message translates to:
  /// **'Sample local dataset — NOT official CDSCO data'**
  String get sampleDatasetBadge;

  /// No description provided for @medicineDetailsChecked.
  ///
  /// In en, this message translates to:
  /// **'Medicine details checked'**
  String get medicineDetailsChecked;

  /// No description provided for @matchingInformation.
  ///
  /// In en, this message translates to:
  /// **'Matching information'**
  String get matchingInformation;

  /// No description provided for @alertRecordSource.
  ///
  /// In en, this message translates to:
  /// **'Alert record source'**
  String get alertRecordSource;

  /// No description provided for @whatResultMeans.
  ///
  /// In en, this message translates to:
  /// **'What this result means'**
  String get whatResultMeans;

  /// No description provided for @recommendedNextSteps.
  ///
  /// In en, this message translates to:
  /// **'Recommended next steps'**
  String get recommendedNextSteps;

  /// No description provided for @roleBasedGuidance.
  ///
  /// In en, this message translates to:
  /// **'Role-based guidance'**
  String get roleBasedGuidance;

  /// No description provided for @notProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// No description provided for @otherPotentialMatches.
  ///
  /// In en, this message translates to:
  /// **'Other potential matches'**
  String get otherPotentialMatches;

  /// No description provided for @audioAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio alert'**
  String get audioAlertTitle;

  /// No description provided for @audioPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get audioPlay;

  /// No description provided for @audioPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioPause;

  /// No description provided for @audioStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get audioStop;

  /// No description provided for @audioReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get audioReplay;

  /// No description provided for @audioPlaying.
  ///
  /// In en, this message translates to:
  /// **'Reading result aloud...'**
  String get audioPlaying;

  /// No description provided for @audioPaused.
  ///
  /// In en, this message translates to:
  /// **'Audio paused'**
  String get audioPaused;

  /// No description provided for @audioStopped.
  ///
  /// In en, this message translates to:
  /// **'Tap Play to hear the result and next steps.'**
  String get audioStopped;

  /// No description provided for @dbStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Alert Database Status'**
  String get dbStatusTitle;

  /// No description provided for @dbCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get dbCheckUpdates;

  /// No description provided for @dbCheckingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates...'**
  String get dbCheckingUpdates;

  /// No description provided for @dbIncompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Incomplete — Sample data only'**
  String get dbIncompleteLabel;

  /// No description provided for @dbOutdatedLabel.
  ///
  /// In en, this message translates to:
  /// **'Outdated — Update recommended'**
  String get dbOutdatedLabel;

  /// No description provided for @dbOfficialLoadedLabel.
  ///
  /// In en, this message translates to:
  /// **'Official data loaded'**
  String get dbOfficialLoadedLabel;

  /// No description provided for @dbOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get dbOnline;

  /// No description provided for @dbOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get dbOffline;

  /// No description provided for @dbChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get dbChecking;

  /// No description provided for @dbUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get dbUnknown;

  /// No description provided for @dbTotalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total alert records'**
  String get dbTotalRecords;

  /// No description provided for @dbCoveragePeriod.
  ///
  /// In en, this message translates to:
  /// **'Coverage period'**
  String get dbCoveragePeriod;

  /// No description provided for @dbLastUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last update'**
  String get dbLastUpdate;

  /// No description provided for @dbDatasetVersion.
  ///
  /// In en, this message translates to:
  /// **'Dataset version'**
  String get dbDatasetVersion;

  /// No description provided for @dbLastAttempt.
  ///
  /// In en, this message translates to:
  /// **'Last attempt status'**
  String get dbLastAttempt;

  /// No description provided for @searchAlertsLabel.
  ///
  /// In en, this message translates to:
  /// **'Search medicine, batch, manufacturer, or state'**
  String get searchAlertsLabel;

  /// No description provided for @searchAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'Type medicine name, batch, or state...'**
  String get searchAlertsHint;

  /// No description provided for @colMedicineSource.
  ///
  /// In en, this message translates to:
  /// **'Medicine / Source'**
  String get colMedicineSource;

  /// No description provided for @colBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch'**
  String get colBatch;

  /// No description provided for @colCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get colCategory;

  /// No description provided for @noMatchingAlerts.
  ///
  /// In en, this message translates to:
  /// **'No matching records in the local offline database.'**
  String get noMatchingAlerts;

  /// No description provided for @openOriginalPdf.
  ///
  /// In en, this message translates to:
  /// **'Open original PDF'**
  String get openOriginalPdf;

  /// No description provided for @noPdfBundled.
  ///
  /// In en, this message translates to:
  /// **'No original PDF bundled in assets yet.'**
  String get noPdfBundled;

  /// No description provided for @alertStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification status'**
  String get alertStatusLabel;

  /// No description provided for @alertTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Alert type'**
  String get alertTypeLabel;

  /// No description provided for @allergyFlagLabel.
  ///
  /// In en, this message translates to:
  /// **'Allergy flag'**
  String get allergyFlagLabel;

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @supplierLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplierLabel;

  /// No description provided for @selectExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Select expiry date'**
  String get selectExpiryDate;

  /// No description provided for @saveMedicine.
  ///
  /// In en, this message translates to:
  /// **'Save medicine'**
  String get saveMedicine;

  /// No description provided for @savePurchase.
  ///
  /// In en, this message translates to:
  /// **'Save purchase'**
  String get savePurchase;

  /// No description provided for @addAllergy.
  ///
  /// In en, this message translates to:
  /// **'Add allergy'**
  String get addAllergy;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get submitRequest;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @inventoryDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine inventory & expiry'**
  String get inventoryDashboardTitle;

  /// No description provided for @inventoryTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get inventoryTabAll;

  /// No description provided for @inventoryTabExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring ≤ 30d'**
  String get inventoryTabExpiringSoon;

  /// No description provided for @inventoryTabExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get inventoryTabExpired;

  /// No description provided for @inventoryTabUnknown.
  ///
  /// In en, this message translates to:
  /// **'No expiry'**
  String get inventoryTabUnknown;

  /// No description provided for @expiryStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiryStatusExpired;

  /// No description provided for @expiryStatusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get expiryStatusExpiringSoon;

  /// No description provided for @expiryStatusSafeRange.
  ///
  /// In en, this message translates to:
  /// **'Over 30 days left'**
  String get expiryStatusSafeRange;

  /// No description provided for @expiryStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown expiry'**
  String get expiryStatusUnknown;

  /// No description provided for @expirySafetyDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An expiry date more than 30 days away does NOT guarantee that a medicine is safe, genuine, or approved. Always verify batch alerts and packaging.'**
  String get expirySafetyDisclaimer;

  /// No description provided for @expiryDaysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Expires today} =1{1 day left} other{{count} days left}}'**
  String expiryDaysRemaining(int count);

  /// No description provided for @expiryDaysOverdue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Expired 1 day ago} other{Expired {count} days ago}}'**
  String expiryDaysOverdue(int count);

  /// No description provided for @expiryDateNotSet.
  ///
  /// In en, this message translates to:
  /// **'No expiry date recorded'**
  String get expiryDateNotSet;

  /// No description provided for @expiryDateAdded.
  ///
  /// In en, this message translates to:
  /// **'Added on {date}'**
  String expiryDateAdded(String date);

  /// No description provided for @expirySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search medicine, batch, manufacturer, or supplier...'**
  String get expirySearchHint;

  /// No description provided for @expiryEmptyInventory.
  ///
  /// In en, this message translates to:
  /// **'No medicines saved in your offline inventory yet.'**
  String get expiryEmptyInventory;

  /// No description provided for @expiryEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No medicines match this filter.'**
  String get expiryEmptyFiltered;

  /// No description provided for @expiryAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get expiryAddMedicine;

  /// No description provided for @expiryEditMedicine.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine'**
  String get expiryEditMedicine;

  /// No description provided for @expiryDeleteMedicine.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get expiryDeleteMedicine;

  /// No description provided for @expiryDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete medicine?'**
  String get expiryDeleteConfirmTitle;

  /// No description provided for @expiryDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {medicine} ({batch}) from inventory and cancel its pending expiry reminders?'**
  String expiryDeleteConfirmBody(String medicine, String batch);

  /// No description provided for @expirySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get expirySaveChanges;

  /// No description provided for @expirySaveToInventory.
  ///
  /// In en, this message translates to:
  /// **'Save to inventory'**
  String get expirySaveToInventory;

  /// No description provided for @expiryMfgDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Manufacturing date (optional)'**
  String get expiryMfgDateOptional;

  /// No description provided for @expiryDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Expiry date (optional)'**
  String get expiryDateOptional;

  /// No description provided for @expirySupplierHint.
  ///
  /// In en, this message translates to:
  /// **'Enter supplier or pharmacy name'**
  String get expirySupplierHint;

  /// No description provided for @expiryOcrPrefillBanner.
  ///
  /// In en, this message translates to:
  /// **'Pre-filled from offline OCR scan. Review and correct any field before saving.'**
  String get expiryOcrPrefillBanner;

  /// No description provided for @expirySavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Medicine saved to offline inventory.'**
  String get expirySavedMessage;

  /// No description provided for @expirySavedWithReminders.
  ///
  /// In en, this message translates to:
  /// **'Saved. {count} offline expiry reminder(s) scheduled.'**
  String expirySavedWithReminders(int count);

  /// No description provided for @expiryDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'Medicine removed and pending reminders cancelled.'**
  String get expiryDeletedMessage;

  /// No description provided for @expiryFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get expiryFieldRequired;

  /// No description provided for @expiryInvalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity (1 or more).'**
  String get expiryInvalidQuantity;

  /// No description provided for @expiryInvalidDateOrder.
  ///
  /// In en, this message translates to:
  /// **'Expiry date cannot be earlier than manufacturing date.'**
  String get expiryInvalidDateOrder;

  /// No description provided for @expiryDatePickerClear.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get expiryDatePickerClear;

  /// No description provided for @expiryDatePickerHint.
  ///
  /// In en, this message translates to:
  /// **'Tap calendar to select date'**
  String get expiryDatePickerHint;

  /// No description provided for @expiryNotifCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline expiry notifications'**
  String get expiryNotifCardTitle;

  /// No description provided for @expiryNotifScheduledCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reminder(s) scheduled offline (30d, 7d, expiry day)'**
  String expiryNotifScheduledCount(int count);

  /// No description provided for @expiryNotifPermissionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enable Android notification permission so scheduled expiry reminders can appear.'**
  String get expiryNotifPermissionNeeded;

  /// No description provided for @expiryNotifEnableButton.
  ///
  /// In en, this message translates to:
  /// **'Enable notifications'**
  String get expiryNotifEnableButton;

  /// No description provided for @expiryNotifRescheduleButton.
  ///
  /// In en, this message translates to:
  /// **'Reschedule reminders'**
  String get expiryNotifRescheduleButton;

  /// No description provided for @expiryNotifRescheduledMsg.
  ///
  /// In en, this message translates to:
  /// **'Offline reminders refreshed ({count} scheduled).'**
  String expiryNotifRescheduledMsg(int count);

  /// No description provided for @expiryNotifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Medicine Expiry Reminders'**
  String get expiryNotifChannelName;

  /// No description provided for @expiryNotifChannelDesc.
  ///
  /// In en, this message translates to:
  /// **'Offline alerts 30 days, 7 days, and on the day a medicine expires.'**
  String get expiryNotifChannelDesc;

  /// No description provided for @expiryNotifTitle30.
  ///
  /// In en, this message translates to:
  /// **'Expiry in 30 days: {medicine}'**
  String expiryNotifTitle30(String medicine);

  /// No description provided for @expiryNotifBody30.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} expires on {date} (30 days remaining). Check stock and plan replacement.'**
  String expiryNotifBody30(String batch, String date);

  /// No description provided for @expiryNotifTitle7.
  ///
  /// In en, this message translates to:
  /// **'Expiring in 7 days: {medicine}'**
  String expiryNotifTitle7(String medicine);

  /// No description provided for @expiryNotifBody7.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} expires on {date} (7 days left). Review before dispensing or using.'**
  String expiryNotifBody7(String batch, String date);

  /// No description provided for @expiryNotifTitle0.
  ///
  /// In en, this message translates to:
  /// **'Expired today: {medicine}'**
  String expiryNotifTitle0(String medicine);

  /// No description provided for @expiryNotifBody0.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch} reaches expiry today ({date}). Do not dispense or use expired medicine.'**
  String expiryNotifBody0(String batch, String date);

  /// No description provided for @expirySavedSuppliersHint.
  ///
  /// In en, this message translates to:
  /// **'Saved suppliers:'**
  String get expirySavedSuppliersHint;

  /// No description provided for @expiryClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get expiryClear;

  /// No description provided for @expiryNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get expiryNotesOptional;

  /// No description provided for @expiryVerificationAlertBadge.
  ///
  /// In en, this message translates to:
  /// **'Alert check: {status}'**
  String expiryVerificationAlertBadge(String status);

  /// No description provided for @expiryNoAlertInLocalDb.
  ///
  /// In en, this message translates to:
  /// **'Not listed in local alert DB'**
  String get expiryNoAlertInLocalDb;

  /// No description provided for @expiryScanWithOcr.
  ///
  /// In en, this message translates to:
  /// **'Scan with OCR'**
  String get expiryScanWithOcr;

  /// No description provided for @expiryDateAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'Date added to inventory'**
  String get expiryDateAddedLabel;

  /// No description provided for @expirySupplyDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Date of supply (optional)'**
  String get expirySupplyDateOptional;

  /// No description provided for @supplierDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Supplier risk monitoring'**
  String get supplierDashboardTitle;

  /// No description provided for @supplierStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get supplierStatTotal;

  /// No description provided for @supplierStatAlertMatches.
  ///
  /// In en, this message translates to:
  /// **'Alert matches'**
  String get supplierStatAlertMatches;

  /// No description provided for @supplierStatAffectedBatches.
  ///
  /// In en, this message translates to:
  /// **'Affected batches'**
  String get supplierStatAffectedBatches;

  /// No description provided for @supplierStatInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient info'**
  String get supplierStatInsufficient;

  /// No description provided for @supplierFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get supplierFilterAll;

  /// No description provided for @supplierFilterAlertMatches.
  ///
  /// In en, this message translates to:
  /// **'Alert matches'**
  String get supplierFilterAlertMatches;

  /// No description provided for @supplierFilterNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts found'**
  String get supplierFilterNoAlerts;

  /// No description provided for @supplierFilterInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient info'**
  String get supplierFilterInsufficient;

  /// No description provided for @supplierStatusAlertMatch.
  ///
  /// In en, this message translates to:
  /// **'Official alert match found'**
  String get supplierStatusAlertMatch;

  /// No description provided for @supplierStatusNoAlerts.
  ///
  /// In en, this message translates to:
  /// **'No matching official alerts'**
  String get supplierStatusNoAlerts;

  /// No description provided for @supplierStatusInsufficient.
  ///
  /// In en, this message translates to:
  /// **'Insufficient info'**
  String get supplierStatusInsufficient;

  /// No description provided for @supplierStatusAlertExplain.
  ///
  /// In en, this message translates to:
  /// **'One or more medicine batches linked to this supplier match an official alert record. Do not assume other batches are affected, and do not treat this alone as proof of fraud.'**
  String get supplierStatusAlertExplain;

  /// No description provided for @supplierStatusNoAlertsExplain.
  ///
  /// In en, this message translates to:
  /// **'No matching official alert records were found in the currently available offline database. This does NOT establish supplier reliability or guarantee medicine safety.'**
  String get supplierStatusNoAlertsExplain;

  /// No description provided for @supplierStatusInsufficientExplain.
  ///
  /// In en, this message translates to:
  /// **'There is insufficient linked medicine or official alert data to assess this supplier. Add supplied medicine batches or import official CDSCO alert records.'**
  String get supplierStatusInsufficientExplain;

  /// No description provided for @supplierTransparencyBanner.
  ///
  /// In en, this message translates to:
  /// **'Indicators reflect ONLY locally available official alert records and linked batches. No fake risk scores are generated, and zero matches does NOT confirm supplier reliability.'**
  String get supplierTransparencyBanner;

  /// No description provided for @supplierAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add supplier'**
  String get supplierAddButton;

  /// No description provided for @supplierEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit supplier'**
  String get supplierEditButton;

  /// No description provided for @supplierSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save supplier'**
  String get supplierSaveButton;

  /// No description provided for @supplierNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplier name'**
  String get supplierNameLabel;

  /// No description provided for @supplierNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Wholesale distributor name'**
  String get supplierNameHint;

  /// No description provided for @supplierNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter supplier name.'**
  String get supplierNameRequired;

  /// No description provided for @supplierPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Contact number (optional)'**
  String get supplierPhoneOptional;

  /// No description provided for @supplierPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Phone number or contact info'**
  String get supplierPhoneHint;

  /// No description provided for @supplierAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get supplierAddressOptional;

  /// No description provided for @supplierAddressHint.
  ///
  /// In en, this message translates to:
  /// **'City, area, or street'**
  String get supplierAddressHint;

  /// No description provided for @supplierRefIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference / license ID (optional)'**
  String get supplierRefIdOptional;

  /// No description provided for @supplierRefIdHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. GST, DL, or internal ID'**
  String get supplierRefIdHint;

  /// No description provided for @supplierSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search supplier name, contact, or ID...'**
  String get supplierSearchHint;

  /// No description provided for @supplierSavedMsg.
  ///
  /// In en, this message translates to:
  /// **'Supplier details saved offline.'**
  String get supplierSavedMsg;

  /// No description provided for @supplierEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No suppliers registered yet.'**
  String get supplierEmptyTitle;

  /// No description provided for @supplierEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a supplier to link supplied medicine batches and monitor matches against official alert records.'**
  String get supplierEmptyBody;

  /// No description provided for @supplierEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No suppliers match this search or filter.'**
  String get supplierEmptyFiltered;

  /// No description provided for @supplierMedicinesSupplied.
  ///
  /// In en, this message translates to:
  /// **'Medicines supplied ({count})'**
  String supplierMedicinesSupplied(int count);

  /// No description provided for @supplierNoMedicinesLinked.
  ///
  /// In en, this message translates to:
  /// **'No medicine batches linked to this supplier yet.'**
  String get supplierNoMedicinesLinked;

  /// No description provided for @supplierOfficialAlertMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Matching official alert evidence'**
  String get supplierOfficialAlertMatchesTitle;

  /// No description provided for @supplierAlertWarningText.
  ///
  /// In en, this message translates to:
  /// **'Warning: A medicine supplied by this supplier matches an official alert record.'**
  String get supplierAlertWarningText;

  /// No description provided for @supplierAffectedBatchesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 affected batch} other{{count} affected batches}}'**
  String supplierAffectedBatchesCount(int count);

  /// No description provided for @supplierSupplyDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Supplied on: {date}'**
  String supplierSupplyDateLabel(String date);

  /// No description provided for @supplierSourceRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Source document'**
  String get supplierSourceRefLabel;

  /// No description provided for @supplierUnknownSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicines with unknown supplier ({count})'**
  String supplierUnknownSectionTitle(int count);

  /// No description provided for @supplierUnknownSectionHint.
  ///
  /// In en, this message translates to:
  /// **'These saved medicines are not linked to a registered supplier yet. Edit a medicine in Inventory to assign one.'**
  String get supplierUnknownSectionHint;

  /// No description provided for @supplierViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get supplierViewDetails;

  /// No description provided for @supplierNoOfficialDbNotice.
  ///
  /// In en, this message translates to:
  /// **'No official CDSCO alert records are imported yet, so supplier indicators show Insufficient info until official data is loaded.'**
  String get supplierNoOfficialDbNotice;

  /// No description provided for @historyScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification history & reports'**
  String get historyScreenTitle;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search medicine name or batch number...'**
  String get historySearchHint;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historySortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get historySortNewest;

  /// No description provided for @historySortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get historySortOldest;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No verification records saved yet.'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Completed medicine checks will appear here automatically and remain available offline.'**
  String get historyEmptyBody;

  /// No description provided for @historyEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No verification records match this search or filter.'**
  String get historyEmptyFiltered;

  /// No description provided for @historyErrorLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load offline verification history.'**
  String get historyErrorLoad;

  /// No description provided for @historyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification report'**
  String get historyReportTitle;

  /// No description provided for @historyVerifiedAt.
  ///
  /// In en, this message translates to:
  /// **'Verification date & time'**
  String get historyVerifiedAt;

  /// No description provided for @historyMedicineDetailsSection.
  ///
  /// In en, this message translates to:
  /// **'Medicine details'**
  String get historyMedicineDetailsSection;

  /// No description provided for @historyOcrSection.
  ///
  /// In en, this message translates to:
  /// **'Extracted OCR text'**
  String get historyOcrSection;

  /// No description provided for @historyNoOcrCaptured.
  ///
  /// In en, this message translates to:
  /// **'No raw OCR text captured (manual entry).'**
  String get historyNoOcrCaptured;

  /// No description provided for @historyStatusExplanationSection.
  ///
  /// In en, this message translates to:
  /// **'Status & explanation'**
  String get historyStatusExplanationSection;

  /// No description provided for @historyExplainMatch.
  ///
  /// In en, this message translates to:
  /// **'MATCH: A corresponding official alert record was found in the available local alert database. Verify the packaging carefully and do not dispense or use until reviewed.'**
  String get historyExplainMatch;

  /// No description provided for @historyExplainNearMatch.
  ///
  /// In en, this message translates to:
  /// **'NEAR MATCH: Some details resemble an alert record, but the evidence is insufficient for a definitive match. Manual review by a pharmacist or official source is required.'**
  String get historyExplainNearMatch;

  /// No description provided for @historyExplainNotListed.
  ///
  /// In en, this message translates to:
  /// **'NOT LISTED: No corresponding record was found in the currently available alert database. This does NOT establish that the medicine is safe, genuine, or approved.'**
  String get historyExplainNotListed;

  /// No description provided for @historyOfficialAlertSection.
  ///
  /// In en, this message translates to:
  /// **'Official alert reference'**
  String get historyOfficialAlertSection;

  /// No description provided for @historySourceOrganisation.
  ///
  /// In en, this message translates to:
  /// **'Source organisation'**
  String get historySourceOrganisation;

  /// No description provided for @historyPublicationDate.
  ///
  /// In en, this message translates to:
  /// **'Publication date'**
  String get historyPublicationDate;

  /// No description provided for @historyLastAlertDbUpdate.
  ///
  /// In en, this message translates to:
  /// **'Last alert database update'**
  String get historyLastAlertDbUpdate;

  /// No description provided for @historyNoAlertUpdateRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not yet updated with official records'**
  String get historyNoAlertUpdateRecorded;

  /// No description provided for @historyDatasetVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Dataset version'**
  String get historyDatasetVersionLabel;

  /// No description provided for @historySampleAlertNotice.
  ///
  /// In en, this message translates to:
  /// **'Matched against bundled sample data — NOT an official CDSCO publication.'**
  String get historySampleAlertNotice;

  /// No description provided for @historyExportPdfButton.
  ///
  /// In en, this message translates to:
  /// **'Export & share PDF report'**
  String get historyExportPdfButton;

  /// No description provided for @historyExportingPdf.
  ///
  /// In en, this message translates to:
  /// **'Generating PDF...'**
  String get historyExportingPdf;

  /// No description provided for @historyPdfError.
  ///
  /// In en, this message translates to:
  /// **'Could not generate or share the PDF report. Please retry.'**
  String get historyPdfError;

  /// No description provided for @historyPdfDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Informational record generated by MediGuard. This report is NOT a certificate of medicine safety, authenticity, quality, or regulatory approval.'**
  String get historyPdfDisclaimer;

  /// No description provided for @historyPdfFontFallbackNote.
  ///
  /// In en, this message translates to:
  /// **'PDF text uses English labels because a Devanagari TrueType font is not bundled in assets/fonts/.'**
  String get historyPdfFontFallbackNote;

  /// No description provided for @historyTotalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total checks: {count}'**
  String historyTotalRecords(int count);

  /// No description provided for @historyViewReport.
  ///
  /// In en, this message translates to:
  /// **'View report'**
  String get historyViewReport;

  /// No description provided for @historyDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete report?'**
  String get historyDeleteTitle;

  /// No description provided for @historyDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove this verification record for {batch} from offline history?'**
  String historyDeleteBody(String batch);

  /// No description provided for @historyDeletedMsg.
  ///
  /// In en, this message translates to:
  /// **'Verification record deleted.'**
  String get historyDeletedMsg;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonUrl.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get commonUrl;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get commonCollapse;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get commonRestore;

  /// No description provided for @commonNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get commonNotSet;

  /// No description provided for @commonNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not listed'**
  String get commonNotListed;

  /// No description provided for @commonNoneProvided.
  ///
  /// In en, this message translates to:
  /// **'None provided'**
  String get commonNoneProvided;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'This feature is planned for a future update. Core offline verification features remain available.'**
  String get comingSoonBody;

  /// No description provided for @dbLastErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Last error: {error}'**
  String dbLastErrorLabel(String error);

  /// No description provided for @pdfReviewScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Review PDF Alert Import'**
  String get pdfReviewScreenTitle;

  /// No description provided for @pdfImportBtnLabel.
  ///
  /// In en, this message translates to:
  /// **'Import Official CDSCO PDF'**
  String get pdfImportBtnLabel;

  /// No description provided for @pdfImportingDefault.
  ///
  /// In en, this message translates to:
  /// **'Importing PDF...'**
  String get pdfImportingDefault;

  /// No description provided for @pdfOpeningPicker.
  ///
  /// In en, this message translates to:
  /// **'Opening file picker...'**
  String get pdfOpeningPicker;

  /// No description provided for @pdfImportFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'PDF import failed. Existing offline records were preserved. ({error})'**
  String pdfImportFailedMsg(String error);

  /// No description provided for @pdfUpdateFailedMsg.
  ///
  /// In en, this message translates to:
  /// **'Update check failed. Existing offline records were preserved. ({error})'**
  String pdfUpdateFailedMsg(String error);

  /// No description provided for @pdfImportedFeedback.
  ///
  /// In en, this message translates to:
  /// **'PDF imported: {added} added, {duplicates} duplicate(s), {invalid} invalid/failed.'**
  String pdfImportedFeedback(int added, int duplicates, int invalid);

  /// No description provided for @pdfSummaryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF Import Summary'**
  String get pdfSummaryDialogTitle;

  /// No description provided for @pdfSummaryTotalDetected.
  ///
  /// In en, this message translates to:
  /// **'Total detected'**
  String get pdfSummaryTotalDetected;

  /// No description provided for @pdfSummaryImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get pdfSummaryImported;

  /// No description provided for @pdfSummaryDuplicatesSkipped.
  ///
  /// In en, this message translates to:
  /// **'Duplicates skipped'**
  String get pdfSummaryDuplicatesSkipped;

  /// No description provided for @pdfSummaryInvalidFailed.
  ///
  /// In en, this message translates to:
  /// **'Invalid / failed'**
  String get pdfSummaryInvalidFailed;

  /// No description provided for @pdfSummaryNeedsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Needs correction'**
  String get pdfSummaryNeedsCorrection;

  /// No description provided for @pdfSummarySource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get pdfSummarySource;

  /// No description provided for @pdfSummaryIssuingOrg.
  ///
  /// In en, this message translates to:
  /// **'Issuing org'**
  String get pdfSummaryIssuingOrg;

  /// No description provided for @pdfSummaryReportingMonth.
  ///
  /// In en, this message translates to:
  /// **'Reporting month'**
  String get pdfSummaryReportingMonth;

  /// No description provided for @pdfSummaryPublicationDate.
  ///
  /// In en, this message translates to:
  /// **'Publication date'**
  String get pdfSummaryPublicationDate;

  /// No description provided for @pdfSummarySourceUrl.
  ///
  /// In en, this message translates to:
  /// **'Source URL'**
  String get pdfSummarySourceUrl;

  /// No description provided for @pdfSummaryTrustStatus.
  ///
  /// In en, this message translates to:
  /// **'Trust status'**
  String get pdfSummaryTrustStatus;

  /// No description provided for @pdfSummaryOfficialTrust.
  ///
  /// In en, this message translates to:
  /// **'Official regulator PDF'**
  String get pdfSummaryOfficialTrust;

  /// No description provided for @pdfSummaryUnverifiedTrust.
  ///
  /// In en, this message translates to:
  /// **'Unverified / sample import'**
  String get pdfSummaryUnverifiedTrust;

  /// No description provided for @pdfParserNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Parser Notes'**
  String get pdfParserNotesTitle;

  /// No description provided for @pdfMetaSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Source & Reporting Metadata'**
  String get pdfMetaSectionTitle;

  /// No description provided for @pdfMetaSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fields found in the PDF are pre-filled. Missing fields stay blank — update only what you confirm.'**
  String get pdfMetaSectionSubtitle;

  /// No description provided for @pdfAutoDetectedBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto-detected'**
  String get pdfAutoDetectedBadge;

  /// No description provided for @pdfMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get pdfMonthLabel;

  /// No description provided for @pdfYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get pdfYearLabel;

  /// No description provided for @pdfStoredAs.
  ///
  /// In en, this message translates to:
  /// **'Stored as: {month}'**
  String pdfStoredAs(String month);

  /// No description provided for @pdfMonthNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Not detected — select month and year if known.'**
  String get pdfMonthNotDetected;

  /// No description provided for @pdfMonthPartialError.
  ///
  /// In en, this message translates to:
  /// **'Select both month and year, or leave both unset.'**
  String get pdfMonthPartialError;

  /// No description provided for @pdfPubDateHint.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get pdfPubDateHint;

  /// No description provided for @pdfPubDateSelectedHelper.
  ///
  /// In en, this message translates to:
  /// **'Selected: {date} (tap calendar to change)'**
  String pdfPubDateSelectedHelper(String date);

  /// No description provided for @pdfPubDateOptionalHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional · tap calendar or enter YYYY-MM-DD'**
  String get pdfPubDateOptionalHelper;

  /// No description provided for @pdfPubDateFormatError.
  ///
  /// In en, this message translates to:
  /// **'Use YYYY-MM-DD, DD/MM/YYYY, or pick a date.'**
  String get pdfPubDateFormatError;

  /// No description provided for @pdfPubDateFixError.
  ///
  /// In en, this message translates to:
  /// **'Please fix the publication date format before importing.'**
  String get pdfPubDateFixError;

  /// No description provided for @pdfPickPubDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick publication date'**
  String get pdfPickPubDateTooltip;

  /// No description provided for @pdfClearPubDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear publication date'**
  String get pdfClearPubDateTooltip;

  /// No description provided for @pdfDefaultCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Default category'**
  String get pdfDefaultCategoryLabel;

  /// No description provided for @pdfSourceOrgLabel.
  ///
  /// In en, this message translates to:
  /// **'Source organisation'**
  String get pdfSourceOrgLabel;

  /// No description provided for @pdfSourceOrgHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. CDSCO, Maharashtra FDA'**
  String get pdfSourceOrgHint;

  /// No description provided for @pdfSourceOrgAutoHelper.
  ///
  /// In en, this message translates to:
  /// **'Auto-detected from PDF'**
  String get pdfSourceOrgAutoHelper;

  /// No description provided for @pdfSourceOrgOptionalHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional · edit manually if known'**
  String get pdfSourceOrgOptionalHelper;

  /// No description provided for @pdfDocSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Document source'**
  String get pdfDocSourceLabel;

  /// No description provided for @pdfDocSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Official document name or PDF filename'**
  String get pdfDocSourceHint;

  /// No description provided for @pdfDocSourceHelper.
  ///
  /// In en, this message translates to:
  /// **'Supports long titles and filenames (multiple lines).'**
  String get pdfDocSourceHelper;

  /// No description provided for @pdfSourceUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Official source URL'**
  String get pdfSourceUrlLabel;

  /// No description provided for @pdfSourceUrlHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional · HTTPS only · full URL is preserved.'**
  String get pdfSourceUrlHelper;

  /// No description provided for @pdfClearUrlTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear URL'**
  String get pdfClearUrlTooltip;

  /// No description provided for @pdfUrlSpacesError.
  ///
  /// In en, this message translates to:
  /// **'URL must not contain spaces.'**
  String get pdfUrlSpacesError;

  /// No description provided for @pdfUrlInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid URL (e.g. https://cdsco.gov.in/...).'**
  String get pdfUrlInvalidError;

  /// No description provided for @pdfUrlHttpsOnlyError.
  ///
  /// In en, this message translates to:
  /// **'Only HTTPS URLs are allowed (must start with https://).'**
  String get pdfUrlHttpsOnlyError;

  /// No description provided for @pdfUrlDomainError.
  ///
  /// In en, this message translates to:
  /// **'URL domain looks incomplete (e.g. cdsco.gov.in).'**
  String get pdfUrlDomainError;

  /// No description provided for @pdfConfirmOfficialTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this is an official CDSCO / regulator PDF'**
  String get pdfConfirmOfficialTitle;

  /// No description provided for @pdfConfirmOfficialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unchecked imports are labeled as unverified/sample data.'**
  String get pdfConfirmOfficialSubtitle;

  /// No description provided for @pdfNeedsCorrectionHeading.
  ///
  /// In en, this message translates to:
  /// **'Needs Manual Correction ({count})'**
  String pdfNeedsCorrectionHeading(int count);

  /// No description provided for @pdfNeedsCorrectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Uncertain or incomplete records are unchecked by default and will NOT be imported unless you review and select them. Never invent a missing batch number.'**
  String get pdfNeedsCorrectionSubtitle;

  /// No description provided for @pdfExtractedHeading.
  ///
  /// In en, this message translates to:
  /// **'Extracted Alert Records ({selected} / {total} selected)'**
  String pdfExtractedHeading(int selected, int total);

  /// No description provided for @pdfExtractedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap Edit to correct any field, or Remove to exclude an invalid record.'**
  String get pdfExtractedSubtitle;

  /// No description provided for @pdfDuplicatesHeading.
  ///
  /// In en, this message translates to:
  /// **'Duplicates Skipped ({count})'**
  String pdfDuplicatesHeading(int count);

  /// No description provided for @pdfFailedHeading.
  ///
  /// In en, this message translates to:
  /// **'Failed / Unparseable Rows ({count})'**
  String pdfFailedHeading(int count);

  /// No description provided for @pdfStatDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected'**
  String get pdfStatDetected;

  /// No description provided for @pdfStatReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get pdfStatReady;

  /// No description provided for @pdfStatDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get pdfStatDuplicates;

  /// No description provided for @pdfStatNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get pdfStatNeedsReview;

  /// No description provided for @pdfStatFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get pdfStatFailed;

  /// No description provided for @pdfSaveOfflineProgress.
  ///
  /// In en, this message translates to:
  /// **'Saving to offline database...'**
  String get pdfSaveOfflineProgress;

  /// No description provided for @pdfImportCountButton.
  ///
  /// In en, this message translates to:
  /// **'Import {count} record(s) offline'**
  String pdfImportCountButton(int count);

  /// No description provided for @pdfNoRecordsSelectedError.
  ///
  /// In en, this message translates to:
  /// **'No records are selected for import. Include at least one row or cancel.'**
  String get pdfNoRecordsSelectedError;

  /// No description provided for @pdfCommitErrorMsg.
  ///
  /// In en, this message translates to:
  /// **'Could not save records. Existing offline data was preserved. ({error})'**
  String pdfCommitErrorMsg(String error);

  /// No description provided for @pdfLeaveBlankIfUnknown.
  ///
  /// In en, this message translates to:
  /// **'Leave blank if unknown'**
  String get pdfLeaveBlankIfUnknown;

  /// No description provided for @pdfMedNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine / product name'**
  String get pdfMedNameLabel;

  /// No description provided for @pdfBatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch number'**
  String get pdfBatchLabel;

  /// No description provided for @pdfStateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get pdfStateLabel;

  /// No description provided for @pdfManufacturerLabel.
  ///
  /// In en, this message translates to:
  /// **'Manufacturer'**
  String get pdfManufacturerLabel;

  /// No description provided for @pdfMfgDateLabel.
  ///
  /// In en, this message translates to:
  /// **'MFG date'**
  String get pdfMfgDateLabel;

  /// No description provided for @pdfExpDateLabel.
  ///
  /// In en, this message translates to:
  /// **'EXP date'**
  String get pdfExpDateLabel;

  /// No description provided for @pdfRemovedRowLabel.
  ///
  /// In en, this message translates to:
  /// **'Removed: {label}'**
  String pdfRemovedRowLabel(String label);

  /// No description provided for @pdfCategoryNsq.
  ///
  /// In en, this message translates to:
  /// **'NSQ'**
  String get pdfCategoryNsq;

  /// No description provided for @pdfCategorySpurious.
  ///
  /// In en, this message translates to:
  /// **'Spurious'**
  String get pdfCategorySpurious;

  /// No description provided for @pdfCategoryMisbranded.
  ///
  /// In en, this message translates to:
  /// **'Misbranded'**
  String get pdfCategoryMisbranded;

  /// No description provided for @alertStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get alertStatTotal;

  /// No description provided for @alertStatIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get alertStatIncomplete;

  /// No description provided for @alertStatSample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get alertStatSample;

  /// No description provided for @alertFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get alertFilterAll;

  /// No description provided for @alertFilterByMonth.
  ///
  /// In en, this message translates to:
  /// **'Filter by reporting month'**
  String get alertFilterByMonth;

  /// No description provided for @alertAllMonths.
  ///
  /// In en, this message translates to:
  /// **'All months'**
  String get alertAllMonths;

  /// No description provided for @alertSearchHintFull.
  ///
  /// In en, this message translates to:
  /// **'Search medicine, batch, manufacturer, category, state...'**
  String get alertSearchHintFull;

  /// No description provided for @alertSafetyNotice.
  ///
  /// In en, this message translates to:
  /// **'Safety notice: NOT LISTED never means SAFE or APPROVED. Always distinguish official NSQ/Spurious records from incomplete or sample entries.'**
  String get alertSafetyNotice;

  /// No description provided for @alertDbStatusError.
  ///
  /// In en, this message translates to:
  /// **'Could not load local alert database status.'**
  String get alertDbStatusError;

  /// No description provided for @alertReadRecordsError.
  ///
  /// In en, this message translates to:
  /// **'Unable to read offline alert records.'**
  String get alertReadRecordsError;

  /// No description provided for @alertBatchNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Batch: Not available'**
  String get alertBatchNotAvailable;

  /// No description provided for @alertBatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch: {batch}'**
  String alertBatchLabel(String batch);

  /// No description provided for @alertCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get alertCategoryLabel;

  /// No description provided for @alertSourceDocLabel.
  ///
  /// In en, this message translates to:
  /// **'Source document'**
  String get alertSourceDocLabel;

  /// No description provided for @alertDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get alertDetailsLabel;

  /// No description provided for @vrAlertType.
  ///
  /// In en, this message translates to:
  /// **'Alert type'**
  String get vrAlertType;

  /// No description provided for @vrAlertDate.
  ///
  /// In en, this message translates to:
  /// **'Alert date'**
  String get vrAlertDate;

  /// No description provided for @vrRecordBatch.
  ///
  /// In en, this message translates to:
  /// **'Record batch'**
  String get vrRecordBatch;

  /// No description provided for @vrRecordMedicine.
  ///
  /// In en, this message translates to:
  /// **'Record medicine'**
  String get vrRecordMedicine;

  /// No description provided for @vrRecordManufacturer.
  ///
  /// In en, this message translates to:
  /// **'Record manufacturer'**
  String get vrRecordManufacturer;

  /// No description provided for @vrNotListedInRecord.
  ///
  /// In en, this message translates to:
  /// **'Not listed in record'**
  String get vrNotListedInRecord;

  /// No description provided for @vrRecordMfg.
  ///
  /// In en, this message translates to:
  /// **'Record MFG'**
  String get vrRecordMfg;

  /// No description provided for @vrRecordExp.
  ///
  /// In en, this message translates to:
  /// **'Record EXP'**
  String get vrRecordExp;

  /// No description provided for @vrRecordStatus.
  ///
  /// In en, this message translates to:
  /// **'Record status'**
  String get vrRecordStatus;

  /// No description provided for @vrIncompleteStatus.
  ///
  /// In en, this message translates to:
  /// **'Incomplete / unverified — confirm manually'**
  String get vrIncompleteStatus;

  /// No description provided for @vrAllergyFlag.
  ///
  /// In en, this message translates to:
  /// **'Allergy flag'**
  String get vrAllergyFlag;

  /// No description provided for @vrAdditionalInfo.
  ///
  /// In en, this message translates to:
  /// **'Additional info'**
  String get vrAdditionalInfo;

  /// No description provided for @vrDatasetFooter.
  ///
  /// In en, this message translates to:
  /// **'Checked offline against {count} local record(s) · Dataset: {version}'**
  String vrDatasetFooter(int count, String version);

  /// No description provided for @vrScannedVsRecord.
  ///
  /// In en, this message translates to:
  /// **'Scanned: {scanned} · Record: {record}'**
  String vrScannedVsRecord(String scanned, String record);

  /// No description provided for @ocrBatchHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. KVR-2409A'**
  String get ocrBatchHint;

  /// No description provided for @ocrMedicineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ceftrilax 250'**
  String get ocrMedicineHint;

  /// No description provided for @ocrDateHint.
  ///
  /// In en, this message translates to:
  /// **'MM/YYYY or DD/MM/YYYY'**
  String get ocrDateHint;

  /// No description provided for @ocrMfgBadge.
  ///
  /// In en, this message translates to:
  /// **'MFG'**
  String get ocrMfgBadge;

  /// No description provided for @ocrExpBadge.
  ///
  /// In en, this message translates to:
  /// **'EXP'**
  String get ocrExpBadge;

  /// No description provided for @custMyMedicinesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No active medicines.'**
  String get custMyMedicinesEmpty;

  /// No description provided for @custMarkFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as finished?'**
  String get custMarkFinishedTitle;

  /// No description provided for @custMarkFinishedBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {medicine} from My medicines?'**
  String custMarkFinishedBody(String medicine);

  /// No description provided for @custFinishedBtn.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get custFinishedBtn;

  /// No description provided for @custAllergyAddLabel.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient or drug group'**
  String get custAllergyAddLabel;

  /// No description provided for @custAllergyHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sulfa drugs'**
  String get custAllergyHint;

  /// No description provided for @custAllergyAddBtn.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get custAllergyAddBtn;

  /// No description provided for @shopPickExpiryRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select an expiry date before saving.'**
  String get shopPickExpiryRequired;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
