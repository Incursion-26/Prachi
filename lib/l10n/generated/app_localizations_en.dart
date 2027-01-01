// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MediGuard';

  @override
  String get appFullTitle => 'Medicine Verification System';

  @override
  String get appSubtitle => 'CDSCO NSQ Batch Check';

  @override
  String get loading => 'Loading...';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get edit => 'Edit';

  @override
  String get close => 'Close';

  @override
  String get logout => 'Logout';

  @override
  String get alerts => 'Alerts';

  @override
  String alertsCount(int count) {
    return 'Alerts ($count)';
  }

  @override
  String get viewAll => 'View all';

  @override
  String get openAlerts => 'Open alerts';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get home => 'Home';

  @override
  String get overview => 'OVERVIEW';

  @override
  String get needsAction => 'NEEDS ACTION';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String latestAlertListLoaded(String version) {
    return 'Latest alert list loaded: $version';
  }

  @override
  String get offlineReady => 'Offline ready';

  @override
  String get languageAndAudioTitle => 'Language & audio alerts';

  @override
  String get selectLanguage => 'App & voice language';

  @override
  String get selectGuidanceRole => 'Guidance role';

  @override
  String get autoReadToggleLabel => 'Auto-read verification result aloud';

  @override
  String get autoReadToggleSubtitle =>
      'Uses offline device voices when available';

  @override
  String get rolePharmacist => 'Pharmacist';

  @override
  String get roleAshaWorker => 'ASHA Worker';

  @override
  String get roleShopkeeper => 'Shopkeeper';

  @override
  String get userRoleVendor => 'Vendor';

  @override
  String get userRoleVendorSubtitle => 'Manufacturer or primary distributor';

  @override
  String get userRoleSupplier => 'Supplier';

  @override
  String get userRoleSupplierSubtitle => 'Wholesale distributor & stockist';

  @override
  String get userRoleShopkeeper => 'Shopkeeper';

  @override
  String get userRoleShopkeeperSubtitle => 'Retail pharmacy or medical store';

  @override
  String get userRoleCustomer => 'Customer';

  @override
  String get userRoleCustomerSubtitle => 'Verify medicines before use';

  @override
  String get whoAreYou => 'Who are you?';

  @override
  String get selectRoleToContinue => 'Select your role to continue';

  @override
  String get backToRoles => 'Back to roles';

  @override
  String get changeRole => 'Change role';

  @override
  String get selectedRole => 'Selected Role';

  @override
  String get signInOrCreateAccount => 'Sign in or create an account';

  @override
  String continueAsRole(String role) {
    return 'Continue as $role to access your portal.';
  }

  @override
  String get login => 'Login';

  @override
  String get registerNewUser => 'Register (New User)';

  @override
  String get register => 'Register';

  @override
  String roleLoginTitle(String role) {
    return '$role Login';
  }

  @override
  String roleRegistrationTitle(String role) {
    return '$role Registration';
  }

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String welcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String helloName(String name) {
    return 'Hello, $name';
  }

  @override
  String signInToRoleAccount(String role) {
    return 'Sign in to your $role account';
  }

  @override
  String get createYourAccount => 'Create your account';

  @override
  String registeringAsRole(String role) {
    return 'Registering as $role';
  }

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get password => 'Password';

  @override
  String get enterPasswordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHint => 'Enter your full name';

  @override
  String get phoneNumber10Digits => 'Phone Number (10 digits)';

  @override
  String get phone => 'Phone';

  @override
  String get passwordMin8 => 'Password (min 8 characters)';

  @override
  String get minimum8CharsHint => 'Minimum 8 characters';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get reenterPasswordHint => 'Re-enter your password';

  @override
  String get demoBadge => 'DEMO';

  @override
  String demoCredentialsFor(String role) {
    return '$role demo credentials:';
  }

  @override
  String get useDemoAccount => 'Use demo account';

  @override
  String get accountCreatedLogin =>
      'Account created! Please login with your credentials.';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get errorEmailEmpty => 'Please enter your email address.';

  @override
  String get errorEmailInvalid => 'Please enter a valid email address.';

  @override
  String get errorPasswordEmpty => 'Please enter your password.';

  @override
  String get errorPasswordMin8 => 'Password must be at least 8 characters.';

  @override
  String get errorConfirmPasswordEmpty => 'Please confirm your password.';

  @override
  String get errorPasswordsMismatch => 'Passwords do not match.';

  @override
  String get errorFullNameEmpty => 'Please enter your full name.';

  @override
  String get errorPhoneEmpty => 'Please enter your 10-digit phone number.';

  @override
  String get errorPhoneInvalid => 'Phone number must be exactly 10 digits.';

  @override
  String get errorNameEmpty => 'Please enter your name.';

  @override
  String get errorAgeInvalid => 'Please enter a valid age.';

  @override
  String get errorCityEmpty => 'Please enter your city.';

  @override
  String get errorShopNameEmpty => 'Please enter shop name.';

  @override
  String get errorOwnerNameEmpty => 'Please enter owner name.';

  @override
  String get errorShopAddressEmpty => 'Please enter shop address.';

  @override
  String get errorBusinessNameEmpty => 'Please enter business name.';

  @override
  String get errorRegionEmpty => 'Please enter region.';

  @override
  String get profileAndSettings => 'Profile and settings';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get shopName => 'Shop name';

  @override
  String get ownerName => 'Owner name';

  @override
  String get shopAddress => 'Shop address';

  @override
  String get name => 'Name';

  @override
  String get age => 'Age';

  @override
  String get city => 'City';

  @override
  String get company => 'Company';

  @override
  String get region => 'Region';

  @override
  String get businessName => 'Business name';

  @override
  String get owner => 'Owner';

  @override
  String rolePortal(String role) {
    return '$role Portal';
  }

  @override
  String get shopkeeperPortal => 'Shopkeeper Portal';

  @override
  String get customerPortal => 'Customer Portal';

  @override
  String get vendorPortal => 'Vendor Portal';

  @override
  String get supplierPortal => 'Supplier Portal';

  @override
  String get menuScanMedicine => 'Scan medicine';

  @override
  String get menuAddPurchase => 'Add purchase';

  @override
  String get menuPurchaseLog => 'Purchase log';

  @override
  String get menuGovAlertList => 'Government alert list';

  @override
  String get menuGovAlertListFull => 'Government alert list (table and PDF)';

  @override
  String get menuSuppliers => 'Suppliers';

  @override
  String get menuExpiryReminders => 'Expiry reminders';

  @override
  String get menuReports => 'Reports';

  @override
  String get menuMyMedicines => 'My medicines';

  @override
  String get menuAddMedicine => 'Add medicine';

  @override
  String get menuMyAllergies => 'My allergies';

  @override
  String get menuScanHistory => 'Scan history';

  @override
  String get menuSupplierRequests => 'Supplier requests';

  @override
  String get menuCompanyAlerts => 'Company alerts';

  @override
  String get menuNotifications => 'Notifications';

  @override
  String get menuCompanyStockLog => 'Company stock log';

  @override
  String get menuRequestMedicines => 'Request medicines';

  @override
  String get menuMyRequests => 'My requests';

  @override
  String get menuAlertList => 'Alert list';

  @override
  String get menuAddStock => 'Add stock';

  @override
  String get menuViewSupplierRequests => 'View supplier requests';

  @override
  String get matchedBatches => 'Matched batches';

  @override
  String get nearMatches => 'Near matches';

  @override
  String get expiringIn30Days => 'Expiring in 30 days';

  @override
  String get supplierWarnings => 'Supplier warnings';

  @override
  String get matchedAndNearMatches => 'Matched and near matches';

  @override
  String get expiringSoon => 'Expiring soon';

  @override
  String get recentScans => 'Recent scans';

  @override
  String get noActiveMedicines => 'No active medicines.';

  @override
  String get markAsFinishedTitle => 'Mark as finished?';

  @override
  String removeFromMyMedicines(String medicine) {
    return 'Remove $medicine from My medicines?';
  }

  @override
  String get finished => 'Finished';

  @override
  String get newRequests => 'New requests';

  @override
  String get accepted => 'Accepted';

  @override
  String get responded => 'Responded';

  @override
  String get noNewRequests => 'No new requests.';

  @override
  String get companyBatchAlerts => 'Company batch alerts';

  @override
  String get companies => 'Companies';

  @override
  String get medicinesInStock => 'Medicines in stock';

  @override
  String get pendingRequests => 'Pending requests';

  @override
  String get stockByCompany => 'Stock by company';

  @override
  String get viewStockLog => 'View stock log';

  @override
  String unitsLeft(int count) {
    return '$count left';
  }

  @override
  String daysLeft(int count) {
    return '$count days left';
  }

  @override
  String unitsCount(int count) {
    return '$count units';
  }

  @override
  String get offlineOcr => 'Offline OCR';

  @override
  String get captureAndScan => 'Capture & scan';

  @override
  String get gallery => 'Gallery';

  @override
  String get packagingAuto => 'Auto';

  @override
  String get packagingStrip => 'Strip';

  @override
  String get packagingBottle => 'Bottle';

  @override
  String get packagingCarton => 'Carton';

  @override
  String alignFrameHint(String format) {
    return 'Align $format inside frame · tap to focus';
  }

  @override
  String get typeOrPasteBatch => 'Or type / paste batch number';

  @override
  String get checkMedicine => 'Check medicine';

  @override
  String get viewDetails => 'View details';

  @override
  String get listen => 'Listen';

  @override
  String get scannedVerifiedDetails => 'Scanned & verified details';

  @override
  String get batchRequiredError => 'Please enter or scan a batch number.';

  @override
  String get startingCamera => 'Starting camera...';

  @override
  String get cameraPermissionRequired =>
      'Camera permission is required to scan medicine packaging.';

  @override
  String get cameraPermissionPermanent =>
      'Camera permission is permanently denied. Enable it in Settings or pick a photo from Gallery.';

  @override
  String get cameraUnavailable =>
      'Camera preview unavailable. Please retry or pick a photo.';

  @override
  String get grantCameraPermission => 'Grant camera permission';

  @override
  String get openAppSettings => 'Open app settings';

  @override
  String get retryCamera => 'Retry camera';

  @override
  String get detailsOnlyCustomer =>
      'Details only. Nothing is saved to My medicines.';

  @override
  String get detailsOnlyShopkeeper =>
      'Details only. Nothing is added to your purchase log.';

  @override
  String get ocrErrorGeneric =>
      'Offline text recognition failed. Try again or type the batch number manually.';

  @override
  String get verificationErrorDb =>
      'Offline verification could not access the local alert database. Please retry.';

  @override
  String get reviewScannedTitle => 'Review scanned details';

  @override
  String get onDeviceOcrComplete => 'On-device OCR complete';

  @override
  String get medicineNameLabel => 'Medicine name';

  @override
  String get batchNumberLabel => 'Batch number';

  @override
  String get mfgDateLabel => 'Manufacturing date (MFG)';

  @override
  String get expDateLabel => 'Expiry date (EXP)';

  @override
  String get manufacturerLabel => 'Manufacturer';

  @override
  String get rescan => 'Rescan';

  @override
  String get verifyMedicine => 'Verify medicine';

  @override
  String get viewRawOcrText => 'View raw OCR text';

  @override
  String get noTextCaptured => 'No text captured';

  @override
  String linesRecognized(int count) {
    return '$count lines recognized';
  }

  @override
  String get batchRequiredForVerification =>
      'Batch number is required for verification.';

  @override
  String fieldsNeedReview(int count) {
    return '$count field(s) need manual review before verifying';
  }

  @override
  String get allFieldsHighConfidence =>
      'All fields read with high confidence — please confirm';

  @override
  String get verificationResultTitle => 'Verification result';

  @override
  String get doneScanAgain => 'Done / Scan again';

  @override
  String get statusMatch => 'MATCH';

  @override
  String get statusNearMatch => 'NEAR MATCH';

  @override
  String get statusNotListed => 'NOT LISTED';

  @override
  String get statusMatchSubtitle =>
      'Matching alert record found — do not use or dispense until verified';

  @override
  String get statusNearMatchSubtitle =>
      'Some details resemble an alert record — manual review required';

  @override
  String get statusNotListedSubtitle =>
      'NOT LISTED does NOT mean SAFE or APPROVED';

  @override
  String get sampleDatasetBadge =>
      'Sample local dataset — NOT official CDSCO data';

  @override
  String get medicineDetailsChecked => 'Medicine details checked';

  @override
  String get matchingInformation => 'Matching information';

  @override
  String get alertRecordSource => 'Alert record source';

  @override
  String get whatResultMeans => 'What this result means';

  @override
  String get recommendedNextSteps => 'Recommended next steps';

  @override
  String get roleBasedGuidance => 'Role-based guidance';

  @override
  String get notProvided => 'Not provided';

  @override
  String get otherPotentialMatches => 'Other potential matches';

  @override
  String get audioAlertTitle => 'Audio alert';

  @override
  String get audioPlay => 'Play';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioStop => 'Stop';

  @override
  String get audioReplay => 'Replay';

  @override
  String get audioPlaying => 'Reading result aloud...';

  @override
  String get audioPaused => 'Audio paused';

  @override
  String get audioStopped => 'Tap Play to hear the result and next steps.';

  @override
  String get dbStatusTitle => 'Offline Alert Database Status';

  @override
  String get dbCheckUpdates => 'Check for updates';

  @override
  String get dbCheckingUpdates => 'Checking for updates...';

  @override
  String get dbIncompleteLabel => 'Incomplete — Sample data only';

  @override
  String get dbOutdatedLabel => 'Outdated — Update recommended';

  @override
  String get dbOfficialLoadedLabel => 'Official data loaded';

  @override
  String get dbOnline => 'Online';

  @override
  String get dbOffline => 'Offline';

  @override
  String get dbChecking => 'Checking...';

  @override
  String get dbUnknown => 'Unknown';

  @override
  String get dbTotalRecords => 'Total alert records';

  @override
  String get dbCoveragePeriod => 'Coverage period';

  @override
  String get dbLastUpdate => 'Last update';

  @override
  String get dbDatasetVersion => 'Dataset version';

  @override
  String get dbLastAttempt => 'Last attempt status';

  @override
  String get searchAlertsLabel =>
      'Search medicine, batch, manufacturer, or state';

  @override
  String get searchAlertsHint => 'Type medicine name, batch, or state...';

  @override
  String get colMedicineSource => 'Medicine / Source';

  @override
  String get colBatch => 'Batch';

  @override
  String get colCategory => 'Category';

  @override
  String get noMatchingAlerts =>
      'No matching records in the local offline database.';

  @override
  String get openOriginalPdf => 'Open original PDF';

  @override
  String get noPdfBundled => 'No original PDF bundled in assets yet.';

  @override
  String get alertStatusLabel => 'Verification status';

  @override
  String get alertTypeLabel => 'Alert type';

  @override
  String get allergyFlagLabel => 'Allergy flag';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String get selectExpiryDate => 'Select expiry date';

  @override
  String get saveMedicine => 'Save medicine';

  @override
  String get savePurchase => 'Save purchase';

  @override
  String get addAllergy => 'Add allergy';

  @override
  String get submitRequest => 'Submit request';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get inventoryDashboardTitle => 'Medicine inventory & expiry';

  @override
  String get inventoryTabAll => 'All';

  @override
  String get inventoryTabExpiringSoon => 'Expiring ≤ 30d';

  @override
  String get inventoryTabExpired => 'Expired';

  @override
  String get inventoryTabUnknown => 'No expiry';

  @override
  String get expiryStatusExpired => 'Expired';

  @override
  String get expiryStatusExpiringSoon => 'Expiring soon';

  @override
  String get expiryStatusSafeRange => 'Over 30 days left';

  @override
  String get expiryStatusUnknown => 'Unknown expiry';

  @override
  String get expirySafetyDisclaimer =>
      'An expiry date more than 30 days away does NOT guarantee that a medicine is safe, genuine, or approved. Always verify batch alerts and packaging.';

  @override
  String expiryDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
      zero: 'Expires today',
    );
    return '$_temp0';
  }

  @override
  String expiryDaysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expired $count days ago',
      one: 'Expired 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get expiryDateNotSet => 'No expiry date recorded';

  @override
  String expiryDateAdded(String date) {
    return 'Added on $date';
  }

  @override
  String get expirySearchHint =>
      'Search medicine, batch, manufacturer, or supplier...';

  @override
  String get expiryEmptyInventory =>
      'No medicines saved in your offline inventory yet.';

  @override
  String get expiryEmptyFiltered => 'No medicines match this filter.';

  @override
  String get expiryAddMedicine => 'Add medicine';

  @override
  String get expiryEditMedicine => 'Edit medicine';

  @override
  String get expiryDeleteMedicine => 'Delete';

  @override
  String get expiryDeleteConfirmTitle => 'Delete medicine?';

  @override
  String expiryDeleteConfirmBody(String medicine, String batch) {
    return 'Remove $medicine ($batch) from inventory and cancel its pending expiry reminders?';
  }

  @override
  String get expirySaveChanges => 'Save changes';

  @override
  String get expirySaveToInventory => 'Save to inventory';

  @override
  String get expiryMfgDateOptional => 'Manufacturing date (optional)';

  @override
  String get expiryDateOptional => 'Expiry date (optional)';

  @override
  String get expirySupplierHint => 'Enter supplier or pharmacy name';

  @override
  String get expiryOcrPrefillBanner =>
      'Pre-filled from offline OCR scan. Review and correct any field before saving.';

  @override
  String get expirySavedMessage => 'Medicine saved to offline inventory.';

  @override
  String expirySavedWithReminders(int count) {
    return 'Saved. $count offline expiry reminder(s) scheduled.';
  }

  @override
  String get expiryDeletedMessage =>
      'Medicine removed and pending reminders cancelled.';

  @override
  String get expiryFieldRequired => 'This field is required.';

  @override
  String get expiryInvalidQuantity => 'Enter a valid quantity (1 or more).';

  @override
  String get expiryInvalidDateOrder =>
      'Expiry date cannot be earlier than manufacturing date.';

  @override
  String get expiryDatePickerClear => 'Clear date';

  @override
  String get expiryDatePickerHint => 'Tap calendar to select date';

  @override
  String get expiryNotifCardTitle => 'Offline expiry notifications';

  @override
  String expiryNotifScheduledCount(int count) {
    return '$count reminder(s) scheduled offline (30d, 7d, expiry day)';
  }

  @override
  String get expiryNotifPermissionNeeded =>
      'Enable Android notification permission so scheduled expiry reminders can appear.';

  @override
  String get expiryNotifEnableButton => 'Enable notifications';

  @override
  String get expiryNotifRescheduleButton => 'Reschedule reminders';

  @override
  String expiryNotifRescheduledMsg(int count) {
    return 'Offline reminders refreshed ($count scheduled).';
  }

  @override
  String get expiryNotifChannelName => 'Medicine Expiry Reminders';

  @override
  String get expiryNotifChannelDesc =>
      'Offline alerts 30 days, 7 days, and on the day a medicine expires.';

  @override
  String expiryNotifTitle30(String medicine) {
    return 'Expiry in 30 days: $medicine';
  }

  @override
  String expiryNotifBody30(String batch, String date) {
    return 'Batch $batch expires on $date (30 days remaining). Check stock and plan replacement.';
  }

  @override
  String expiryNotifTitle7(String medicine) {
    return 'Expiring in 7 days: $medicine';
  }

  @override
  String expiryNotifBody7(String batch, String date) {
    return 'Batch $batch expires on $date (7 days left). Review before dispensing or using.';
  }

  @override
  String expiryNotifTitle0(String medicine) {
    return 'Expired today: $medicine';
  }

  @override
  String expiryNotifBody0(String batch, String date) {
    return 'Batch $batch reaches expiry today ($date). Do not dispense or use expired medicine.';
  }

  @override
  String get expirySavedSuppliersHint => 'Saved suppliers:';

  @override
  String get expiryClear => 'Clear';

  @override
  String get expiryNotesOptional => 'Notes (optional)';

  @override
  String expiryVerificationAlertBadge(String status) {
    return 'Alert check: $status';
  }

  @override
  String get expiryNoAlertInLocalDb => 'Not listed in local alert DB';

  @override
  String get expiryScanWithOcr => 'Scan with OCR';

  @override
  String get expiryDateAddedLabel => 'Date added to inventory';

  @override
  String get expirySupplyDateOptional => 'Date of supply (optional)';

  @override
  String get supplierDashboardTitle => 'Supplier risk monitoring';

  @override
  String get supplierStatTotal => 'Suppliers';

  @override
  String get supplierStatAlertMatches => 'Alert matches';

  @override
  String get supplierStatAffectedBatches => 'Affected batches';

  @override
  String get supplierStatInsufficient => 'Insufficient info';

  @override
  String get supplierFilterAll => 'All';

  @override
  String get supplierFilterAlertMatches => 'Alert matches';

  @override
  String get supplierFilterNoAlerts => 'No alerts found';

  @override
  String get supplierFilterInsufficient => 'Insufficient info';

  @override
  String get supplierStatusAlertMatch => 'Official alert match found';

  @override
  String get supplierStatusNoAlerts => 'No matching official alerts';

  @override
  String get supplierStatusInsufficient => 'Insufficient info';

  @override
  String get supplierStatusAlertExplain =>
      'One or more medicine batches linked to this supplier match an official alert record. Do not assume other batches are affected, and do not treat this alone as proof of fraud.';

  @override
  String get supplierStatusNoAlertsExplain =>
      'No matching official alert records were found in the currently available offline database. This does NOT establish supplier reliability or guarantee medicine safety.';

  @override
  String get supplierStatusInsufficientExplain =>
      'There is insufficient linked medicine or official alert data to assess this supplier. Add supplied medicine batches or import official CDSCO alert records.';

  @override
  String get supplierTransparencyBanner =>
      'Indicators reflect ONLY locally available official alert records and linked batches. No fake risk scores are generated, and zero matches does NOT confirm supplier reliability.';

  @override
  String get supplierAddButton => 'Add supplier';

  @override
  String get supplierEditButton => 'Edit supplier';

  @override
  String get supplierSaveButton => 'Save supplier';

  @override
  String get supplierNameLabel => 'Supplier name';

  @override
  String get supplierNameHint => 'e.g. Wholesale distributor name';

  @override
  String get supplierNameRequired => 'Please enter supplier name.';

  @override
  String get supplierPhoneOptional => 'Contact number (optional)';

  @override
  String get supplierPhoneHint => 'Phone number or contact info';

  @override
  String get supplierAddressOptional => 'Address (optional)';

  @override
  String get supplierAddressHint => 'City, area, or street';

  @override
  String get supplierRefIdOptional => 'Reference / license ID (optional)';

  @override
  String get supplierRefIdHint => 'e.g. GST, DL, or internal ID';

  @override
  String get supplierSearchHint => 'Search supplier name, contact, or ID...';

  @override
  String get supplierSavedMsg => 'Supplier details saved offline.';

  @override
  String get supplierEmptyTitle => 'No suppliers registered yet.';

  @override
  String get supplierEmptyBody =>
      'Add a supplier to link supplied medicine batches and monitor matches against official alert records.';

  @override
  String get supplierEmptyFiltered =>
      'No suppliers match this search or filter.';

  @override
  String supplierMedicinesSupplied(int count) {
    return 'Medicines supplied ($count)';
  }

  @override
  String get supplierNoMedicinesLinked =>
      'No medicine batches linked to this supplier yet.';

  @override
  String get supplierOfficialAlertMatchesTitle =>
      'Matching official alert evidence';

  @override
  String get supplierAlertWarningText =>
      'Warning: A medicine supplied by this supplier matches an official alert record.';

  @override
  String supplierAffectedBatchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count affected batches',
      one: '1 affected batch',
    );
    return '$_temp0';
  }

  @override
  String supplierSupplyDateLabel(String date) {
    return 'Supplied on: $date';
  }

  @override
  String get supplierSourceRefLabel => 'Source document';

  @override
  String supplierUnknownSectionTitle(int count) {
    return 'Medicines with unknown supplier ($count)';
  }

  @override
  String get supplierUnknownSectionHint =>
      'These saved medicines are not linked to a registered supplier yet. Edit a medicine in Inventory to assign one.';

  @override
  String get supplierViewDetails => 'View details';

  @override
  String get supplierNoOfficialDbNotice =>
      'No official CDSCO alert records are imported yet, so supplier indicators show Insufficient info until official data is loaded.';

  @override
  String get historyScreenTitle => 'Verification history & reports';

  @override
  String get historySearchHint => 'Search medicine name or batch number...';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historySortNewest => 'Newest';

  @override
  String get historySortOldest => 'Oldest';

  @override
  String get historyEmptyTitle => 'No verification records saved yet.';

  @override
  String get historyEmptyBody =>
      'Completed medicine checks will appear here automatically and remain available offline.';

  @override
  String get historyEmptyFiltered =>
      'No verification records match this search or filter.';

  @override
  String get historyErrorLoad => 'Could not load offline verification history.';

  @override
  String get historyReportTitle => 'Verification report';

  @override
  String get historyVerifiedAt => 'Verification date & time';

  @override
  String get historyMedicineDetailsSection => 'Medicine details';

  @override
  String get historyOcrSection => 'Extracted OCR text';

  @override
  String get historyNoOcrCaptured => 'No raw OCR text captured (manual entry).';

  @override
  String get historyStatusExplanationSection => 'Status & explanation';

  @override
  String get historyExplainMatch =>
      'MATCH: A corresponding official alert record was found in the available local alert database. Verify the packaging carefully and do not dispense or use until reviewed.';

  @override
  String get historyExplainNearMatch =>
      'NEAR MATCH: Some details resemble an alert record, but the evidence is insufficient for a definitive match. Manual review by a pharmacist or official source is required.';

  @override
  String get historyExplainNotListed =>
      'NOT LISTED: No corresponding record was found in the currently available alert database. This does NOT establish that the medicine is safe, genuine, or approved.';

  @override
  String get historyOfficialAlertSection => 'Official alert reference';

  @override
  String get historySourceOrganisation => 'Source organisation';

  @override
  String get historyPublicationDate => 'Publication date';

  @override
  String get historyLastAlertDbUpdate => 'Last alert database update';

  @override
  String get historyNoAlertUpdateRecorded =>
      'Not yet updated with official records';

  @override
  String get historyDatasetVersionLabel => 'Dataset version';

  @override
  String get historySampleAlertNotice =>
      'Matched against bundled sample data — NOT an official CDSCO publication.';

  @override
  String get historyExportPdfButton => 'Export & share PDF report';

  @override
  String get historyExportingPdf => 'Generating PDF...';

  @override
  String get historyPdfError =>
      'Could not generate or share the PDF report. Please retry.';

  @override
  String get historyPdfDisclaimer =>
      'Informational record generated by MediGuard. This report is NOT a certificate of medicine safety, authenticity, quality, or regulatory approval.';

  @override
  String get historyPdfFontFallbackNote =>
      'PDF text uses English labels because a Devanagari TrueType font is not bundled in assets/fonts/.';

  @override
  String historyTotalRecords(int count) {
    return 'Total checks: $count';
  }

  @override
  String get historyViewReport => 'View report';

  @override
  String get historyDeleteTitle => 'Delete report?';

  @override
  String historyDeleteBody(String batch) {
    return 'Remove this verification record for $batch from offline history?';
  }

  @override
  String get historyDeletedMsg => 'Verification record deleted.';

  @override
  String get commonDone => 'Done';

  @override
  String get commonUrl => 'URL';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonCollapse => 'Collapse';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonRestore => 'Restore';

  @override
  String get commonNotSet => 'Not set';

  @override
  String get commonNotListed => 'Not listed';

  @override
  String get commonNoneProvided => 'None provided';

  @override
  String get comingSoonTitle => 'Coming soon';

  @override
  String get comingSoonBody =>
      'This feature is planned for a future update. Core offline verification features remain available.';

  @override
  String dbLastErrorLabel(String error) {
    return 'Last error: $error';
  }

  @override
  String get pdfReviewScreenTitle => 'Review PDF Alert Import';

  @override
  String get pdfImportBtnLabel => 'Import Official CDSCO PDF';

  @override
  String get pdfImportingDefault => 'Importing PDF...';

  @override
  String get pdfOpeningPicker => 'Opening file picker...';

  @override
  String pdfImportFailedMsg(String error) {
    return 'PDF import failed. Existing offline records were preserved. ($error)';
  }

  @override
  String pdfUpdateFailedMsg(String error) {
    return 'Update check failed. Existing offline records were preserved. ($error)';
  }

  @override
  String pdfImportedFeedback(int added, int duplicates, int invalid) {
    return 'PDF imported: $added added, $duplicates duplicate(s), $invalid invalid/failed.';
  }

  @override
  String get pdfSummaryDialogTitle => 'PDF Import Summary';

  @override
  String get pdfSummaryTotalDetected => 'Total detected';

  @override
  String get pdfSummaryImported => 'Imported';

  @override
  String get pdfSummaryDuplicatesSkipped => 'Duplicates skipped';

  @override
  String get pdfSummaryInvalidFailed => 'Invalid / failed';

  @override
  String get pdfSummaryNeedsCorrection => 'Needs correction';

  @override
  String get pdfSummarySource => 'Source';

  @override
  String get pdfSummaryIssuingOrg => 'Issuing org';

  @override
  String get pdfSummaryReportingMonth => 'Reporting month';

  @override
  String get pdfSummaryPublicationDate => 'Publication date';

  @override
  String get pdfSummarySourceUrl => 'Source URL';

  @override
  String get pdfSummaryTrustStatus => 'Trust status';

  @override
  String get pdfSummaryOfficialTrust => 'Official regulator PDF';

  @override
  String get pdfSummaryUnverifiedTrust => 'Unverified / sample import';

  @override
  String get pdfParserNotesTitle => 'Parser Notes';

  @override
  String get pdfMetaSectionTitle => 'Document Source & Reporting Metadata';

  @override
  String get pdfMetaSectionSubtitle =>
      'Fields found in the PDF are pre-filled. Missing fields stay blank — update only what you confirm.';

  @override
  String get pdfAutoDetectedBadge => 'Auto-detected';

  @override
  String get pdfMonthLabel => 'Month';

  @override
  String get pdfYearLabel => 'Year';

  @override
  String pdfStoredAs(String month) {
    return 'Stored as: $month';
  }

  @override
  String get pdfMonthNotDetected =>
      'Not detected — select month and year if known.';

  @override
  String get pdfMonthPartialError =>
      'Select both month and year, or leave both unset.';

  @override
  String get pdfPubDateHint => 'YYYY-MM-DD';

  @override
  String pdfPubDateSelectedHelper(String date) {
    return 'Selected: $date (tap calendar to change)';
  }

  @override
  String get pdfPubDateOptionalHelper =>
      'Optional · tap calendar or enter YYYY-MM-DD';

  @override
  String get pdfPubDateFormatError =>
      'Use YYYY-MM-DD, DD/MM/YYYY, or pick a date.';

  @override
  String get pdfPubDateFixError =>
      'Please fix the publication date format before importing.';

  @override
  String get pdfPickPubDateTooltip => 'Pick publication date';

  @override
  String get pdfClearPubDateTooltip => 'Clear publication date';

  @override
  String get pdfDefaultCategoryLabel => 'Default category';

  @override
  String get pdfSourceOrgLabel => 'Source organisation';

  @override
  String get pdfSourceOrgHint => 'e.g. CDSCO, Maharashtra FDA';

  @override
  String get pdfSourceOrgAutoHelper => 'Auto-detected from PDF';

  @override
  String get pdfSourceOrgOptionalHelper => 'Optional · edit manually if known';

  @override
  String get pdfDocSourceLabel => 'Document source';

  @override
  String get pdfDocSourceHint => 'Official document name or PDF filename';

  @override
  String get pdfDocSourceHelper =>
      'Supports long titles and filenames (multiple lines).';

  @override
  String get pdfSourceUrlLabel => 'Official source URL';

  @override
  String get pdfSourceUrlHelper =>
      'Optional · HTTPS only · full URL is preserved.';

  @override
  String get pdfClearUrlTooltip => 'Clear URL';

  @override
  String get pdfUrlSpacesError => 'URL must not contain spaces.';

  @override
  String get pdfUrlInvalidError =>
      'Enter a valid URL (e.g. https://cdsco.gov.in/...).';

  @override
  String get pdfUrlHttpsOnlyError =>
      'Only HTTPS URLs are allowed (must start with https://).';

  @override
  String get pdfUrlDomainError =>
      'URL domain looks incomplete (e.g. cdsco.gov.in).';

  @override
  String get pdfConfirmOfficialTitle =>
      'Confirm this is an official CDSCO / regulator PDF';

  @override
  String get pdfConfirmOfficialSubtitle =>
      'Unchecked imports are labeled as unverified/sample data.';

  @override
  String pdfNeedsCorrectionHeading(int count) {
    return 'Needs Manual Correction ($count)';
  }

  @override
  String get pdfNeedsCorrectionSubtitle =>
      'Uncertain or incomplete records are unchecked by default and will NOT be imported unless you review and select them. Never invent a missing batch number.';

  @override
  String pdfExtractedHeading(int selected, int total) {
    return 'Extracted Alert Records ($selected / $total selected)';
  }

  @override
  String get pdfExtractedSubtitle =>
      'Tap Edit to correct any field, or Remove to exclude an invalid record.';

  @override
  String pdfDuplicatesHeading(int count) {
    return 'Duplicates Skipped ($count)';
  }

  @override
  String pdfFailedHeading(int count) {
    return 'Failed / Unparseable Rows ($count)';
  }

  @override
  String get pdfStatDetected => 'Detected';

  @override
  String get pdfStatReady => 'Ready';

  @override
  String get pdfStatDuplicates => 'Duplicates';

  @override
  String get pdfStatNeedsReview => 'Needs review';

  @override
  String get pdfStatFailed => 'Failed';

  @override
  String get pdfSaveOfflineProgress => 'Saving to offline database...';

  @override
  String pdfImportCountButton(int count) {
    return 'Import $count record(s) offline';
  }

  @override
  String get pdfNoRecordsSelectedError =>
      'No records are selected for import. Include at least one row or cancel.';

  @override
  String pdfCommitErrorMsg(String error) {
    return 'Could not save records. Existing offline data was preserved. ($error)';
  }

  @override
  String get pdfLeaveBlankIfUnknown => 'Leave blank if unknown';

  @override
  String get pdfMedNameLabel => 'Medicine / product name';

  @override
  String get pdfBatchLabel => 'Batch number';

  @override
  String get pdfStateLabel => 'State';

  @override
  String get pdfManufacturerLabel => 'Manufacturer';

  @override
  String get pdfMfgDateLabel => 'MFG date';

  @override
  String get pdfExpDateLabel => 'EXP date';

  @override
  String pdfRemovedRowLabel(String label) {
    return 'Removed: $label';
  }

  @override
  String get pdfCategoryNsq => 'NSQ';

  @override
  String get pdfCategorySpurious => 'Spurious';

  @override
  String get pdfCategoryMisbranded => 'Misbranded';

  @override
  String get alertStatTotal => 'Total';

  @override
  String get alertStatIncomplete => 'Incomplete';

  @override
  String get alertStatSample => 'Sample';

  @override
  String get alertFilterAll => 'All';

  @override
  String get alertFilterByMonth => 'Filter by reporting month';

  @override
  String get alertAllMonths => 'All months';

  @override
  String get alertSearchHintFull =>
      'Search medicine, batch, manufacturer, category, state...';

  @override
  String get alertSafetyNotice =>
      'Safety notice: NOT LISTED never means SAFE or APPROVED. Always distinguish official NSQ/Spurious records from incomplete or sample entries.';

  @override
  String get alertDbStatusError =>
      'Could not load local alert database status.';

  @override
  String get alertReadRecordsError => 'Unable to read offline alert records.';

  @override
  String get alertBatchNotAvailable => 'Batch: Not available';

  @override
  String alertBatchLabel(String batch) {
    return 'Batch: $batch';
  }

  @override
  String get alertCategoryLabel => 'Category';

  @override
  String get alertSourceDocLabel => 'Source document';

  @override
  String get alertDetailsLabel => 'Details';

  @override
  String get vrAlertType => 'Alert type';

  @override
  String get vrAlertDate => 'Alert date';

  @override
  String get vrRecordBatch => 'Record batch';

  @override
  String get vrRecordMedicine => 'Record medicine';

  @override
  String get vrRecordManufacturer => 'Record manufacturer';

  @override
  String get vrNotListedInRecord => 'Not listed in record';

  @override
  String get vrRecordMfg => 'Record MFG';

  @override
  String get vrRecordExp => 'Record EXP';

  @override
  String get vrRecordStatus => 'Record status';

  @override
  String get vrIncompleteStatus => 'Incomplete / unverified — confirm manually';

  @override
  String get vrAllergyFlag => 'Allergy flag';

  @override
  String get vrAdditionalInfo => 'Additional info';

  @override
  String vrDatasetFooter(int count, String version) {
    return 'Checked offline against $count local record(s) · Dataset: $version';
  }

  @override
  String vrScannedVsRecord(String scanned, String record) {
    return 'Scanned: $scanned · Record: $record';
  }

  @override
  String get ocrBatchHint => 'e.g. KVR-2409A';

  @override
  String get ocrMedicineHint => 'e.g. Ceftrilax 250';

  @override
  String get ocrDateHint => 'MM/YYYY or DD/MM/YYYY';

  @override
  String get ocrMfgBadge => 'MFG';

  @override
  String get ocrExpBadge => 'EXP';

  @override
  String get custMyMedicinesEmpty => 'No active medicines.';

  @override
  String get custMarkFinishedTitle => 'Mark as finished?';

  @override
  String custMarkFinishedBody(String medicine) {
    return 'Remove $medicine from My medicines?';
  }

  @override
  String get custFinishedBtn => 'Finished';

  @override
  String get custAllergyAddLabel => 'Add ingredient or drug group';

  @override
  String get custAllergyHint => 'e.g. Sulfa drugs';

  @override
  String get custAllergyAddBtn => 'Add';

  @override
  String get shopPickExpiryRequired =>
      'Please select an expiry date before saving.';
}
