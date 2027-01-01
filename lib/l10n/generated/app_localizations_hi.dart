// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'मेडीगार्ड';

  @override
  String get appFullTitle => 'दवा सत्यापन प्रणाली';

  @override
  String get appSubtitle => 'CDSCO NSQ बैच जांच';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get save => 'सहेजें';

  @override
  String get saveChanges => 'बदलाव सहेजें';

  @override
  String get edit => 'संपादित करें';

  @override
  String get close => 'बंद करें';

  @override
  String get logout => 'लॉगआउट';

  @override
  String get alerts => 'अलर्ट';

  @override
  String alertsCount(int count) {
    return 'अलर्ट ($count)';
  }

  @override
  String get viewAll => 'सभी देखें';

  @override
  String get openAlerts => 'अलर्ट खोलें';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get home => 'होम';

  @override
  String get overview => 'सारांश';

  @override
  String get needsAction => 'कार्रवाई आवश्यक';

  @override
  String get needsAttention => 'ध्यान देना आवश्यक';

  @override
  String latestAlertListLoaded(String version) {
    return 'ताज़ा अलर्ट सूची लोड की गई: $version';
  }

  @override
  String get offlineReady => 'ऑफ़लाइन उपलब्ध';

  @override
  String get languageAndAudioTitle => 'भाषा और ऑडियो अलर्ट';

  @override
  String get selectLanguage => 'ऐप और आवाज़ की भाषा';

  @override
  String get selectGuidanceRole => 'मार्गदर्शन भूमिका';

  @override
  String get autoReadToggleLabel => 'जांच परिणाम स्वतः बोलकर सुनाएं';

  @override
  String get autoReadToggleSubtitle =>
      'उपलब्ध होने पर ऑफ़लाइन डिवाइस आवाज़ का उपयोग करता है';

  @override
  String get rolePharmacist => 'फार्मासिस्ट';

  @override
  String get roleAshaWorker => 'आशा कार्यकर्ता';

  @override
  String get roleShopkeeper => 'दुकानदार';

  @override
  String get userRoleVendor => 'निर्माता / वेंडर';

  @override
  String get userRoleVendorSubtitle => 'दवा निर्माता या प्राथमिक वितरक';

  @override
  String get userRoleSupplier => 'सप्लायर / वितरक';

  @override
  String get userRoleSupplierSubtitle => 'थोक वितरक एवं स्टॉकिस्ट';

  @override
  String get userRoleShopkeeper => 'दुकानदार';

  @override
  String get userRoleShopkeeperSubtitle => 'खुदरा फ़ार्मेसी या मेडिकल स्टोर';

  @override
  String get userRoleCustomer => 'ग्राहक';

  @override
  String get userRoleCustomerSubtitle => 'उपयोग से पहले दवा जांचें';

  @override
  String get whoAreYou => 'आपकी भूमिका क्या है?';

  @override
  String get selectRoleToContinue => 'आगे बढ़ने के लिए अपनी भूमिका चुनें';

  @override
  String get backToRoles => 'भूमिकाओं पर वापस जाएं';

  @override
  String get changeRole => 'भूमिका बदलें';

  @override
  String get selectedRole => 'चुनी गई भूमिका';

  @override
  String get signInOrCreateAccount => 'साइन इन करें या नया खाता बनाएं';

  @override
  String continueAsRole(String role) {
    return 'अपने पोर्टल के लिए $role के रूप में आगे बढ़ें।';
  }

  @override
  String get login => 'लॉगिन';

  @override
  String get registerNewUser => 'पंजीकरण (नया उपयोगकर्ता)';

  @override
  String get register => 'पंजीकरण करें';

  @override
  String roleLoginTitle(String role) {
    return '$role लॉगिन';
  }

  @override
  String roleRegistrationTitle(String role) {
    return '$role पंजीकरण';
  }

  @override
  String get welcomeBack => 'पुनः स्वागत है';

  @override
  String welcomeName(String name) {
    return 'स्वागत है, $name';
  }

  @override
  String helloName(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String signInToRoleAccount(String role) {
    return 'अपने $role खाते में साइन इन करें';
  }

  @override
  String get createYourAccount => 'अपना खाता बनाएं';

  @override
  String registeringAsRole(String role) {
    return '$role के रूप में पंजीकरण';
  }

  @override
  String get email => 'ईमेल';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get password => 'पासवर्ड';

  @override
  String get enterPasswordHint => 'अपना पासवर्ड लिखें';

  @override
  String get showPassword => 'पासवर्ड दिखाएं';

  @override
  String get hidePassword => 'पासवर्ड छिपाएं';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get fullNameHint => 'अपना पूरा नाम लिखें';

  @override
  String get phoneNumber10Digits => 'फ़ोन नंबर (10 अंक)';

  @override
  String get phone => 'फ़ोन';

  @override
  String get passwordMin8 => 'पासवर्ड (कम से कम 8 अक्षर)';

  @override
  String get minimum8CharsHint => 'कम से कम 8 अक्षर';

  @override
  String get confirmPassword => 'पासवर्ड की पुष्टि करें';

  @override
  String get reenterPasswordHint => 'पासवर्ड दोबारा लिखें';

  @override
  String get demoBadge => 'डेमो';

  @override
  String demoCredentialsFor(String role) {
    return '$role डेमो लॉगिन विवरण:';
  }

  @override
  String get useDemoAccount => 'डेमो खाते का उपयोग करें';

  @override
  String get accountCreatedLogin =>
      'खाता बन गया! कृपया अपने विवरण से लॉगिन करें।';

  @override
  String get somethingWentWrong => 'कुछ गलत हो गया। कृपया फिर से प्रयास करें।';

  @override
  String get errorEmailEmpty => 'कृपया अपना ईमेल पता लिखें।';

  @override
  String get errorEmailInvalid => 'कृपया मान्य ईमेल पता लिखें।';

  @override
  String get errorPasswordEmpty => 'कृपया अपना पासवर्ड लिखें।';

  @override
  String get errorPasswordMin8 => 'पासवर्ड कम से कम 8 अक्षरों का होना चाहिए।';

  @override
  String get errorConfirmPasswordEmpty => 'कृपया पासवर्ड की पुष्टि करें।';

  @override
  String get errorPasswordsMismatch => 'दोनों पासवर्ड मेल नहीं खा रहे हैं।';

  @override
  String get errorFullNameEmpty => 'कृपया अपना पूरा नाम लिखें।';

  @override
  String get errorPhoneEmpty => 'कृपया 10 अंकों का फ़ोन नंबर लिखें।';

  @override
  String get errorPhoneInvalid => 'फ़ोन नंबर ठीक 10 अंकों का होना चाहिए।';

  @override
  String get errorNameEmpty => 'कृपया अपना नाम लिखें।';

  @override
  String get errorAgeInvalid => 'कृपया मान्य आयु लिखें।';

  @override
  String get errorCityEmpty => 'कृपया अपना शहर लिखें।';

  @override
  String get errorShopNameEmpty => 'कृपया दुकान का नाम लिखें।';

  @override
  String get errorOwnerNameEmpty => 'कृपया मालिक का नाम लिखें।';

  @override
  String get errorShopAddressEmpty => 'कृपया दुकान का पता लिखें।';

  @override
  String get errorBusinessNameEmpty => 'कृपया व्यवसाय का नाम लिखें।';

  @override
  String get errorRegionEmpty => 'कृपया क्षेत्र लिखें।';

  @override
  String get profileAndSettings => 'प्रोफ़ाइल और सेटिंग्स';

  @override
  String get editProfile => 'प्रोफ़ाइल संपादित करें';

  @override
  String get profileUpdated => 'प्रोफ़ाइल अपडेट हो गई।';

  @override
  String get shopName => 'दुकान का नाम';

  @override
  String get ownerName => 'मालिक का नाम';

  @override
  String get shopAddress => 'दुकान का पता';

  @override
  String get name => 'नाम';

  @override
  String get age => 'आयु';

  @override
  String get city => 'शहर';

  @override
  String get company => 'कंपनी';

  @override
  String get region => 'क्षेत्र';

  @override
  String get businessName => 'व्यवसाय का नाम';

  @override
  String get owner => 'मालिक';

  @override
  String rolePortal(String role) {
    return '$role पोर्टल';
  }

  @override
  String get shopkeeperPortal => 'दुकानदार पोर्टल';

  @override
  String get customerPortal => 'ग्राहक पोर्टल';

  @override
  String get vendorPortal => 'वेंडर पोर्टल';

  @override
  String get supplierPortal => 'सप्लायर पोर्टल';

  @override
  String get menuScanMedicine => 'दवा स्कैन करें';

  @override
  String get menuAddPurchase => 'खरीद जोड़ें';

  @override
  String get menuPurchaseLog => 'खरीद लॉग';

  @override
  String get menuGovAlertList => 'सरकारी अलर्ट सूची';

  @override
  String get menuGovAlertListFull => 'सरकारी अलर्ट सूची (तालिका और PDF)';

  @override
  String get menuSuppliers => 'सप्लायर';

  @override
  String get menuExpiryReminders => 'एक्सपायरी रिमाइंडर';

  @override
  String get menuReports => 'रिपोर्ट';

  @override
  String get menuMyMedicines => 'मेरी दवाएं';

  @override
  String get menuAddMedicine => 'दवा जोड़ें';

  @override
  String get menuMyAllergies => 'मेरी एलर्जी';

  @override
  String get menuScanHistory => 'स्कैन इतिहास';

  @override
  String get menuSupplierRequests => 'सप्लायर अनुरोध';

  @override
  String get menuCompanyAlerts => 'कंपनी अलर्ट';

  @override
  String get menuNotifications => 'सूचनाएं';

  @override
  String get menuCompanyStockLog => 'कंपनी स्टॉक लॉग';

  @override
  String get menuRequestMedicines => 'दवा अनुरोध करें';

  @override
  String get menuMyRequests => 'मेरे अनुरोध';

  @override
  String get menuAlertList => 'अलर्ट सूची';

  @override
  String get menuAddStock => 'स्टॉक जोड़ें';

  @override
  String get menuViewSupplierRequests => 'सप्लायर अनुरोध देखें';

  @override
  String get matchedBatches => 'मैच हुए बैच';

  @override
  String get nearMatches => 'लगभग मैच';

  @override
  String get expiringIn30Days => '30 दिनों में समाप्त';

  @override
  String get supplierWarnings => 'सप्लायर चेतावनियां';

  @override
  String get matchedAndNearMatches => 'मैच और लगभग मैच';

  @override
  String get expiringSoon => 'जल्द समाप्त होने वाली';

  @override
  String get recentScans => 'हाल के स्कैन';

  @override
  String get noActiveMedicines => 'कोई सक्रिय दवा नहीं है।';

  @override
  String get markAsFinishedTitle => 'समाप्त चिह्नित करें?';

  @override
  String removeFromMyMedicines(String medicine) {
    return 'क्या $medicine को मेरी दवाओं से हटाना चाहते हैं?';
  }

  @override
  String get finished => 'समाप्त';

  @override
  String get newRequests => 'नए अनुरोध';

  @override
  String get accepted => 'स्वीकृत';

  @override
  String get responded => 'उत्तर दिया गया';

  @override
  String get noNewRequests => 'कोई नया अनुरोध नहीं है।';

  @override
  String get companyBatchAlerts => 'कंपनी बैच अलर्ट';

  @override
  String get companies => 'कंपनियां';

  @override
  String get medicinesInStock => 'स्टॉक में दवाएं';

  @override
  String get pendingRequests => 'लंबित अनुरोध';

  @override
  String get stockByCompany => 'कंपनी के अनुसार स्टॉक';

  @override
  String get viewStockLog => 'स्टॉक लॉग देखें';

  @override
  String unitsLeft(int count) {
    return '$count शेष';
  }

  @override
  String daysLeft(int count) {
    return '$count दिन शेष';
  }

  @override
  String unitsCount(int count) {
    return '$count इकाइयां';
  }

  @override
  String get offlineOcr => 'ऑफ़लाइन OCR';

  @override
  String get captureAndScan => 'फ़ोटो लें और स्कैन करें';

  @override
  String get gallery => 'गैलरी';

  @override
  String get packagingAuto => 'ऑटो';

  @override
  String get packagingStrip => 'पत्ता / स्ट्रिप';

  @override
  String get packagingBottle => 'बोतल';

  @override
  String get packagingCarton => 'डिब्बा / कार्टन';

  @override
  String alignFrameHint(String format) {
    return '$format को फ्रेम के अंदर रखें · फ़ोकस के लिए टैप करें';
  }

  @override
  String get typeOrPasteBatch => 'या बैच नंबर लिखें / पेस्ट करें';

  @override
  String get checkMedicine => 'दवा जांचें';

  @override
  String get viewDetails => 'विवरण देखें';

  @override
  String get listen => 'सुनें';

  @override
  String get scannedVerifiedDetails => 'स्कैन और जांची गई जानकारी';

  @override
  String get batchRequiredError => 'कृपया बैच नंबर लिखें या स्कैन करें।';

  @override
  String get startingCamera => 'कैमरा शुरू हो रहा है...';

  @override
  String get cameraPermissionRequired =>
      'दवा की पैकेजिंग स्कैन करने के लिए कैमरा अनुमति आवश्यक है।';

  @override
  String get cameraPermissionPermanent =>
      'कैमरा अनुमति स्थायी रूप से बंद है। सेटिंग्स में चालू करें या गैलरी से फ़ोटो चुनें।';

  @override
  String get cameraUnavailable =>
      'कैमरा प्रीव्यू उपलब्ध नहीं है। पुनः प्रयास करें या गैलरी से फ़ोटो चुनें।';

  @override
  String get grantCameraPermission => 'कैमरा अनुमति दें';

  @override
  String get openAppSettings => 'ऐप सेटिंग्स खोलें';

  @override
  String get retryCamera => 'कैमरा फिर से शुरू करें';

  @override
  String get detailsOnlyCustomer =>
      'केवल जानकारी। मेरी दवाओं में कुछ सहेजा नहीं जाएगा।';

  @override
  String get detailsOnlyShopkeeper =>
      'केवल जानकारी। खरीद लॉग में कुछ नहीं जोड़ा जाएगा।';

  @override
  String get ocrErrorGeneric =>
      'ऑफ़लाइन टेक्स्ट पहचान विफल रही। पुनः प्रयास करें या बैच नंबर मैन्युअल लिखें।';

  @override
  String get verificationErrorDb =>
      'ऑफ़लाइन जांच के लिए लोकल डेटाबेस खुल नहीं सका। कृपया पुनः प्रयास करें।';

  @override
  String get reviewScannedTitle => 'स्कैन जानकारी की समीक्षा करें';

  @override
  String get onDeviceOcrComplete => 'ऑफ़लाइन OCR पूरा हुआ';

  @override
  String get medicineNameLabel => 'दवा का नाम';

  @override
  String get batchNumberLabel => 'बैच नंबर';

  @override
  String get mfgDateLabel => 'निर्माण तिथि (MFG)';

  @override
  String get expDateLabel => 'समाप्ति तिथि (EXP)';

  @override
  String get manufacturerLabel => 'निर्माता कंपनी';

  @override
  String get rescan => 'फिर स्कैन करें';

  @override
  String get verifyMedicine => 'दवा सत्यापित करें';

  @override
  String get viewRawOcrText => 'मूल OCR टेक्स्ट देखें';

  @override
  String get noTextCaptured => 'कोई टेक्स्ट नहीं मिला';

  @override
  String linesRecognized(int count) {
    return '$count पंक्तियां पहचानी गईं';
  }

  @override
  String get batchRequiredForVerification => 'जांच के लिए बैच नंबर आवश्यक है।';

  @override
  String fieldsNeedReview(int count) {
    return 'सत्यापन से पहले $count फ़ील्ड की जांच करें';
  }

  @override
  String get allFieldsHighConfidence =>
      'सभी जानकारी स्पष्ट रूप से पढ़ी गई — कृपया पुष्टि करें';

  @override
  String get verificationResultTitle => 'सत्यापन परिणाम';

  @override
  String get doneScanAgain => 'पूर्ण / फिर स्कैन करें';

  @override
  String get statusMatch => 'मैच (MATCH)';

  @override
  String get statusNearMatch => 'लगभग मैच (NEAR MATCH)';

  @override
  String get statusNotListed => 'सूचीबद्ध नहीं (NOT LISTED)';

  @override
  String get statusMatchSubtitle =>
      'अलर्ट रिकॉर्ड से मिलान मिला — पुष्टि तक उपयोग या बिक्री न करें';

  @override
  String get statusNearMatchSubtitle =>
      'कुछ विवरण अलर्ट रिकॉर्ड से मिलते-जुलते हैं — जांच आवश्यक है';

  @override
  String get statusNotListedSubtitle =>
      'सूचीबद्ध नहीं होने का अर्थ सुरक्षित या स्वीकृत नहीं है';

  @override
  String get sampleDatasetBadge => 'नमूना लोकल डेटा — आधिकारिक CDSCO डेटा नहीं';

  @override
  String get medicineDetailsChecked => 'जांची गई दवा का विवरण';

  @override
  String get matchingInformation => 'मिलान विवरण';

  @override
  String get alertRecordSource => 'अलर्ट रिकॉर्ड स्रोत';

  @override
  String get whatResultMeans => 'इस परिणाम का अर्थ';

  @override
  String get recommendedNextSteps => 'आगे क्या करें';

  @override
  String get roleBasedGuidance => 'आपकी भूमिका के अनुसार मार्गदर्शन';

  @override
  String get notProvided => 'उपलब्ध नहीं';

  @override
  String get otherPotentialMatches => 'अन्य संभावित मिलान';

  @override
  String get audioAlertTitle => 'ऑडियो अलर्ट';

  @override
  String get audioPlay => 'चलाएं';

  @override
  String get audioPause => 'रोकें';

  @override
  String get audioStop => 'बंद करें';

  @override
  String get audioReplay => 'दोहराएं';

  @override
  String get audioPlaying => 'परिणाम बोलकर सुनाया जा रहा है...';

  @override
  String get audioPaused => 'ऑडियो रुका हुआ है';

  @override
  String get audioStopped => 'परिणाम और आगे के कदम सुनने के लिए चलाएं दबाएं।';

  @override
  String get dbStatusTitle => 'ऑफ़लाइन अलर्ट डेटाबेस स्थिति';

  @override
  String get dbCheckUpdates => 'अपडेट जांचें';

  @override
  String get dbCheckingUpdates => 'अपडेट जांचा जा रहा है...';

  @override
  String get dbIncompleteLabel => 'अपूर्ण — केवल नमूना डेटा';

  @override
  String get dbOutdatedLabel => 'पुराना — अपडेट की सलाह';

  @override
  String get dbOfficialLoadedLabel => 'आधिकारिक डेटा उपलब्ध';

  @override
  String get dbOnline => 'ऑनलाइन';

  @override
  String get dbOffline => 'ऑफ़लाइन';

  @override
  String get dbChecking => 'जांच रहा है...';

  @override
  String get dbUnknown => 'अज्ञात';

  @override
  String get dbTotalRecords => 'कुल अलर्ट रिकॉर्ड';

  @override
  String get dbCoveragePeriod => 'कवरेज अवधि';

  @override
  String get dbLastUpdate => 'अंतिम अपडेट';

  @override
  String get dbDatasetVersion => 'डेटासेट संस्करण';

  @override
  String get dbLastAttempt => 'पिछले प्रयास की स्थिति';

  @override
  String get searchAlertsLabel => 'दवा, बैच, निर्माता या राज्य खोजें';

  @override
  String get searchAlertsHint => 'दवा का नाम, बैच या राज्य लिखें...';

  @override
  String get colMedicineSource => 'दवा / स्रोत';

  @override
  String get colBatch => 'बैच';

  @override
  String get colCategory => 'श्रेणी';

  @override
  String get noMatchingAlerts =>
      'लोकल ऑफ़लाइन डेटाबेस में कोई मेल खाने वाला रिकॉर्ड नहीं मिला।';

  @override
  String get openOriginalPdf => 'मूल PDF खोलें';

  @override
  String get noPdfBundled => 'अभी तक ऐप में कोई मूल PDF शामिल नहीं है।';

  @override
  String get alertStatusLabel => 'सत्यापन स्थिति';

  @override
  String get alertTypeLabel => 'अलर्ट प्रकार';

  @override
  String get allergyFlagLabel => 'एलर्जी चेतावनी';

  @override
  String get quantityLabel => 'मात्रा';

  @override
  String get supplierLabel => 'सप्लायर';

  @override
  String get selectExpiryDate => 'समाप्ति तिथि चुनें';

  @override
  String get saveMedicine => 'दवा सहेजें';

  @override
  String get savePurchase => 'खरीद सहेजें';

  @override
  String get addAllergy => 'एलर्जी जोड़ें';

  @override
  String get submitRequest => 'अनुरोध भेजें';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get inventoryDashboardTitle => 'दवा इन्वेंटरी और एक्सपायरी';

  @override
  String get inventoryTabAll => 'सभी';

  @override
  String get inventoryTabExpiringSoon => '30 दिन में समाप्ति';

  @override
  String get inventoryTabExpired => 'समाप्त';

  @override
  String get inventoryTabUnknown => 'तिथि नहीं';

  @override
  String get expiryStatusExpired => 'समाप्त';

  @override
  String get expiryStatusExpiringSoon => 'जल्द समाप्त';

  @override
  String get expiryStatusSafeRange => '30 दिन से अधिक शेष';

  @override
  String get expiryStatusUnknown => 'अज्ञात समाप्ति तिथि';

  @override
  String get expirySafetyDisclaimer =>
      'समाप्ति तिथि 30 दिन से अधिक दूर होने का अर्थ यह नहीं है कि दवा सुरक्षित, असली या स्वीकृत है। कृपया बैच अलर्ट और पैकेजिंग भी जांचें।';

  @override
  String expiryDaysRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन शेष',
      one: '1 दिन शेष',
      zero: 'आज समाप्त हो रही है',
    );
    return '$_temp0';
  }

  @override
  String expiryDaysOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन पहले समाप्त',
      one: '1 दिन पहले समाप्त',
    );
    return '$_temp0';
  }

  @override
  String get expiryDateNotSet => 'समाप्ति तिथि दर्ज नहीं है';

  @override
  String expiryDateAdded(String date) {
    return 'जोड़ा गया: $date';
  }

  @override
  String get expirySearchHint => 'दवा, बैच, निर्माता या सप्लायर खोजें...';

  @override
  String get expiryEmptyInventory =>
      'आपकी ऑफ़लाइन इन्वेंटरी में अभी कोई दवा सहेजी नहीं गई है।';

  @override
  String get expiryEmptyFiltered => 'इस फ़िल्टर से कोई दवा मेल नहीं खाती।';

  @override
  String get expiryAddMedicine => 'दवा जोड़ें';

  @override
  String get expiryEditMedicine => 'दवा संपादित करें';

  @override
  String get expiryDeleteMedicine => 'हटाएं';

  @override
  String get expiryDeleteConfirmTitle => 'दवा हटाएं?';

  @override
  String expiryDeleteConfirmBody(String medicine, String batch) {
    return 'क्या $medicine ($batch) को इन्वेंटरी से हटाकर इसके लंबित रिमाइंडर रद्द करें?';
  }

  @override
  String get expirySaveChanges => 'बदलाव सहेजें';

  @override
  String get expirySaveToInventory => 'इन्वेंटरी में सहेजें';

  @override
  String get expiryMfgDateOptional => 'निर्माण तिथि (वैकल्पिक)';

  @override
  String get expiryDateOptional => 'समाप्ति तिथि (वैकल्पिक)';

  @override
  String get expirySupplierHint => 'सप्लायर या फ़ार्मेसी का नाम लिखें';

  @override
  String get expiryOcrPrefillBanner =>
      'ऑफ़लाइन OCR स्कैन से जानकारी भरी गई है। सहेजने से पहले हर फ़ील्ड जांचें और सुधारें।';

  @override
  String get expirySavedMessage => 'दवा ऑफ़लाइन इन्वेंटरी में सहेजी गई।';

  @override
  String expirySavedWithReminders(int count) {
    return 'सहेजा गया। $count ऑफ़लाइन एक्सपायरी रिमाइंडर सेट किए गए।';
  }

  @override
  String get expiryDeletedMessage =>
      'दवा हटा दी गई और लंबित रिमाइंडर रद्द किए गए।';

  @override
  String get expiryFieldRequired => 'यह फ़ील्ड आवश्यक है।';

  @override
  String get expiryInvalidQuantity => 'कृपया सही मात्रा दर्ज करें (1 या अधिक)।';

  @override
  String get expiryInvalidDateOrder =>
      'समाप्ति तिथि निर्माण तिथि से पहले नहीं हो सकती।';

  @override
  String get expiryDatePickerClear => 'तिथि हटाएं';

  @override
  String get expiryDatePickerHint => 'तिथि चुनने के लिए कैलेंडर दबाएं';

  @override
  String get expiryNotifCardTitle => 'ऑफ़लाइन एक्सपायरी सूचनाएं';

  @override
  String expiryNotifScheduledCount(int count) {
    return '$count रिमाइंडर ऑफ़लाइन सेट हैं (30 दिन, 7 दिन, अंतिम दिन)';
  }

  @override
  String get expiryNotifPermissionNeeded =>
      'रिमाइंडर दिखाने के लिए Android सूचना अनुमति चालू करें।';

  @override
  String get expiryNotifEnableButton => 'सूचनाएं चालू करें';

  @override
  String get expiryNotifRescheduleButton => 'रिमाइंडर अपडेट करें';

  @override
  String expiryNotifRescheduledMsg(int count) {
    return 'ऑफ़लाइन रिमाइंडर रीफ़्रेश किए गए ($count सेट)।';
  }

  @override
  String get expiryNotifChannelName => 'दवा एक्सपायरी रिमाइंडर';

  @override
  String get expiryNotifChannelDesc =>
      'दवा समाप्त होने से 30 दिन पहले, 7 दिन पहले और अंतिम दिन ऑफ़लाइन सूचना।';

  @override
  String expiryNotifTitle30(String medicine) {
    return '30 दिन में समाप्ति: $medicine';
  }

  @override
  String expiryNotifBody30(String batch, String date) {
    return 'बैच $batch की समाप्ति तिथि $date है (30 दिन शेष)। स्टॉक की जांच करें।';
  }

  @override
  String expiryNotifTitle7(String medicine) {
    return '7 दिन में समाप्त: $medicine';
  }

  @override
  String expiryNotifBody7(String batch, String date) {
    return 'बैच $batch की समाप्ति तिथि $date है (7 दिन शेष)। उपयोग या बिक्री से पहले जांचें।';
  }

  @override
  String expiryNotifTitle0(String medicine) {
    return 'आज समाप्त: $medicine';
  }

  @override
  String expiryNotifBody0(String batch, String date) {
    return 'बैच $batch आज ($date) समाप्त हो रहा है। समाप्त दवा न बेचें और न उपयोग करें।';
  }

  @override
  String get expirySavedSuppliersHint => 'सहेजे गए सप्लायर:';

  @override
  String get expiryClear => 'साफ़ करें';

  @override
  String get expiryNotesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String expiryVerificationAlertBadge(String status) {
    return 'अलर्ट जांच: $status';
  }

  @override
  String get expiryNoAlertInLocalDb => 'स्थानीय अलर्ट सूची में नहीं मिली';

  @override
  String get expiryScanWithOcr => 'OCR से स्कैन करें';

  @override
  String get expiryDateAddedLabel => 'इन्वेंटरी में जोड़े जाने की तिथि';

  @override
  String get expirySupplyDateOptional => 'आपूर्ति तिथि (वैकल्पिक)';

  @override
  String get supplierDashboardTitle => 'सप्लायर जोखिम निगरानी';

  @override
  String get supplierStatTotal => 'सप्लायर';

  @override
  String get supplierStatAlertMatches => 'अलर्ट मिलान';

  @override
  String get supplierStatAffectedBatches => 'प्रभावित बैच';

  @override
  String get supplierStatInsufficient => 'अपर्याप्त डेटा';

  @override
  String get supplierFilterAll => 'सभी';

  @override
  String get supplierFilterAlertMatches => 'अलर्ट मिलान';

  @override
  String get supplierFilterNoAlerts => 'कोई अलर्ट नहीं';

  @override
  String get supplierFilterInsufficient => 'अपर्याप्त डेटा';

  @override
  String get supplierStatusAlertMatch => 'आधिकारिक अलर्ट मिलान मिला';

  @override
  String get supplierStatusNoAlerts => 'कोई मेल खाता आधिकारिक अलर्ट नहीं';

  @override
  String get supplierStatusInsufficient => 'अपर्याप्त जानकारी';

  @override
  String get supplierStatusAlertExplain =>
      'इस सप्लायर से जुड़े एक या अधिक बैच आधिकारिक अलर्ट रिकॉर्ड से मेल खाते हैं। इसका अर्थ यह नहीं है कि अन्य सभी बैच प्रभावित हैं या सप्लायर धोखेबाज है।';

  @override
  String get supplierStatusNoAlertsExplain =>
      'उपलब्ध ऑफ़लाइन डेटाबेस में कोई मेल खाता आधिकारिक अलर्ट नहीं मिला। इससे सप्लायर की विश्वसनीयता या दवा की सुरक्षा प्रमाणित नहीं होती।';

  @override
  String get supplierStatusInsufficientExplain =>
      'इस सप्लायर के मूल्यांकन के लिए पर्याप्त दवा बैच या आधिकारिक अलर्ट रिकॉर्ड उपलब्ध नहीं हैं। दवा बैच जोड़ें या आधिकारिक CDSCO अलर्ट आयात करें।';

  @override
  String get supplierTransparencyBanner =>
      'संकेतक केवल स्थानीय रूप से उपलब्ध आधिकारिक अलर्ट रिकॉर्ड और जुड़े हुए बैचों पर आधारित हैं। कोई कृत्रिम जोखिम स्कोर नहीं बनाया जाता।';

  @override
  String get supplierAddButton => 'सप्लायर जोड़ें';

  @override
  String get supplierEditButton => 'सप्लायर संपादित करें';

  @override
  String get supplierSaveButton => 'सप्लायर सहेजें';

  @override
  String get supplierNameLabel => 'सप्लायर का नाम';

  @override
  String get supplierNameHint => 'जैसे: थोक वितरक का नाम';

  @override
  String get supplierNameRequired => 'कृपया सप्लायर का नाम दर्ज करें।';

  @override
  String get supplierPhoneOptional => 'संपर्क नंबर (वैकल्पिक)';

  @override
  String get supplierPhoneHint => 'फ़ोन नंबर या संपर्क जानकारी';

  @override
  String get supplierAddressOptional => 'पता (वैकल्पिक)';

  @override
  String get supplierAddressHint => 'शहर, क्षेत्र या सड़क';

  @override
  String get supplierRefIdOptional => 'पहचान / लाइसेंस आईडी (वैकल्पिक)';

  @override
  String get supplierRefIdHint => 'जैसे: GST, DL या आंतरिक आईडी';

  @override
  String get supplierSearchHint => 'सप्लायर का नाम, संपर्क या आईडी खोजें...';

  @override
  String get supplierSavedMsg => 'सप्लायर जानकारी ऑफ़लाइन सहेजी गई।';

  @override
  String get supplierEmptyTitle => 'अभी कोई सप्लायर पंजीकृत नहीं है।';

  @override
  String get supplierEmptyBody =>
      'आपूर्ति किए गए दवा बैच जोड़ने और आधिकारिक अलर्ट मिलान देखने के लिए सप्लायर जोड़ें।';

  @override
  String get supplierEmptyFiltered =>
      'इस खोज या फ़िल्टर से कोई सप्लायर मेल नहीं खाता।';

  @override
  String supplierMedicinesSupplied(int count) {
    return 'आपूर्ति की गई दवाएं ($count)';
  }

  @override
  String get supplierNoMedicinesLinked =>
      'इस सप्लायर से अभी कोई दवा बैच नहीं जुड़ा है।';

  @override
  String get supplierOfficialAlertMatchesTitle =>
      'मेल खाते आधिकारिक अलर्ट प्रमाण';

  @override
  String get supplierAlertWarningText =>
      'चेतावनी: इस सप्लायर द्वारा आपूर्ति की गई एक दवा आधिकारिक अलर्ट रिकॉर्ड से मेल खाती है।';

  @override
  String supplierAffectedBatchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रभावित बैच',
      one: '1 प्रभावित बैच',
    );
    return '$_temp0';
  }

  @override
  String supplierSupplyDateLabel(String date) {
    return 'आपूर्ति तिथि: $date';
  }

  @override
  String get supplierSourceRefLabel => 'स्रोत दस्तावेज़';

  @override
  String supplierUnknownSectionTitle(int count) {
    return 'अज्ञात सप्लायर वाली दवाएं ($count)';
  }

  @override
  String get supplierUnknownSectionHint =>
      'ये सहेजी गई दवाएं किसी पंजीकृत सप्लायर से नहीं जुड़ी हैं। जोड़ने के लिए इन्वेंटरी में दवा संपादित करें।';

  @override
  String get supplierViewDetails => 'विवरण देखें';

  @override
  String get supplierNoOfficialDbNotice =>
      'अभी कोई आधिकारिक CDSCO अलर्ट रिकॉर्ड आयात नहीं हुआ है, इसलिए आधिकारिक डेटा मिलने तक स्थिति अपर्याप्त जानकारी दिखेगी।';

  @override
  String get historyScreenTitle => 'सत्यापन इतिहास और रिपोर्ट';

  @override
  String get historySearchHint => 'दवा का नाम या बैच नंबर खोजें...';

  @override
  String get historyFilterAll => 'सभी';

  @override
  String get historySortNewest => 'नवीनतम';

  @override
  String get historySortOldest => 'सबसे पुराना';

  @override
  String get historyEmptyTitle => 'अभी कोई सत्यापन रिकॉर्ड सहेजा नहीं गया है।';

  @override
  String get historyEmptyBody =>
      'पूर्ण की गई दवा जांच यहां स्वतः सहेजी जाएंगी और ऑफ़लाइन उपलब्ध रहेंगी।';

  @override
  String get historyEmptyFiltered =>
      'इस खोज या फ़िल्टर से कोई सत्यापन रिकॉर्ड मेल नहीं खाता।';

  @override
  String get historyErrorLoad => 'ऑफ़लाइन सत्यापन इतिहास लोड नहीं हो सका।';

  @override
  String get historyReportTitle => 'सत्यापन रिपोर्ट';

  @override
  String get historyVerifiedAt => 'सत्यापन तिथि और समय';

  @override
  String get historyMedicineDetailsSection => 'दवा का विवरण';

  @override
  String get historyOcrSection => 'निकाला गया OCR टेक्स्ट';

  @override
  String get historyNoOcrCaptured =>
      'कोई OCR टेक्स्ट उपलब्ध नहीं (मैनुअल प्रविष्टि)।';

  @override
  String get historyStatusExplanationSection => 'स्थिति और स्पष्टीकरण';

  @override
  String get historyExplainMatch =>
      'MATCH: उपलब्ध स्थानीय अलर्ट डेटाबेस में एक मेल खाने वाला आधिकारिक अलर्ट रिकॉर्ड मिला है। जांच पूरी होने तक इसका उपयोग या बिक्री न करें।';

  @override
  String get historyExplainNearMatch =>
      'NEAR MATCH: कुछ विवरण अलर्ट रिकॉर्ड से मिलते हैं, लेकिन निश्चित मिलान के लिए प्रमाण पर्याप्त नहीं हैं। फार्मासिस्ट या आधिकारिक स्रोत से जांच आवश्यक है।';

  @override
  String get historyExplainNotListed =>
      'NOT LISTED: वर्तमान उपलब्ध अलर्ट डेटाबेस में कोई मेल खाने वाला रिकॉर्ड नहीं मिला। इससे यह प्रमाणित नहीं होता कि दवा सुरक्षित, असली या स्वीकृत है।';

  @override
  String get historyOfficialAlertSection => 'आधिकारिक अलर्ट संदर्भ';

  @override
  String get historySourceOrganisation => 'स्रोत संगठन';

  @override
  String get historyPublicationDate => 'प्रकाशन तिथि';

  @override
  String get historyLastAlertDbUpdate => 'अंतिम अलर्ट डेटाबेस अपडेट';

  @override
  String get historyNoAlertUpdateRecorded =>
      'अभी तक आधिकारिक रिकॉर्ड अपडेट नहीं हुए';

  @override
  String get historyDatasetVersionLabel => 'डेटासेट संस्करण';

  @override
  String get historySampleAlertNotice =>
      'यह केवल नमूना डेटा से मिलान है — आधिकारिक CDSCO प्रकाशन नहीं।';

  @override
  String get historyExportPdfButton => 'PDF रिपोर्ट बनाएं और शेयर करें';

  @override
  String get historyExportingPdf => 'PDF बन रहा है...';

  @override
  String get historyPdfError =>
      'PDF रिपोर्ट बनाने या शेयर करने में समस्या आई। कृपया पुनः प्रयास करें।';

  @override
  String get historyPdfDisclaimer =>
      'यह MediGuard द्वारा बनाई गई केवल जानकारी के लिए रिपोर्ट है। यह दवा की सुरक्षा, गुणवत्ता या सरकारी स्वीकृति का प्रमाण-पत्र नहीं है।';

  @override
  String get historyPdfFontFallbackNote =>
      'देवनागरी फ़ॉन्ट assets/fonts/ में शामिल न होने के कारण PDF में अंग्रेजी लेबल उपयोग किए गए हैं।';

  @override
  String historyTotalRecords(int count) {
    return 'कुल जांच: $count';
  }

  @override
  String get historyViewReport => 'रिपोर्ट देखें';

  @override
  String get historyDeleteTitle => 'रिपोर्ट हटाएं?';

  @override
  String historyDeleteBody(String batch) {
    return 'क्या बैच $batch का यह सत्यापन रिकॉर्ड ऑफ़लाइन इतिहास से हटाएं?';
  }

  @override
  String get historyDeletedMsg => 'सत्यापन रिकॉर्ड हटाया गया।';

  @override
  String get commonDone => 'पूर्ण';

  @override
  String get commonUrl => 'URL';

  @override
  String get commonEdit => 'संपादित करें';

  @override
  String get commonCollapse => 'समेटें';

  @override
  String get commonRemove => 'हटाएं';

  @override
  String get commonRestore => 'वापस लाएं';

  @override
  String get commonNotSet => 'सेट नहीं';

  @override
  String get commonNotListed => 'दर्ज नहीं';

  @override
  String get commonNoneProvided => 'उपलब्ध नहीं';

  @override
  String get comingSoonTitle => 'जल्द आ रहा है';

  @override
  String get comingSoonBody =>
      'यह सुविधा भविष्य के अपडेट में जोड़ी जाएगी। मुख्य ऑफ़लाइन सत्यापन सुविधाएं उपलब्ध हैं।';

  @override
  String dbLastErrorLabel(String error) {
    return 'पिछली त्रुटि: $error';
  }

  @override
  String get pdfReviewScreenTitle => 'PDF अलर्ट आयात की समीक्षा';

  @override
  String get pdfImportBtnLabel => 'आधिकारिक CDSCO PDF आयात करें';

  @override
  String get pdfImportingDefault => 'PDF आयात हो रहा है...';

  @override
  String get pdfOpeningPicker => 'फ़ाइल पिकर खुल रहा है...';

  @override
  String pdfImportFailedMsg(String error) {
    return 'PDF आयात विफल रहा। मौजूदा ऑफ़लाइन रिकॉर्ड सुरक्षित रखे गए हैं। ($error)';
  }

  @override
  String pdfUpdateFailedMsg(String error) {
    return 'अपडेट जांच विफल रही। मौजूदा ऑफ़लाइन रिकॉर्ड सुरक्षित रखे गए हैं। ($error)';
  }

  @override
  String pdfImportedFeedback(int added, int duplicates, int invalid) {
    return 'PDF आयात हुआ: $added जोड़े गए, $duplicates डुप्लिकेट, $invalid अमान्य/विफल।';
  }

  @override
  String get pdfSummaryDialogTitle => 'PDF आयात सारांश';

  @override
  String get pdfSummaryTotalDetected => 'कुल पहचाने गए';

  @override
  String get pdfSummaryImported => 'आयात किए गए';

  @override
  String get pdfSummaryDuplicatesSkipped => 'छोड़े गए डुप्लिकेट';

  @override
  String get pdfSummaryInvalidFailed => 'अमान्य / विफल';

  @override
  String get pdfSummaryNeedsCorrection => 'सुधार आवश्यक';

  @override
  String get pdfSummarySource => 'स्रोत';

  @override
  String get pdfSummaryIssuingOrg => 'जारीकर्ता संस्था';

  @override
  String get pdfSummaryReportingMonth => 'रिपोर्टिंग माह';

  @override
  String get pdfSummaryPublicationDate => 'प्रकाशन तिथि';

  @override
  String get pdfSummarySourceUrl => 'स्रोत URL';

  @override
  String get pdfSummaryTrustStatus => 'विश्वास स्थिति';

  @override
  String get pdfSummaryOfficialTrust => 'आधिकारिक नियामक PDF';

  @override
  String get pdfSummaryUnverifiedTrust => 'असत्यापित / नमूना आयात';

  @override
  String get pdfParserNotesTitle => 'पार्सर टिप्पणियाँ';

  @override
  String get pdfMetaSectionTitle => 'दस्तावेज़ स्रोत और रिपोर्टिंग विवरण';

  @override
  String get pdfMetaSectionSubtitle =>
      'PDF में मिले फ़ील्ड पहले से भरे हैं। छूटे फ़ील्ड खाली रखे गए हैं — केवल पुष्टि की गई जानकारी बदलें।';

  @override
  String get pdfAutoDetectedBadge => 'स्वतः पहचाना गया';

  @override
  String get pdfMonthLabel => 'माह';

  @override
  String get pdfYearLabel => 'वर्ष';

  @override
  String pdfStoredAs(String month) {
    return 'सहेजा जाएगा: $month';
  }

  @override
  String get pdfMonthNotDetected =>
      'नहीं मिला — ज्ञात हो तो माह और वर्ष चुनें।';

  @override
  String get pdfMonthPartialError =>
      'माह और वर्ष दोनों चुनें, या दोनों खाली छोड़ें।';

  @override
  String get pdfPubDateHint => 'YYYY-MM-DD';

  @override
  String pdfPubDateSelectedHelper(String date) {
    return 'चयनित: $date (बदलने के लिए कैलेंडर टैप करें)';
  }

  @override
  String get pdfPubDateOptionalHelper =>
      'वैकल्पिक · कैलेंडर टैप करें या YYYY-MM-DD लिखें';

  @override
  String get pdfPubDateFormatError =>
      'YYYY-MM-DD, DD/MM/YYYY लिखें या तारीख चुनें।';

  @override
  String get pdfPubDateFixError =>
      'आयात से पहले प्रकाशन तिथि का प्रारूप सुधारें।';

  @override
  String get pdfPickPubDateTooltip => 'प्रकाशन तिथि चुनें';

  @override
  String get pdfClearPubDateTooltip => 'प्रकाशन तिथि हटाएं';

  @override
  String get pdfDefaultCategoryLabel => 'डिफ़ॉल्ट श्रेणी';

  @override
  String get pdfSourceOrgLabel => 'स्रोत संस्था';

  @override
  String get pdfSourceOrgHint => 'जैसे CDSCO, महाराष्ट्र FDA';

  @override
  String get pdfSourceOrgAutoHelper => 'PDF से स्वतः पहचाना गया';

  @override
  String get pdfSourceOrgOptionalHelper =>
      'वैकल्पिक · ज्ञात हो तो संपादित करें';

  @override
  String get pdfDocSourceLabel => 'दस्तावेज़ स्रोत';

  @override
  String get pdfDocSourceHint => 'आधिकारिक दस्तावेज़ का नाम या PDF फ़ाइलनाम';

  @override
  String get pdfDocSourceHelper =>
      'लंबे शीर्षक और फ़ाइलनाम (कई पंक्तियों में) समर्थित हैं।';

  @override
  String get pdfSourceUrlLabel => 'आधिकारिक स्रोत URL';

  @override
  String get pdfSourceUrlHelper =>
      'वैकल्पिक · केवल HTTPS · पूरा URL सुरक्षित रहता है।';

  @override
  String get pdfClearUrlTooltip => 'URL हटाएं';

  @override
  String get pdfUrlSpacesError => 'URL में रिक्त स्थान नहीं होने चाहिए।';

  @override
  String get pdfUrlInvalidError =>
      'मान्य URL दर्ज करें (जैसे https://cdsco.gov.in/...)।';

  @override
  String get pdfUrlHttpsOnlyError =>
      'केवल HTTPS URL मान्य हैं (https:// से शुरू होना चाहिए)।';

  @override
  String get pdfUrlDomainError =>
      'URL डोमेन अधूरा लगता है (जैसे cdsco.gov.in)।';

  @override
  String get pdfConfirmOfficialTitle =>
      'पुष्टि करें कि यह आधिकारिक CDSCO / नियामक PDF है';

  @override
  String get pdfConfirmOfficialSubtitle =>
      'बिना टिक किए गए आयात असत्यापित/नमूना डेटा के रूप में दिखेंगे।';

  @override
  String pdfNeedsCorrectionHeading(int count) {
    return 'मैन्युअल सुधार आवश्यक ($count)';
  }

  @override
  String get pdfNeedsCorrectionSubtitle =>
      'अनिश्चित या अधूरे रिकॉर्ड डिफ़ॉल्ट रूप से अचयनित हैं और आपकी समीक्षा के बिना आयात नहीं होंगे। छूटा बैच नंबर कभी मन से न लिखें।';

  @override
  String pdfExtractedHeading(int selected, int total) {
    return 'निकाले गए अलर्ट रिकॉर्ड ($selected / $total चयनित)';
  }

  @override
  String get pdfExtractedSubtitle =>
      'किसी भी फ़ील्ड को सुधारने के लिए संपादित करें या हटाने के लिए हटाएं टैप करें।';

  @override
  String pdfDuplicatesHeading(int count) {
    return 'छोड़े गए डुप्लिकेट ($count)';
  }

  @override
  String pdfFailedHeading(int count) {
    return 'विफल / अपठनीय पंक्तियाँ ($count)';
  }

  @override
  String get pdfStatDetected => 'पहचाने गए';

  @override
  String get pdfStatReady => 'तैयार';

  @override
  String get pdfStatDuplicates => 'डुप्लिकेट';

  @override
  String get pdfStatNeedsReview => 'समीक्षा आवश्यक';

  @override
  String get pdfStatFailed => 'विफल';

  @override
  String get pdfSaveOfflineProgress => 'ऑफ़लाइन डेटाबेस में सहेजा जा रहा है...';

  @override
  String pdfImportCountButton(int count) {
    return '$count रिकॉर्ड ऑफ़लाइन आयात करें';
  }

  @override
  String get pdfNoRecordsSelectedError =>
      'आयात के लिए कोई रिकॉर्ड चयनित नहीं है। कम से कम एक पंक्ति चुनें या रद्द करें।';

  @override
  String pdfCommitErrorMsg(String error) {
    return 'रिकॉर्ड सहेजे नहीं जा सके। मौजूदा ऑफ़लाइन डेटा सुरक्षित है। ($error)';
  }

  @override
  String get pdfLeaveBlankIfUnknown => 'ज्ञात न हो तो खाली छोड़ें';

  @override
  String get pdfMedNameLabel => 'दवा / उत्पाद का नाम';

  @override
  String get pdfBatchLabel => 'बैच नंबर';

  @override
  String get pdfStateLabel => 'राज्य';

  @override
  String get pdfManufacturerLabel => 'निर्माता';

  @override
  String get pdfMfgDateLabel => 'निर्माण तिथि (MFG)';

  @override
  String get pdfExpDateLabel => 'समाप्ति तिथि (EXP)';

  @override
  String pdfRemovedRowLabel(String label) {
    return 'हटाया गया: $label';
  }

  @override
  String get pdfCategoryNsq => 'NSQ';

  @override
  String get pdfCategorySpurious => 'नकली (Spurious)';

  @override
  String get pdfCategoryMisbranded => 'गलत लेबल (Misbranded)';

  @override
  String get alertStatTotal => 'कुल';

  @override
  String get alertStatIncomplete => 'अधूरा';

  @override
  String get alertStatSample => 'नमूना';

  @override
  String get alertFilterAll => 'सभी';

  @override
  String get alertFilterByMonth => 'रिपोर्टिंग माह से फ़िल्टर करें';

  @override
  String get alertAllMonths => 'सभी महीने';

  @override
  String get alertSearchHintFull =>
      'दवा, बैच, निर्माता, श्रेणी, राज्य खोजें...';

  @override
  String get alertSafetyNotice =>
      'सुरक्षा सूचना: सूचीबद्ध नहीं (NOT LISTED) का अर्थ सुरक्षित या स्वीकृत कभी नहीं होता। आधिकारिक NSQ/नकली रिकॉर्ड और अधूरे या नमूना रिकॉर्ड में अंतर करें।';

  @override
  String get alertDbStatusError =>
      'स्थानीय अलर्ट डेटाबेस की स्थिति लोड नहीं हो सकी।';

  @override
  String get alertReadRecordsError => 'ऑफ़लाइन अलर्ट रिकॉर्ड पढ़े नहीं जा सके।';

  @override
  String get alertBatchNotAvailable => 'बैच: उपलब्ध नहीं';

  @override
  String alertBatchLabel(String batch) {
    return 'बैच: $batch';
  }

  @override
  String get alertCategoryLabel => 'श्रेणी';

  @override
  String get alertSourceDocLabel => 'स्रोत दस्तावेज़';

  @override
  String get alertDetailsLabel => 'विवरण';

  @override
  String get vrAlertType => 'अलर्ट प्रकार';

  @override
  String get vrAlertDate => 'अलर्ट तिथि';

  @override
  String get vrRecordBatch => 'रिकॉर्ड बैच';

  @override
  String get vrRecordMedicine => 'रिकॉर्ड दवा';

  @override
  String get vrRecordManufacturer => 'रिकॉर्ड निर्माता';

  @override
  String get vrNotListedInRecord => 'रिकॉर्ड में दर्ज नहीं';

  @override
  String get vrRecordMfg => 'रिकॉर्ड निर्माण तिथि';

  @override
  String get vrRecordExp => 'रिकॉर्ड समाप्ति तिथि';

  @override
  String get vrRecordStatus => 'रिकॉर्ड स्थिति';

  @override
  String get vrIncompleteStatus => 'अधूरा / असत्यापित — मैन्युअल पुष्टि करें';

  @override
  String get vrAllergyFlag => 'एलर्जी संकेत';

  @override
  String get vrAdditionalInfo => 'अतिरिक्त जानकारी';

  @override
  String vrDatasetFooter(int count, String version) {
    return '$count स्थानीय रिकॉर्ड से ऑफ़लाइन जांचा गया · डेटासेट: $version';
  }

  @override
  String vrScannedVsRecord(String scanned, String record) {
    return 'स्कैन: $scanned · रिकॉर्ड: $record';
  }

  @override
  String get ocrBatchHint => 'जैसे KVR-2409A';

  @override
  String get ocrMedicineHint => 'जैसे Ceftrilax 250';

  @override
  String get ocrDateHint => 'MM/YYYY या DD/MM/YYYY';

  @override
  String get ocrMfgBadge => 'निर्माण';

  @override
  String get ocrExpBadge => 'समाप्ति';

  @override
  String get custMyMedicinesEmpty => 'कोई सक्रिय दवा नहीं है।';

  @override
  String get custMarkFinishedTitle => 'समाप्त चिह्नित करें?';

  @override
  String custMarkFinishedBody(String medicine) {
    return 'क्या $medicine को मेरी दवाओं से हटाएं?';
  }

  @override
  String get custFinishedBtn => 'समाप्त';

  @override
  String get custAllergyAddLabel => 'घटक या दवा समूह जोड़ें';

  @override
  String get custAllergyHint => 'जैसे सल्फ़ा दवाएं';

  @override
  String get custAllergyAddBtn => 'जोड़ें';

  @override
  String get shopPickExpiryRequired =>
      'सहेजने से पहले कृपया समाप्ति तिथि चुनें।';
}
