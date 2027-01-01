// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'मेडीगार्ड';

  @override
  String get appFullTitle => 'औषध पडताळणी प्रणाली';

  @override
  String get appSubtitle => 'CDSCO NSQ बॅच तपासणी';

  @override
  String get loading => 'लोड होत आहे...';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get save => 'जतन करा';

  @override
  String get saveChanges => 'बदल जतन करा';

  @override
  String get edit => 'बदल करा';

  @override
  String get close => 'बंद करा';

  @override
  String get logout => 'लॉगआउट';

  @override
  String get alerts => 'सूचना';

  @override
  String alertsCount(int count) {
    return 'सूचना ($count)';
  }

  @override
  String get viewAll => 'सर्व पहा';

  @override
  String get openAlerts => 'सूचना उघडा';

  @override
  String get dashboard => 'डॅशबोर्ड';

  @override
  String get home => 'मुख्यपृष्ठ';

  @override
  String get overview => 'आढावा';

  @override
  String get needsAction => 'कृती आवश्यक';

  @override
  String get needsAttention => 'लक्ष देणे आवश्यक';

  @override
  String latestAlertListLoaded(String version) {
    return 'ताजी सूचना यादी लोड झाली: $version';
  }

  @override
  String get offlineReady => 'ऑफलाइन उपलब्ध';

  @override
  String get languageAndAudioTitle => 'भाषा आणि ऑडिओ सूचना';

  @override
  String get selectLanguage => 'ॲप आणि आवाजाची भाषा';

  @override
  String get selectGuidanceRole => 'मार्गदर्शन भूमिका';

  @override
  String get autoReadToggleLabel => 'तपासणीचा निकाल आपोआप वाचून दाखवा';

  @override
  String get autoReadToggleSubtitle =>
      'उपलब्ध असल्यास ऑफलाइन डिव्हाइस आवाज वापरतो';

  @override
  String get rolePharmacist => 'फार्मासिस्ट';

  @override
  String get roleAshaWorker => 'आशा कार्यकर्त्या';

  @override
  String get roleShopkeeper => 'दुकानदार';

  @override
  String get userRoleVendor => 'उत्पादक / व्हेंडर';

  @override
  String get userRoleVendorSubtitle => 'औषध उत्पादक किंवा मुख्य वितरक';

  @override
  String get userRoleSupplier => 'पुरवठादार';

  @override
  String get userRoleSupplierSubtitle => 'घाऊक वितरक आणि स्टॉकिस्ट';

  @override
  String get userRoleShopkeeper => 'दुकानदार';

  @override
  String get userRoleShopkeeperSubtitle => 'किरकोळ फार्मसी किंवा मेडिकल स्टोअर';

  @override
  String get userRoleCustomer => 'ग्राहक';

  @override
  String get userRoleCustomerSubtitle => 'वापरापूर्वी औषध तपासा';

  @override
  String get whoAreYou => 'तुम्ही कोण आहात?';

  @override
  String get selectRoleToContinue => 'पुढे जाण्यासाठी तुमची भूमिका निवडा';

  @override
  String get backToRoles => 'भूमिकांकडे परत जा';

  @override
  String get changeRole => 'भूमिका बदला';

  @override
  String get selectedRole => 'निवडलेली भूमिका';

  @override
  String get signInOrCreateAccount => 'साइन इन करा किंवा नवीन खाते उघडा';

  @override
  String continueAsRole(String role) {
    return 'तुमच्या पोर्टलसाठी $role म्हणून पुढे जा.';
  }

  @override
  String get login => 'लॉगिन';

  @override
  String get registerNewUser => 'नोंदणी (नवीन वापरकर्ता)';

  @override
  String get register => 'नोंदणी करा';

  @override
  String roleLoginTitle(String role) {
    return '$role लॉगिन';
  }

  @override
  String roleRegistrationTitle(String role) {
    return '$role नोंदणी';
  }

  @override
  String get welcomeBack => 'पुन्हा स्वागत आहे';

  @override
  String welcomeName(String name) {
    return 'स्वागत आहे, $name';
  }

  @override
  String helloName(String name) {
    return 'नमस्कार, $name';
  }

  @override
  String signInToRoleAccount(String role) {
    return 'तुमच्या $role खात्यात साइन इन करा';
  }

  @override
  String get createYourAccount => 'तुमचे खाते तयार करा';

  @override
  String registeringAsRole(String role) {
    return '$role म्हणून नोंदणी';
  }

  @override
  String get email => 'ईमेल';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get password => 'पासवर्ड';

  @override
  String get enterPasswordHint => 'तुमचा पासवर्ड लिहा';

  @override
  String get showPassword => 'पासवर्ड दाखवा';

  @override
  String get hidePassword => 'पासवर्ड लपवा';

  @override
  String get fullName => 'पूर्ण नाव';

  @override
  String get fullNameHint => 'तुमचे पूर्ण नाव लिहा';

  @override
  String get phoneNumber10Digits => 'फोन नंबर (10 अंकी)';

  @override
  String get phone => 'फोन';

  @override
  String get passwordMin8 => 'पासवर्ड (किमान 8 अक्षरे)';

  @override
  String get minimum8CharsHint => 'किमान 8 अक्षरे';

  @override
  String get confirmPassword => 'पासवर्ड पुन्हा लिहा';

  @override
  String get reenterPasswordHint => 'पासवर्डची खात्री करा';

  @override
  String get demoBadge => 'डेमो';

  @override
  String demoCredentialsFor(String role) {
    return '$role डेमो लॉगिन माहिती:';
  }

  @override
  String get useDemoAccount => 'डेमो खाते वापरा';

  @override
  String get accountCreatedLogin =>
      'खाते तयार झाले! कृपया तुमची माहिती टाकून लॉगिन करा.';

  @override
  String get somethingWentWrong =>
      'काहीतरी चूक झाली. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get errorEmailEmpty => 'कृपया तुमचा ईमेल पत्ता लिहा.';

  @override
  String get errorEmailInvalid => 'कृपया योग्य ईमेल पत्ता लिहा.';

  @override
  String get errorPasswordEmpty => 'कृपया तुमचा पासवर्ड लिहा.';

  @override
  String get errorPasswordMin8 => 'पासवर्ड किमान 8 अक्षरांचा असावा.';

  @override
  String get errorConfirmPasswordEmpty => 'कृपया पासवर्ड पुन्हा लिहा.';

  @override
  String get errorPasswordsMismatch => 'दोन्ही पासवर्ड जुळत नाहीत.';

  @override
  String get errorFullNameEmpty => 'कृपया तुमचे पूर्ण नाव लिहा.';

  @override
  String get errorPhoneEmpty => 'कृपया 10 अंकी फोन नंबर लिहा.';

  @override
  String get errorPhoneInvalid => 'फोन नंबर नेमका 10 अंकांचा असावा.';

  @override
  String get errorNameEmpty => 'कृपया तुमचे नाव लिहा.';

  @override
  String get errorAgeInvalid => 'कृपया योग्य वय लिहा.';

  @override
  String get errorCityEmpty => 'कृपया तुमचे शहर लिहा.';

  @override
  String get errorShopNameEmpty => 'कृपया दुकानाचे नाव लिहा.';

  @override
  String get errorOwnerNameEmpty => 'कृपया मालकाचे नाव लिहा.';

  @override
  String get errorShopAddressEmpty => 'कृपया दुकानाचा पत्ता लिहा.';

  @override
  String get errorBusinessNameEmpty => 'कृपया व्यवसायाचे नाव लिहा.';

  @override
  String get errorRegionEmpty => 'कृपया विभाग/प्रदेश लिहा.';

  @override
  String get profileAndSettings => 'प्रोफाइल आणि सेटिंग्ज';

  @override
  String get editProfile => 'प्रोफाइल बदला';

  @override
  String get profileUpdated => 'प्रोफाइल अद्ययावत झाली.';

  @override
  String get shopName => 'दुकानाचे नाव';

  @override
  String get ownerName => 'मालकाचे नाव';

  @override
  String get shopAddress => 'दुकानाचा पत्ता';

  @override
  String get name => 'नाव';

  @override
  String get age => 'वय';

  @override
  String get city => 'शहर';

  @override
  String get company => 'कंपनी';

  @override
  String get region => 'विभाग';

  @override
  String get businessName => 'व्यवसायाचे नाव';

  @override
  String get owner => 'मालक';

  @override
  String rolePortal(String role) {
    return '$role पोर्टल';
  }

  @override
  String get shopkeeperPortal => 'दुकानदार पोर्टल';

  @override
  String get customerPortal => 'ग्राहक पोर्टल';

  @override
  String get vendorPortal => 'व्हेंडर पोर्टल';

  @override
  String get supplierPortal => 'पुरवठादार पोर्टल';

  @override
  String get menuScanMedicine => 'औषध स्कॅन करा';

  @override
  String get menuAddPurchase => 'खरेदी नोंदवा';

  @override
  String get menuPurchaseLog => 'खरेदी नोंदवही';

  @override
  String get menuGovAlertList => 'सरकारी सूचना यादी';

  @override
  String get menuGovAlertListFull => 'सरकारी सूचना यादी (तक्ता आणि PDF)';

  @override
  String get menuSuppliers => 'पुरवठादार';

  @override
  String get menuExpiryReminders => 'कालबाह्यता स्मरणपत्रे';

  @override
  String get menuReports => 'अहवाल';

  @override
  String get menuMyMedicines => 'माझी औषधे';

  @override
  String get menuAddMedicine => 'औषध जोडा';

  @override
  String get menuMyAllergies => 'माझ्या ॲलर्जी';

  @override
  String get menuScanHistory => 'स्कॅन इतिहास';

  @override
  String get menuSupplierRequests => 'पुरवठादार विनंत्या';

  @override
  String get menuCompanyAlerts => 'कंपनी सूचना';

  @override
  String get menuNotifications => 'सूचना';

  @override
  String get menuCompanyStockLog => 'कंपनी साठा नोंदवही';

  @override
  String get menuRequestMedicines => 'औषधांची मागणी करा';

  @override
  String get menuMyRequests => 'माझ्या मागण्या';

  @override
  String get menuAlertList => 'सूचना यादी';

  @override
  String get menuAddStock => 'साठा जोडा';

  @override
  String get menuViewSupplierRequests => 'पुरवठादार विनंत्या पहा';

  @override
  String get matchedBatches => 'जुळलेले बॅच';

  @override
  String get nearMatches => 'आंशिक जुळण्या';

  @override
  String get expiringIn30Days => '30 दिवसांत संपणारे';

  @override
  String get supplierWarnings => 'पुरवठादार इशारे';

  @override
  String get matchedAndNearMatches => 'जुळलेले व आंशिक जुळलेले';

  @override
  String get expiringSoon => 'लवकरच कालबाह्य होणारे';

  @override
  String get recentScans => 'अलीकडील स्कॅन';

  @override
  String get noActiveMedicines => 'सध्या कोणतेही औषध नोंदवलेले नाही.';

  @override
  String get markAsFinishedTitle => 'संपले म्हणून नोंदवायचे का?';

  @override
  String removeFromMyMedicines(String medicine) {
    return '$medicine माझ्या औषधांमधून काढायचे का?';
  }

  @override
  String get finished => 'संपले';

  @override
  String get newRequests => 'नवीन विनंत्या';

  @override
  String get accepted => 'स्वीकारलेल्या';

  @override
  String get responded => 'उत्तर दिलेल्या';

  @override
  String get noNewRequests => 'नवीन विनंत्या नाहीत.';

  @override
  String get companyBatchAlerts => 'कंपनी बॅच सूचना';

  @override
  String get companies => 'कंपन्या';

  @override
  String get medicinesInStock => 'साठ्यातील औषधे';

  @override
  String get pendingRequests => 'प्रलंबित मागण्या';

  @override
  String get stockByCompany => 'कंपनीनुसार साठा';

  @override
  String get viewStockLog => 'साठा नोंदवही पहा';

  @override
  String unitsLeft(int count) {
    return '$count शिल्लक';
  }

  @override
  String daysLeft(int count) {
    return '$count दिवस शिल्लक';
  }

  @override
  String unitsCount(int count) {
    return '$count नग';
  }

  @override
  String get offlineOcr => 'ऑफलाइन OCR';

  @override
  String get captureAndScan => 'फोटो घ्या आणि स्कॅन करा';

  @override
  String get gallery => 'गॅलरी';

  @override
  String get packagingAuto => 'ऑटो';

  @override
  String get packagingStrip => 'पट्टी / स्ट्रिप';

  @override
  String get packagingBottle => 'बाटली';

  @override
  String get packagingCarton => 'खोके / कार्टन';

  @override
  String alignFrameHint(String format) {
    return '$format चौकोनात ठेवा · फोकससाठी टॅप करा';
  }

  @override
  String get typeOrPasteBatch => 'किंवा बॅच नंबर लिहा / पेस्ट करा';

  @override
  String get checkMedicine => 'औषध तपासा';

  @override
  String get viewDetails => 'तपशील पहा';

  @override
  String get listen => 'ऐका';

  @override
  String get scannedVerifiedDetails => 'स्कॅन व तपासलेला तपशील';

  @override
  String get batchRequiredError => 'कृपया बॅच नंबर लिहा किंवा स्कॅन करा.';

  @override
  String get startingCamera => 'कॅमेरा सुरू होत आहे...';

  @override
  String get cameraPermissionRequired =>
      'औषधाचे पॅकिंग स्कॅन करण्यासाठी कॅमेरा परवानगी आवश्यक आहे.';

  @override
  String get cameraPermissionPermanent =>
      'कॅमेरा परवानगी कायमची बंद आहे. सेटिंग्जमधून सुरू करा किंवा गॅलरीतून फोटो निवडा.';

  @override
  String get cameraUnavailable =>
      'कॅमेरा उपलब्ध नाही. पुन्हा प्रयत्न करा किंवा गॅलरीतून फोटो निवडा.';

  @override
  String get grantCameraPermission => 'कॅमेरा परवानगी द्या';

  @override
  String get openAppSettings => 'ॲप सेटिंग्ज उघडा';

  @override
  String get retryCamera => 'कॅमेरा पुन्हा सुरू करा';

  @override
  String get detailsOnlyCustomer =>
      'फक्त माहिती. माझ्या औषधांमध्ये काही जतन केले जाणार नाही.';

  @override
  String get detailsOnlyShopkeeper =>
      'फक्त माहिती. खरेदी नोंदवहीत काही जोडले जाणार नाही.';

  @override
  String get ocrErrorGeneric =>
      'ऑफलाइन मजकूर ओळख अयशस्वी झाली. पुन्हा प्रयत्न करा किंवा बॅच नंबर स्वतः लिहा.';

  @override
  String get verificationErrorDb =>
      'ऑफलाइन तपासणीसाठी स्थानिक डेटाबेस उघडता आला नाही. पुन्हा प्रयत्न करा.';

  @override
  String get reviewScannedTitle => 'स्कॅन केलेल्या माहितीची तपासणी करा';

  @override
  String get onDeviceOcrComplete => 'ऑफलाइन OCR पूर्ण झाले';

  @override
  String get medicineNameLabel => 'औषधाचे नाव';

  @override
  String get batchNumberLabel => 'बॅच नंबर';

  @override
  String get mfgDateLabel => 'उत्पादन तारीख (MFG)';

  @override
  String get expDateLabel => 'कालबाह्यता तारीख (EXP)';

  @override
  String get manufacturerLabel => 'उत्पादक कंपनी';

  @override
  String get rescan => 'पुन्हा स्कॅन करा';

  @override
  String get verifyMedicine => 'औषध तपासा';

  @override
  String get viewRawOcrText => 'मूळ OCR मजकूर पहा';

  @override
  String get noTextCaptured => 'कोणताही मजकूर आढळला नाही';

  @override
  String linesRecognized(int count) {
    return '$count ओळी ओळखल्या गेल्या';
  }

  @override
  String get batchRequiredForVerification => 'तपासणीसाठी बॅच नंबर आवश्यक आहे.';

  @override
  String fieldsNeedReview(int count) {
    return 'तपासणीपूर्वी $count रकाने तपासून घ्या';
  }

  @override
  String get allFieldsHighConfidence =>
      'सर्व माहिती स्पष्ट वाचली गेली — कृपया खात्री करा';

  @override
  String get verificationResultTitle => 'तपासणीचा निकाल';

  @override
  String get doneScanAgain => 'पूर्ण / पुन्हा स्कॅन करा';

  @override
  String get statusMatch => 'जुळणी (MATCH)';

  @override
  String get statusNearMatch => 'आंशिक जुळणी (NEAR MATCH)';

  @override
  String get statusNotListed => 'यादीत नाही (NOT LISTED)';

  @override
  String get statusMatchSubtitle =>
      'सूचना नोंदीशी जुळणी आढळली — पडताळणीशिवाय वापरू किंवा विकू नका';

  @override
  String get statusNearMatchSubtitle =>
      'काही तपशील सूचना नोंदीसारखे आहेत — प्रत्यक्ष तपासणी आवश्यक आहे';

  @override
  String get statusNotListedSubtitle =>
      'यादीत नाही याचा अर्थ सुरक्षित किंवा मंजूर असा होत नाही';

  @override
  String get sampleDatasetBadge =>
      'नमुना स्थानिक डेटा — अधिकृत CDSCO डेटा नाही';

  @override
  String get medicineDetailsChecked => 'तपासलेल्या औषधाचा तपशील';

  @override
  String get matchingInformation => 'जुळणीचा तपशील';

  @override
  String get alertRecordSource => 'सूचना नोंदीचा स्रोत';

  @override
  String get whatResultMeans => 'या निकालाचा अर्थ';

  @override
  String get recommendedNextSteps => 'पुढील आवश्यक पायऱ्या';

  @override
  String get roleBasedGuidance => 'तुमच्या भूमिकेनुसार मार्गदर्शन';

  @override
  String get notProvided => 'दिलेले नाही';

  @override
  String get otherPotentialMatches => 'इतर संभाव्य जुळण्या';

  @override
  String get audioAlertTitle => 'ऑडिओ सूचना';

  @override
  String get audioPlay => 'प्ले';

  @override
  String get audioPause => 'पॉज';

  @override
  String get audioStop => 'थांबवा';

  @override
  String get audioReplay => 'पुन्हा ऐका';

  @override
  String get audioPlaying => 'निकाल वाचून दाखवला जात आहे...';

  @override
  String get audioPaused => 'ऑडिओ थांबलेला आहे';

  @override
  String get audioStopped => 'निकाल आणि पुढील पायऱ्या ऐकण्यासाठी प्ले दाबा.';

  @override
  String get dbStatusTitle => 'ऑफलाइन सूचना डेटाबेस स्थिती';

  @override
  String get dbCheckUpdates => 'अपडेट तपासा';

  @override
  String get dbCheckingUpdates => 'अपडेट तपासले जात आहेत...';

  @override
  String get dbIncompleteLabel => 'अपूर्ण — फक्त नमुना डेटा';

  @override
  String get dbOutdatedLabel => 'जुना — अपडेट आवश्यक';

  @override
  String get dbOfficialLoadedLabel => 'अधिकृत डेटा उपलब्ध';

  @override
  String get dbOnline => 'ऑनलाइन';

  @override
  String get dbOffline => 'ऑफलाइन';

  @override
  String get dbChecking => 'तपासत आहे...';

  @override
  String get dbUnknown => 'अज्ञात';

  @override
  String get dbTotalRecords => 'एकूण सूचना नोंदी';

  @override
  String get dbCoveragePeriod => 'कालावधी';

  @override
  String get dbLastUpdate => 'शेवटचा अपडेट';

  @override
  String get dbDatasetVersion => 'डेटासेट आवृत्ती';

  @override
  String get dbLastAttempt => 'शेवटच्या प्रयत्नाची स्थिती';

  @override
  String get searchAlertsLabel => 'औषध, बॅच, उत्पादक किंवा राज्य शोधा';

  @override
  String get searchAlertsHint => 'औषधाचे नाव, बॅच किंवा राज्य लिहा...';

  @override
  String get colMedicineSource => 'औषध / स्रोत';

  @override
  String get colBatch => 'बॅच';

  @override
  String get colCategory => 'प्रकार';

  @override
  String get noMatchingAlerts =>
      'स्थानिक ऑफलाइन डेटाबेसमध्ये जुळणारी नोंद आढळली नाही.';

  @override
  String get openOriginalPdf => 'मूळ PDF उघडा';

  @override
  String get noPdfBundled => 'सध्या ॲपमध्ये कोणतीही मूळ PDF जोडलेली नाही.';

  @override
  String get alertStatusLabel => 'तपासणी स्थिती';

  @override
  String get alertTypeLabel => 'सूचना प्रकार';

  @override
  String get allergyFlagLabel => 'ॲलर्जी इशारा';

  @override
  String get quantityLabel => 'संख्या';

  @override
  String get supplierLabel => 'पुरवठादार';

  @override
  String get selectExpiryDate => 'कालबाह्यता तारीख निवडा';

  @override
  String get saveMedicine => 'औषध जतन करा';

  @override
  String get savePurchase => 'खरेदी जतन करा';

  @override
  String get addAllergy => 'ॲलर्जी जोडा';

  @override
  String get submitRequest => 'मागणी पाठवा';

  @override
  String get comingSoon => 'लवकरच येत आहे';

  @override
  String get inventoryDashboardTitle => 'औषध साठा आणि कालबाह्यता';

  @override
  String get inventoryTabAll => 'सर्व';

  @override
  String get inventoryTabExpiringSoon => '30 दिवसांत समाप्ती';

  @override
  String get inventoryTabExpired => 'कालबाह्य';

  @override
  String get inventoryTabUnknown => 'तारीख नाही';

  @override
  String get expiryStatusExpired => 'कालबाह्य';

  @override
  String get expiryStatusExpiringSoon => 'लवकरच कालबाह्य';

  @override
  String get expiryStatusSafeRange => '30 दिवसांपेक्षा जास्त शिल्लक';

  @override
  String get expiryStatusUnknown => 'अज्ञात कालबाह्यता तारीख';

  @override
  String get expirySafetyDisclaimer =>
      'कालबाह्यता तारीख 30 दिवसांपेक्षा पुढे असणे म्हणजे औषध सुरक्षित, अस्सल किंवा मंजूर आहे असे नाही. बॅच सूचना आणि पॅकेजिंगही तपासा.';

  @override
  String expiryDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस शिल्लक',
      one: '1 दिवस शिल्लक',
      zero: 'आज कालबाह्य होत आहे',
    );
    return '$_temp0';
  }

  @override
  String expiryDaysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवसांपूर्वी कालबाह्य',
      one: '1 दिवसापूर्वी कालबाह्य',
    );
    return '$_temp0';
  }

  @override
  String get expiryDateNotSet => 'कालबाह्यता तारीख नोंदवलेली नाही';

  @override
  String expiryDateAdded(String date) {
    return 'नोंदवलेली तारीख: $date';
  }

  @override
  String get expirySearchHint => 'औषध, बॅच, उत्पादक किंवा पुरवठादार शोधा...';

  @override
  String get expiryEmptyInventory =>
      'तुमच्या ऑफलाइन साठ्यात अजून कोणतेही औषध जतन केलेले नाही.';

  @override
  String get expiryEmptyFiltered => 'या फिल्टरशी जुळणारे कोणतेही औषध नाही.';

  @override
  String get expiryAddMedicine => 'औषध जोडा';

  @override
  String get expiryEditMedicine => 'औषध बदला';

  @override
  String get expiryDeleteMedicine => 'काढून टाका';

  @override
  String get expiryDeleteConfirmTitle => 'औषध काढायचे का?';

  @override
  String expiryDeleteConfirmBody(String medicine, String batch) {
    return '$medicine ($batch) साठ्यातून काढून त्याचे प्रलंबित स्मरणपत्र रद्द करायचे का?';
  }

  @override
  String get expirySaveChanges => 'बदल जतन करा';

  @override
  String get expirySaveToInventory => 'साठ्यात जतन करा';

  @override
  String get expiryMfgDateOptional => 'उत्पादन तारीख (ऐच्छिक)';

  @override
  String get expiryDateOptional => 'कालबाह्यता तारीख (ऐच्छिक)';

  @override
  String get expirySupplierHint => 'पुरवठादार किंवा फार्मसीचे नाव लिहा';

  @override
  String get expiryOcrPrefillBanner =>
      'ऑफलाइन OCR स्कॅनमधून माहिती भरली आहे. जतन करण्यापूर्वी सर्व तपशील तपासून सुधारा.';

  @override
  String get expirySavedMessage => 'औषध ऑफलाइन साठ्यात जतन केले.';

  @override
  String expirySavedWithReminders(int count) {
    return 'जतन केले. $count ऑफलाइन कालबाह्यता स्मरणपत्रे लावली.';
  }

  @override
  String get expiryDeletedMessage =>
      'औषध काढून टाकले आणि प्रलंबित स्मरणपत्रे रद्द केली.';

  @override
  String get expiryFieldRequired => 'ही माहिती आवश्यक आहे.';

  @override
  String get expiryInvalidQuantity => 'कृपया योग्य संख्या टाका (1 किंवा अधिक).';

  @override
  String get expiryInvalidDateOrder =>
      'कालबाह्यता तारीख उत्पादन तारखेपूर्वी असू शकत नाही.';

  @override
  String get expiryDatePickerClear => 'तारीख काढा';

  @override
  String get expiryDatePickerHint => 'तारीख निवडण्यासाठी कॅलेंडर दाबा';

  @override
  String get expiryNotifCardTitle => 'ऑफलाइन कालबाह्यता सूचना';

  @override
  String expiryNotifScheduledCount(int count) {
    return '$count स्मरणपत्रे ऑफलाइन सेट आहेत (30 दिवस, 7 दिवस, शेवटचा दिवस)';
  }

  @override
  String get expiryNotifPermissionNeeded =>
      'स्मरणपत्रे दिसण्यासाठी Android सूचना परवानगी सुरू करा.';

  @override
  String get expiryNotifEnableButton => 'सूचना सुरू करा';

  @override
  String get expiryNotifRescheduleButton => 'स्मरणपत्रे अद्ययावत करा';

  @override
  String expiryNotifRescheduledMsg(int count) {
    return 'ऑफलाइन स्मरणपत्रे पुन्हा लावली ($count सेट).';
  }

  @override
  String get expiryNotifChannelName => 'औषध कालबाह्यता स्मरणपत्रे';

  @override
  String get expiryNotifChannelDesc =>
      'औषध कालबाह्य होण्याच्या 30 दिवस आधी, 7 दिवस आधी आणि त्या दिवशी ऑफलाइन सूचना.';

  @override
  String expiryNotifTitle30(String medicine) {
    return '30 दिवसांत कालबाह्य: $medicine';
  }

  @override
  String expiryNotifBody30(String batch, String date) {
    return 'बॅच $batch ची कालबाह्यता तारीख $date आहे (30 दिवस शिल्लक). साठा तपासा.';
  }

  @override
  String expiryNotifTitle7(String medicine) {
    return '7 दिवसांत कालबाह्य: $medicine';
  }

  @override
  String expiryNotifBody7(String batch, String date) {
    return 'बॅच $batch ची कालबाह्यता तारीख $date आहे (7 दिवस शिल्लक). वापरण्यापूर्वी किंवा विकण्यापूर्वी तपासा.';
  }

  @override
  String expiryNotifTitle0(String medicine) {
    return 'आज कालबाह्य: $medicine';
  }

  @override
  String expiryNotifBody0(String batch, String date) {
    return 'बॅच $batch आज ($date) कालबाह्य होत आहे. कालबाह्य औषध विकू किंवा वापरू नका.';
  }

  @override
  String get expirySavedSuppliersHint => 'जतन केलेले पुरवठादार:';

  @override
  String get expiryClear => 'साफ करा';

  @override
  String get expiryNotesOptional => 'नोंदी (ऐच्छिक)';

  @override
  String expiryVerificationAlertBadge(String status) {
    return 'सूचना तपासणी: $status';
  }

  @override
  String get expiryNoAlertInLocalDb => 'स्थानिक सूचना यादीत आढळले नाही';

  @override
  String get expiryScanWithOcr => 'OCR ने स्कॅन करा';

  @override
  String get expiryDateAddedLabel => 'साठ्यात नोंदवलेली तारीख';

  @override
  String get expirySupplyDateOptional => 'पुरवठ्याची तारीख (ऐच्छिक)';

  @override
  String get supplierDashboardTitle => 'पुरवठादार जोखीम निरीक्षण';

  @override
  String get supplierStatTotal => 'पुरवठादार';

  @override
  String get supplierStatAlertMatches => 'सूचना जुळण्या';

  @override
  String get supplierStatAffectedBatches => 'प्रभावित बॅचेस';

  @override
  String get supplierStatInsufficient => 'अपुरी माहिती';

  @override
  String get supplierFilterAll => 'सर्व';

  @override
  String get supplierFilterAlertMatches => 'सूचना जुळण्या';

  @override
  String get supplierFilterNoAlerts => 'सूचना आढळली नाही';

  @override
  String get supplierFilterInsufficient => 'अपुरी माहिती';

  @override
  String get supplierStatusAlertMatch => 'अधिकृत सूचना जुळली';

  @override
  String get supplierStatusNoAlerts => 'जुळणारी अधिकृत सूचना नाही';

  @override
  String get supplierStatusInsufficient => 'अपुरी माहिती';

  @override
  String get supplierStatusAlertExplain =>
      'या पुरवठादाराशी जोडलेल्या एक किंवा अधिक बॅचेस अधिकृत सूचना नोंदीशी जुळतात. इतर सर्व बॅचेस संशयास्पद आहेत किंवा पुरवठादार फसवा आहे असे गृहीत धरू नका.';

  @override
  String get supplierStatusNoAlertsExplain =>
      'सध्याच्या ऑफलाइन डेटाबेसमध्ये जुळणारी अधिकृत सूचना आढळली नाही. यावरून पुरवठादाराची विश्वासार्हता किंवा औषधाची सुरक्षितता सिद्ध होत नाही.';

  @override
  String get supplierStatusInsufficientExplain =>
      'या पुरवठादाराचे मूल्यमापन करण्यासाठी पुरेशी औषध बॅच किंवा अधिकृत सूचना माहिती उपलब्ध नाही. औषध बॅचेस जोडा किंवा अधिकृत CDSCO नोंदी आयात करा.';

  @override
  String get supplierTransparencyBanner =>
      'निर्देशक फक्त स्थानिक अधिकृत सूचना नोंदी आणि जोडलेल्या बॅचेसवर आधारित आहेत. कोणतेही बनावट जोखीम गुण दाखवले जात नाहीत.';

  @override
  String get supplierAddButton => 'पुरवठादार जोडा';

  @override
  String get supplierEditButton => 'पुरवठादार संपादित करा';

  @override
  String get supplierSaveButton => 'पुरवठादार जतन करा';

  @override
  String get supplierNameLabel => 'पुरवठादाराचे नाव';

  @override
  String get supplierNameHint => 'उदा. घाऊक वितरकाचे नाव';

  @override
  String get supplierNameRequired => 'कृपया पुरवठादाराचे नाव टाका.';

  @override
  String get supplierPhoneOptional => 'संपर्क क्रमांक (ऐच्छिक)';

  @override
  String get supplierPhoneHint => 'फोन नंबर किंवा संपर्क माहिती';

  @override
  String get supplierAddressOptional => 'पत्ता (ऐच्छिक)';

  @override
  String get supplierAddressHint => 'शहर, परिसर किंवा रस्ता';

  @override
  String get supplierRefIdOptional => 'ओळख / परवाना आयडी (ऐच्छिक)';

  @override
  String get supplierRefIdHint => 'उदा. GST, DL किंवा अंतर्गत आयडी';

  @override
  String get supplierSearchHint =>
      'पुरवठादाराचे नाव, संपर्क किंवा आयडी शोधा...';

  @override
  String get supplierSavedMsg => 'पुरवठादाराची माहिती ऑफलाइन जतन केली.';

  @override
  String get supplierEmptyTitle => 'अजून कोणताही पुरवठादार नोंदवलेला नाही.';

  @override
  String get supplierEmptyBody =>
      'पुरवलेले औषध बॅचेस जोडण्यासाठी आणि अधिकृत सूचना जुळण्या तपासण्यासाठी पुरवठादार जोडा.';

  @override
  String get supplierEmptyFiltered =>
      'या शोधाशी किंवा फिल्टरशी कोणताही पुरवठादार जुळत नाही.';

  @override
  String supplierMedicinesSupplied(int count) {
    return 'पुरवलेली औषधे ($count)';
  }

  @override
  String get supplierNoMedicinesLinked =>
      'या पुरवठादाराशी अजून कोणताही औषध बॅच जोडलेला नाही.';

  @override
  String get supplierOfficialAlertMatchesTitle => 'जुळणारे अधिकृत सूचना पुरावे';

  @override
  String get supplierAlertWarningText =>
      'इशारा: या पुरवठादाराने पुरवलेले एक औषध अधिकृत सूचना नोंदीशी जुळते.';

  @override
  String supplierAffectedBatchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रभावित बॅचेस',
      one: '1 प्रभावित बॅच',
    );
    return '$_temp0';
  }

  @override
  String supplierSupplyDateLabel(String date) {
    return 'पुरवठ्याची तारीख: $date';
  }

  @override
  String get supplierSourceRefLabel => 'स्रोत दस्तऐवज';

  @override
  String supplierUnknownSectionTitle(int count) {
    return 'अज्ञात पुरवठादाराची औषधे ($count)';
  }

  @override
  String get supplierUnknownSectionHint =>
      'ही जतन केलेली औषधे कोणत्याही नोंदणीकृत पुरवठादाराशी जोडलेली नाहीत. जोडण्यासाठी साठ्यात औषध संपादित करा.';

  @override
  String get supplierViewDetails => 'तपशील पहा';

  @override
  String get supplierNoOfficialDbNotice =>
      'सध्या कोणतीही अधिकृत CDSCO सूचना नोंद आयात केलेली नाही, त्यामुळे अधिकृत डेटा मिळेपर्यंत स्थिती अपुरी माहिती दिसेल.';

  @override
  String get historyScreenTitle => 'तपासणी इतिहास आणि अहवाल';

  @override
  String get historySearchHint => 'औषधाचे नाव किंवा बॅच क्रमांक शोधा...';

  @override
  String get historyFilterAll => 'सर्व';

  @override
  String get historySortNewest => 'नवीनतम';

  @override
  String get historySortOldest => 'सर्वात जुने';

  @override
  String get historyEmptyTitle => 'अजून कोणतीही तपासणी नोंद जतन केलेली नाही.';

  @override
  String get historyEmptyBody =>
      'पूर्ण झालेल्या औषध तपासण्या येथे आपोआप जतन होतील आणि ऑफलाइन उपलब्ध राहतील.';

  @override
  String get historyEmptyFiltered =>
      'या शोधाशी किंवा फिल्टरशी कोणतीही नोंद जुळत नाही.';

  @override
  String get historyErrorLoad => 'ऑफलाइन तपासणी इतिहास लोड करता आला नाही.';

  @override
  String get historyReportTitle => 'तपासणी अहवाल';

  @override
  String get historyVerifiedAt => 'तपासणीची तारीख व वेळ';

  @override
  String get historyMedicineDetailsSection => 'औषधाचा तपशील';

  @override
  String get historyOcrSection => 'मिळालेला OCR मजकूर';

  @override
  String get historyNoOcrCaptured =>
      'कोणताही OCR मजकूर उपलब्ध नाही (हाताने नोंदवलेली माहिती).';

  @override
  String get historyStatusExplanationSection => 'स्थिती आणि स्पष्टीकरण';

  @override
  String get historyExplainMatch =>
      'MATCH: उपलब्ध स्थानिक सूचना डेटाबेसमध्ये जुळणारी अधिकृत सूचना नोंद आढळली आहे. खात्री होईपर्यंत वापर किंवा विक्री करू नका.';

  @override
  String get historyExplainNearMatch =>
      'NEAR MATCH: काही तपशील सूचना नोंदीशी मिळतेजुळते आहेत, परंतु निश्चित जुळणीसाठी पुरावे पुरेसे नाहीत. फार्मासिस्ट किंवा अधिकृत स्रोताकडून तपासणी आवश्यक आहे.';

  @override
  String get historyExplainNotListed =>
      'NOT LISTED: सध्याच्या उपलब्ध सूचना डेटाबेसमध्ये कोणतीही जुळणारी नोंद आढळली नाही. यावरून औषध सुरक्षित, अस्सल किंवा मंजूर आहे असे सिद्ध होत नाही.';

  @override
  String get historyOfficialAlertSection => 'अधिकृत सूचना संदर्भ';

  @override
  String get historySourceOrganisation => 'स्रोत संस्था';

  @override
  String get historyPublicationDate => 'प्रकाशन तारीख';

  @override
  String get historyLastAlertDbUpdate => 'शेवटचा सूचना डेटाबेस अपडेट';

  @override
  String get historyNoAlertUpdateRecorded =>
      'अजून अधिकृत नोंदी अपडेट केलेल्या नाहीत';

  @override
  String get historyDatasetVersionLabel => 'डेटासेट आवृत्ती';

  @override
  String get historySampleAlertNotice =>
      'ही फक्त नमुना डेटाशी जुळणी आहे — अधिकृत CDSCO प्रकाशन नाही.';

  @override
  String get historyExportPdfButton => 'PDF अहवाल तयार करा व शेअर करा';

  @override
  String get historyExportingPdf => 'PDF तयार होत आहे...';

  @override
  String get historyPdfError =>
      'PDF अहवाल तयार किंवा शेअर करता आला नाही. कृपया पुन्हा प्रयत्न करा.';

  @override
  String get historyPdfDisclaimer =>
      'हा MediGuard ने तयार केलेला केवळ माहितीसाठी अहवाल आहे. हा औषधाच्या सुरक्षिततेचा किंवा सरकारी मंजुरीचा दाखला नाही.';

  @override
  String get historyPdfFontFallbackNote =>
      'assets/fonts/ मध्ये देवनागरी फॉन्ट उपलब्ध नसल्याने PDF मध्ये इंग्रजी लेबल्स वापरली आहेत.';

  @override
  String historyTotalRecords(int count) {
    return 'एकूण तपासण्या: $count';
  }

  @override
  String get historyViewReport => 'अहवाल पहा';

  @override
  String get historyDeleteTitle => 'अहवाल काढायचा का?';

  @override
  String historyDeleteBody(String batch) {
    return 'बॅच $batch ची ही तपासणी नोंद ऑफलाइन इतिहासातून काढायची का?';
  }

  @override
  String get historyDeletedMsg => 'तपासणी नोंद काढून टाकली.';

  @override
  String get commonDone => 'पूर्ण';

  @override
  String get commonUrl => 'URL';

  @override
  String get commonEdit => 'संपादित करा';

  @override
  String get commonCollapse => 'लपवा';

  @override
  String get commonRemove => 'काढून टाका';

  @override
  String get commonRestore => 'पुन्हा आणा';

  @override
  String get commonNotSet => 'सेट नाही';

  @override
  String get commonNotListed => 'नोंद नाही';

  @override
  String get commonNoneProvided => 'उपलब्ध नाही';

  @override
  String get comingSoonTitle => 'लवकरच येत आहे';

  @override
  String get comingSoonBody =>
      'ही सुविधा पुढील अपडेटमध्ये दिली जाईल. मुख्य ऑफलाइन पडताळणी सुविधा उपलब्ध आहेत.';

  @override
  String dbLastErrorLabel(String error) {
    return 'शेवटची त्रुटी: $error';
  }

  @override
  String get pdfReviewScreenTitle => 'PDF सूचना आयात पुनरावलोकन';

  @override
  String get pdfImportBtnLabel => 'अधिकृत CDSCO PDF आयात करा';

  @override
  String get pdfImportingDefault => 'PDF आयात होत आहे...';

  @override
  String get pdfOpeningPicker => 'फाइल निवडक उघडत आहे...';

  @override
  String pdfImportFailedMsg(String error) {
    return 'PDF आयात अयशस्वी झाली. सध्याच्या ऑफलाइन नोंदी सुरक्षित ठेवल्या आहेत. ($error)';
  }

  @override
  String pdfUpdateFailedMsg(String error) {
    return 'अपडेट तपासणी अयशस्वी झाली. सध्याच्या ऑफलाइन नोंदी सुरक्षित ठेवल्या आहेत. ($error)';
  }

  @override
  String pdfImportedFeedback(int added, int duplicates, int invalid) {
    return 'PDF आयात झाली: $added जोडल्या, $duplicates डुप्लिकेट, $invalid अवैध/अयशस्वी.';
  }

  @override
  String get pdfSummaryDialogTitle => 'PDF आयात सारांश';

  @override
  String get pdfSummaryTotalDetected => 'एकूण आढळलेल्या';

  @override
  String get pdfSummaryImported => 'आयात केलेल्या';

  @override
  String get pdfSummaryDuplicatesSkipped => 'वगळलेल्या डुप्लिकेट';

  @override
  String get pdfSummaryInvalidFailed => 'अवैध / अयशस्वी';

  @override
  String get pdfSummaryNeedsCorrection => 'दुरुस्ती आवश्यक';

  @override
  String get pdfSummarySource => 'स्रोत';

  @override
  String get pdfSummaryIssuingOrg => 'जारी करणारी संस्था';

  @override
  String get pdfSummaryReportingMonth => 'अहवाल महिना';

  @override
  String get pdfSummaryPublicationDate => 'प्रकाशन दिनांक';

  @override
  String get pdfSummarySourceUrl => 'स्रोत URL';

  @override
  String get pdfSummaryTrustStatus => 'विश्वासार्हता स्थिती';

  @override
  String get pdfSummaryOfficialTrust => 'अधिकृत नियामक PDF';

  @override
  String get pdfSummaryUnverifiedTrust => 'असत्यापित / नमुना आयात';

  @override
  String get pdfParserNotesTitle => 'पार्सर नोंदी';

  @override
  String get pdfMetaSectionTitle => 'दस्तऐवज स्रोत आणि अहवाल माहिती';

  @override
  String get pdfMetaSectionSubtitle =>
      'PDF मध्ये सापडलेले रकाने आधीच भरलेले आहेत. गहाळ माहिती रिकामी ठेवली आहे — फक्त खात्री केलेली माहिती बदला.';

  @override
  String get pdfAutoDetectedBadge => 'आपोआप शोधले';

  @override
  String get pdfMonthLabel => 'महिना';

  @override
  String get pdfYearLabel => 'वर्ष';

  @override
  String pdfStoredAs(String month) {
    return 'जतन केले जाईल: $month';
  }

  @override
  String get pdfMonthNotDetected =>
      'आढळले नाही — माहित असल्यास महिना आणि वर्ष निवडा.';

  @override
  String get pdfMonthPartialError =>
      'महिना आणि वर्ष दोन्ही निवडा, किंवा दोन्ही रिकामे ठेवा.';

  @override
  String get pdfPubDateHint => 'YYYY-MM-DD';

  @override
  String pdfPubDateSelectedHelper(String date) {
    return 'निवडले: $date (बदलण्यासाठी कॅलेंडर दाबा)';
  }

  @override
  String get pdfPubDateOptionalHelper =>
      'पर्यायी · कॅलेंडर दाबा किंवा YYYY-MM-DD लिहा';

  @override
  String get pdfPubDateFormatError =>
      'YYYY-MM-DD, DD/MM/YYYY वापरा किंवा तारीख निवडा.';

  @override
  String get pdfPubDateFixError =>
      'आयात करण्यापूर्वी प्रकाशन दिनांकाचे स्वरूप सुधारा.';

  @override
  String get pdfPickPubDateTooltip => 'प्रकाशन दिनांक निवडा';

  @override
  String get pdfClearPubDateTooltip => 'प्रकाशन दिनांक पुसा';

  @override
  String get pdfDefaultCategoryLabel => 'डीफॉल्ट प्रकार';

  @override
  String get pdfSourceOrgLabel => 'स्रोत संस्था';

  @override
  String get pdfSourceOrgHint => 'उदा. CDSCO, महाराष्ट्र FDA';

  @override
  String get pdfSourceOrgAutoHelper => 'PDF मधून आपोआप शोधले';

  @override
  String get pdfSourceOrgOptionalHelper => 'पर्यायी · माहित असल्यास बदला';

  @override
  String get pdfDocSourceLabel => 'दस्तऐवज स्रोत';

  @override
  String get pdfDocSourceHint => 'अधिकृत दस्तऐवजाचे नाव किंवा PDF फाइलनाव';

  @override
  String get pdfDocSourceHelper =>
      'लांब शीर्षके आणि फाइलनावे (अनेक ओळी) चालतात.';

  @override
  String get pdfSourceUrlLabel => 'अधिकृत स्रोत URL';

  @override
  String get pdfSourceUrlHelper =>
      'पर्यायी · फक्त HTTPS · पूर्ण URL जतन राहते.';

  @override
  String get pdfClearUrlTooltip => 'URL पुसा';

  @override
  String get pdfUrlSpacesError => 'URL मध्ये रिकाम्या जागा नसाव्यात.';

  @override
  String get pdfUrlInvalidError =>
      'वैध URL लिहा (उदा. https://cdsco.gov.in/...).';

  @override
  String get pdfUrlHttpsOnlyError =>
      'फक्त HTTPS URL ला परवानगी आहे (https:// ने सुरू व्हावी).';

  @override
  String get pdfUrlDomainError => 'URL डोमेन अपूर्ण वाटते (उदा. cdsco.gov.in).';

  @override
  String get pdfConfirmOfficialTitle =>
      'हा अधिकृत CDSCO / नियामक PDF असल्याची खात्री करा';

  @override
  String get pdfConfirmOfficialSubtitle =>
      'खूण न केलेली आयात असत्यापित/नमुना डेटा म्हणून दाखवली जाईल.';

  @override
  String pdfNeedsCorrectionHeading(int count) {
    return 'हाताने दुरुस्ती आवश्यक ($count)';
  }

  @override
  String get pdfNeedsCorrectionSubtitle =>
      'अनिश्चित किंवा अपूर्ण नोंदी डीफॉल्टपणे निवडलेल्या नाहीत आणि तुमच्या तपासणीशिवाय आयात होणार नाहीत. गहाळ बॅच नंबर स्वतःहून लिहू नका.';

  @override
  String pdfExtractedHeading(int selected, int total) {
    return 'काढलेल्या सूचना नोंदी ($selected / $total निवडल्या)';
  }

  @override
  String get pdfExtractedSubtitle =>
      'माहिती दुरुस्त करण्यासाठी संपादित करा किंवा काढण्यासाठी काढून टाका दाबा.';

  @override
  String pdfDuplicatesHeading(int count) {
    return 'वगळलेल्या डुप्लिकेट ($count)';
  }

  @override
  String pdfFailedHeading(int count) {
    return 'अयशस्वी / न वाचता आलेल्या ओळी ($count)';
  }

  @override
  String get pdfStatDetected => 'आढळलेल्या';

  @override
  String get pdfStatReady => 'तयार';

  @override
  String get pdfStatDuplicates => 'डुप्लिकेट';

  @override
  String get pdfStatNeedsReview => 'तपासणी आवश्यक';

  @override
  String get pdfStatFailed => 'अयशस्वी';

  @override
  String get pdfSaveOfflineProgress => 'ऑफलाइन डेटाबेसमध्ये जतन होत आहे...';

  @override
  String pdfImportCountButton(int count) {
    return '$count नोंदी ऑफलाइन आयात करा';
  }

  @override
  String get pdfNoRecordsSelectedError =>
      'आयातीसाठी एकही नोंद निवडलेली नाही. किमान एक ओळ निवडा किंवा रद्द करा.';

  @override
  String pdfCommitErrorMsg(String error) {
    return 'नोंदी जतन करता आल्या नाहीत. आधीचा ऑफलाइन डेटा सुरक्षित आहे. ($error)';
  }

  @override
  String get pdfLeaveBlankIfUnknown => 'माहित नसल्यास रिकामे ठेवा';

  @override
  String get pdfMedNameLabel => 'औषध / उत्पादनाचे नाव';

  @override
  String get pdfBatchLabel => 'बॅच नंबर';

  @override
  String get pdfStateLabel => 'राज्य';

  @override
  String get pdfManufacturerLabel => 'उत्पादक';

  @override
  String get pdfMfgDateLabel => 'उत्पादन दिनांक (MFG)';

  @override
  String get pdfExpDateLabel => 'अंतिम दिनांक (EXP)';

  @override
  String pdfRemovedRowLabel(String label) {
    return 'काढून टाकले: $label';
  }

  @override
  String get pdfCategoryNsq => 'NSQ';

  @override
  String get pdfCategorySpurious => 'बनावट (Spurious)';

  @override
  String get pdfCategoryMisbranded => 'चुकीचे लेबल (Misbranded)';

  @override
  String get alertStatTotal => 'एकूण';

  @override
  String get alertStatIncomplete => 'अपूर्ण';

  @override
  String get alertStatSample => 'नमुना';

  @override
  String get alertFilterAll => 'सर्व';

  @override
  String get alertFilterByMonth => 'अहवाल महिन्यानुसार गाळा';

  @override
  String get alertAllMonths => 'सर्व महिने';

  @override
  String get alertSearchHintFull => 'औषध, बॅच, उत्पादक, प्रकार, राज्य शोधा...';

  @override
  String get alertSafetyNotice =>
      'सुरक्षा सूचना: यादीत नाही (NOT LISTED) याचा अर्थ सुरक्षित किंवा मंजूर असा कधीही होत नाही. अधिकृत NSQ/बनावट नोंदी आणि अपूर्ण किंवा नमुना नोंदी स्पष्टपणे वेगळ्या पहा.';

  @override
  String get alertDbStatusError =>
      'स्थानिक सूचना डेटाबेस स्थिती लोड करता आली नाही.';

  @override
  String get alertReadRecordsError => 'ऑफलाइन सूचना नोंदी वाचता आल्या नाहीत.';

  @override
  String get alertBatchNotAvailable => 'बॅच: उपलब्ध नाही';

  @override
  String alertBatchLabel(String batch) {
    return 'बॅच: $batch';
  }

  @override
  String get alertCategoryLabel => 'प्रकार';

  @override
  String get alertSourceDocLabel => 'स्रोत दस्तऐवज';

  @override
  String get alertDetailsLabel => 'तपशील';

  @override
  String get vrAlertType => 'सूचना प्रकार';

  @override
  String get vrAlertDate => 'सूचना दिनांक';

  @override
  String get vrRecordBatch => 'नोंद बॅच';

  @override
  String get vrRecordMedicine => 'नोंद औषध';

  @override
  String get vrRecordManufacturer => 'नोंद उत्पादक';

  @override
  String get vrNotListedInRecord => 'नोंदीत दिलेले नाही';

  @override
  String get vrRecordMfg => 'नोंद उत्पादन दिनांक';

  @override
  String get vrRecordExp => 'नोंद अंतिम दिनांक';

  @override
  String get vrRecordStatus => 'नोंद स्थिती';

  @override
  String get vrIncompleteStatus => 'अपूर्ण / असत्यापित — हाताने खात्री करा';

  @override
  String get vrAllergyFlag => 'ॲलर्जी खूण';

  @override
  String get vrAdditionalInfo => 'अतिरिक्त माहिती';

  @override
  String vrDatasetFooter(int count, String version) {
    return '$count स्थानिक नोंदींवर ऑफलाइन तपासले · डेटासेट: $version';
  }

  @override
  String vrScannedVsRecord(String scanned, String record) {
    return 'स्कॅन: $scanned · नोंद: $record';
  }

  @override
  String get ocrBatchHint => 'उदा. KVR-2409A';

  @override
  String get ocrMedicineHint => 'उदा. Ceftrilax 250';

  @override
  String get ocrDateHint => 'MM/YYYY किंवा DD/MM/YYYY';

  @override
  String get ocrMfgBadge => 'उत्पादन';

  @override
  String get ocrExpBadge => 'अंतिम';

  @override
  String get custMyMedicinesEmpty => 'सध्या कोणतीही सक्रिय औषधे नाहीत.';

  @override
  String get custMarkFinishedTitle => 'संपले म्हणून चिन्हांकित करायचे का?';

  @override
  String custMarkFinishedBody(String medicine) {
    return '$medicine माझ्या औषधांमधून काढायचे का?';
  }

  @override
  String get custFinishedBtn => 'संपले';

  @override
  String get custAllergyAddLabel => 'घटक किंवा औषध गट जोडा';

  @override
  String get custAllergyHint => 'उदा. सल्फा औषधे';

  @override
  String get custAllergyAddBtn => 'जोडा';

  @override
  String get shopPickExpiryRequired =>
      'जतन करण्यापूर्वी कृपया अंतिम दिनांक निवडा.';
}
