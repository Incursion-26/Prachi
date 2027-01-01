import '../../features/verification/domain/verification_models.dart';
import 'app_language.dart';

/// Complete offline translation dictionary for English, Hindi, and Marathi.
///
/// Works 100% offline with zero network calls or runtime downloads.
class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  factory AppStrings.forLanguage(AppLanguage language) =>
      AppStrings._(language);

  String _pick(String en, String hi, String mr) {
    return switch (language) {
      AppLanguage.english => en,
      AppLanguage.hindi => hi,
      AppLanguage.marathi => mr,
    };
  }

  // ---------------------------------------------------------------------------
  // Common & Settings
  // ---------------------------------------------------------------------------

  String get languageAndAudioTitle => _pick(
        'Language & audio alerts',
        'भाषा और ऑडियो अलर्ट',
        'भाषा आणि ऑडिओ सूचना',
      );

  String get selectLanguage => _pick(
        'App & voice language',
        'ऐप और आवाज़ की भाषा',
        'ॲप आणि आवाजाची भाषा',
      );

  String get selectGuidanceRole => _pick(
        'Guidance role',
        'मार्गदर्शन भूमिका',
        'मार्गदर्शन भूमिका',
      );

  String get autoReadToggleLabel => _pick(
        'Auto-read verification result aloud',
        'जांच परिणाम स्वतः बोलकर सुनाएं',
        'तपासणीचा निकाल आपोआप वाचून दाखवा',
      );

  String get autoReadToggleSubtitle => _pick(
        'Uses offline device voices when available',
        'उपलब्ध होने पर ऑफ़लाइन डिवाइस आवाज़ का उपयोग करता है',
        'उपलब्ध असल्यास ऑफलाइन डिव्हाइस आवाज वापरतो',
      );

  String get offlineTranslationBadge => _pick(
        'Offline ready',
        'ऑफ़लाइन उपलब्ध',
        'ऑफलाइन उपलब्ध',
      );

  String roleLabel(GuidanceRole role) => switch (role) {
        GuidanceRole.pharmacist => _pick(
            'Pharmacist',
            'फार्मासिस्ट',
            'फार्मासिस्ट',
          ),
        GuidanceRole.ashaWorker => _pick(
            'ASHA Worker',
            'आशा कार्यकर्ता',
            'आशा कार्यकर्त्या',
          ),
        GuidanceRole.shopkeeper => _pick(
            'Shopkeeper',
            'दुकानदार',
            'दुकानदार',
          ),
      };

  // ---------------------------------------------------------------------------
  // Scanner Screen
  // ---------------------------------------------------------------------------

  String get scanMedicineTitle => _pick(
        'Scan medicine',
        'दवा स्कैन करें',
        'औषध स्कॅन करा',
      );

  String get offlineOcrLabel => _pick(
        'Offline OCR',
        'ऑफ़लाइन OCR',
        'ऑफलाइन OCR',
      );

  String get captureAndScan => _pick(
        'Capture & scan',
        'फ़ोटो लें और स्कैन करें',
        'फोटो घ्या आणि स्कॅन करा',
      );

  String get gallery => _pick(
        'Gallery',
        'गैलरी',
        'गॅलरी',
      );

  String get typeOrPasteBatch => _pick(
        'Or type / paste batch number',
        'या बैच नंबर लिखें / पेस्ट करें',
        'किंवा बॅच नंबर लिहा / पेस्ट करा',
      );

  String get checkMedicine => _pick(
        'Check medicine',
        'दवा जांचें',
        'औषध तपासा',
      );

  String get viewDetails => _pick(
        'View details',
        'विवरण देखें',
        'तपशील पहा',
      );

  String get listen => _pick(
        'Listen',
        'सुनें',
        'ऐका',
      );

  String get scannedVerifiedDetails => _pick(
        'Scanned & verified details',
        'स्कैन और जांची गई जानकारी',
        'स्कॅन व तपासलेला तपशील',
      );

  String get batchRequiredError => _pick(
        'Please enter or scan a batch number.',
        'कृपया बैच नंबर लिखें या स्कैन करें।',
        'कृपया बॅच नंबर लिहा किंवा स्कॅन करा.',
      );

  String get startingCamera => _pick(
        'Starting camera...',
        'कैमरा शुरू हो रहा है...',
        'कॅमेरा सुरू होत आहे...',
      );

  String get grantCameraPermission => _pick(
        'Grant camera permission',
        'कैमरा अनुमति दें',
        'कॅमेरा परवानगी द्या',
      );

  String get openAppSettings => _pick(
        'Open app settings',
        'ऐप सेटिंग्स खोलें',
        'ॲप सेटिंग्ज उघडा',
      );

  String get retryCamera => _pick(
        'Retry camera',
        'कैमरा फिर से शुरू करें',
        'कॅमेरा पुन्हा सुरू करा',
      );

  String get detailsOnlyCustomer => _pick(
        'Details only. Nothing is saved to My medicines.',
        'केवल जानकारी। मेरी दवाओं में कुछ सहेजा नहीं जाएगा।',
        'फक्त माहिती. माझ्या औषधांमध्ये काही जतन केले जाणार नाही.',
      );

  String get detailsOnlyShopkeeper => _pick(
        'Details only. Nothing is added to your purchase log.',
        'केवल जानकारी। खरीद लॉग में कुछ नहीं जोड़ा जाएगा।',
        'फक्त माहिती. खरेदी नोंदवहीत काही जोडले जाणार नाही.',
      );

  // ---------------------------------------------------------------------------
  // Review Scanned Details Screen
  // ---------------------------------------------------------------------------

  String get reviewScannedTitle => _pick(
        'Review scanned details',
        'स्कैन जानकारी की समीक्षा करें',
        'स्कॅन केलेल्या माहितीची तपासणी करा',
      );

  String get onDeviceOcrComplete => _pick(
        'On-device OCR complete',
        'ऑफ़लाइन OCR पूरा हुआ',
        'ऑफलाइन OCR पूर्ण झाले',
      );

  String get medicineNameLabel => _pick(
        'Medicine name',
        'दवा का नाम',
        'औषधाचे नाव',
      );

  String get batchNumberLabel => _pick(
        'Batch number',
        'बैच नंबर',
        'बॅच नंबर',
      );

  String get mfgDateLabel => _pick(
        'Manufacturing date (MFG)',
        'निर्माण तिथि (MFG)',
        'उत्पादन तारीख (MFG)',
      );

  String get expDateLabel => _pick(
        'Expiry date (EXP)',
        'समाप्ति तिथि (EXP)',
        'कालबाह्यता तारीख (EXP)',
      );

  String get manufacturerLabel => _pick(
        'Manufacturer',
        'निर्माता कंपनी',
        'उत्पादक कंपनी',
      );

  String get rescan => _pick(
        'Rescan',
        'फिर स्कैन करें',
        'पुन्हा स्कॅन करा',
      );

  String get verifyMedicine => _pick(
        'Verify medicine',
        'दवा सत्यापित करें',
        'औषध तपासा',
      );

  String get viewRawOcrText => _pick(
        'View raw OCR text',
        'मूल OCR टेक्स्ट देखें',
        'मूळ OCR मजकूर पहा',
      );

  // ---------------------------------------------------------------------------
  // Verification Result Screen & Statuses
  // ---------------------------------------------------------------------------

  String get verificationResultTitle => _pick(
        'Verification result',
        'सत्यापन परिणाम',
        'तपासणीचा निकाल',
      );

  String get doneScanAgain => _pick(
        'Done / Scan again',
        'पूर्ण / फिर स्कैन करें',
        'पूर्ण / पुन्हा स्कॅन करा',
      );

  String statusLabel(VerificationStatus status) => switch (status) {
        VerificationStatus.match => _pick('MATCH', 'मैच (MATCH)', 'जुळणी (MATCH)'),
        VerificationStatus.nearMatch =>
          _pick('NEAR MATCH', 'लगभग मैच (NEAR MATCH)', 'आंशिक जुळणी (NEAR MATCH)'),
        VerificationStatus.notListed =>
          _pick('NOT LISTED', 'सूचीबद्ध नहीं (NOT LISTED)', 'यादीत नाही (NOT LISTED)'),
      };

  String statusSubtitle(VerificationStatus status) => switch (status) {
        VerificationStatus.match => _pick(
            'Matching alert record found — do not use or dispense until verified',
            'अलर्ट रिकॉर्ड से मिलान मिला — पुष्टि तक उपयोग या बिक्री न करें',
            'सूचना नोंदीशी जुळणी आढळली — पडताळणीशिवाय वापरू किंवा विकू नका',
          ),
        VerificationStatus.nearMatch => _pick(
            'Some details resemble an alert record — manual review required',
            'कुछ विवरण अलर्ट रिकॉर्ड से मिलते-जुलते हैं — जांच आवश्यक है',
            'काही तपशील सूचना नोंदीसारखे आहेत — प्रत्यक्ष तपासणी आवश्यक आहे',
          ),
        VerificationStatus.notListed => _pick(
            'NOT LISTED does NOT mean SAFE or APPROVED',
            'सूचीबद्ध नहीं होने का अर्थ सुरक्षित या स्वीकृत नहीं है',
            'यादीत नाही याचा अर्थ सुरक्षित किंवा मंजूर असा होत नाही',
          ),
      };

  String get sampleDatasetWarningBadge => _pick(
        'Sample local dataset — NOT official CDSCO data',
        'नमूना लोकल डेटा — आधिकारिक CDSCO डेटा नहीं',
        'नमुना स्थानिक डेटा — अधिकृत CDSCO डेटा नाही',
      );

  String get medicineDetailsChecked => _pick(
        'Medicine details checked',
        'जांची गई दवा का विवरण',
        'तपासलेल्या औषधाचा तपशील',
      );

  String get matchingInformation => _pick(
        'Matching information',
        'मिलान विवरण',
        'जुळणीचा तपशील',
      );

  String get alertRecordSource => _pick(
        'Alert record source',
        'अलर्ट रिकॉर्ड स्रोत',
        'सूचना नोंदीचा स्रोत',
      );

  String get whyResultProduced => _pick(
        'What this result means',
        'इस परिणाम का अर्थ',
        'या निकालाचा अर्थ',
      );

  String get recommendedNextSteps => _pick(
        'Recommended next steps',
        'आगे क्या करें',
        'पुढील आवश्यक पायऱ्या',
      );

  String get roleGuidanceTitle => _pick(
        'Role-based guidance',
        'आपकी भूमिका के अनुसार मार्गदर्शन',
        'तुमच्या भूमिकेनुसार मार्गदर्शन',
      );

  String get notProvided => _pick(
        'Not provided',
        'उपलब्ध नहीं',
        'दिलेले नाही',
      );

  String get otherPotentialMatches => _pick(
        'Other potential matches',
        'अन्य संभावित मिलान',
        'इतर संभाव्य जुळण्या',
      );

  // ---------------------------------------------------------------------------
  // Audio Playback Controls
  // ---------------------------------------------------------------------------

  String get audioAlertTitle => _pick(
        'Audio alert',
        'ऑडियो अलर्ट',
        'ऑडिओ सूचना',
      );

  String get audioPlay => _pick('Play', 'चलाएं', 'प्ले');
  String get audioPause => _pick('Pause', 'रोकें', 'पॉज');
  String get audioStop => _pick('Stop', 'बंद करें', 'थांबवा');
  String get audioReplay => _pick('Replay', 'दोहराएं', 'पुन्हा ऐका');

  String get audioPlaying => _pick(
        'Reading result aloud...',
        'परिणाम बोलकर सुनाया जा रहा है...',
        'निकाल वाचून दाखवला जात आहे...',
      );

  String get audioPaused => _pick(
        'Audio paused',
        'ऑडियो रुका हुआ है',
        'ऑडिओ थांबलेला आहे',
      );

  String get audioStopped => _pick(
        'Tap Play to hear the result and next steps.',
        'परिणाम और आगे के कदम सुनने के लिए चलाएं दबाएं।',
        'निकाल आणि पुढील पायऱ्या ऐकण्यासाठी प्ले दाबा.',
      );

  String voiceUnavailableNotice(AppLanguage requested, AppLanguage fallback) {
    return switch (language) {
      AppLanguage.english =>
        '${requested.englishName} offline voice is not installed on this device. Using ${fallback.englishName} fallback. You can install voices in Android Text-to-Speech settings.',
      AppLanguage.hindi =>
        'इस फ़ोन में ${requested.nativeName} ऑफ़लाइन आवाज़ उपलब्ध नहीं है। ${fallback.nativeName} आवाज़ का उपयोग किया जा रहा है।',
      AppLanguage.marathi =>
        'या फोनमध्ये ${requested.nativeName} ऑफलाइन आवाज उपलब्ध नाही. ${fallback.nativeName} आवाज वापरला जात आहे.',
    };
  }

  // ---------------------------------------------------------------------------
  // Result-Specific Guidance (MATCH / NEAR MATCH / NOT LISTED)
  // ---------------------------------------------------------------------------

  String resultSummaryGuidance(VerificationStatus status, {required bool isSample}) {
    return switch (status) {
      VerificationStatus.match => isSample
          ? _pick(
              'This batch matches a bundled sample alert record (NOT official CDSCO data). Do not dispense or use this batch until checked against an official alert source.',
              'यह बैच ऐप के नमूना अलर्ट रिकॉर्ड से मिलता है (यह आधिकारिक CDSCO डेटा नहीं है)। आधिकारिक स्रोत से पुष्टि होने तक इसे न बेचें और न उपयोग करें।',
              'हा बॅच ॲपमधील नमुना सूचना नोंदीशी जुळतो (हा अधिकृत CDSCO डेटा नाही). अधिकृत स्रोताशी पडताळणी होईपर्यंत याचे वितरण किंवा वापर करू नका.',
            )
          : _pick(
              'This batch matches an available official alert record. Do not dispense or use the flagged batch. Follow official quarantine and recall procedures.',
              'यह बैच उपलब्ध आधिकारिक अलर्ट रिकॉर्ड से मिलता है। इस बैच को न बेचें और न उपयोग करें। आधिकारिक क्वारंटाइन और रिकॉल प्रक्रिया का पालन करें।',
              'हा बॅच उपलब्ध अधिकृत सूचना नोंदीशी जुळतो. हा बॅच वापरू किंवा वितरित करू नका. अधिकृत क्वारंटाइन व रिकॉल प्रक्रिया पाळा.',
            ),
      VerificationStatus.nearMatch => _pick(
          'Some details resemble an alert record, but the match is incomplete or approximate. Verify product name, manufacturer, and batch number directly on the packaging and request review by a qualified pharmacist.',
          'कुछ विवरण अलर्ट रिकॉर्ड से मिलते-जुलते हैं, लेकिन मिलान अधूरा है। पैकेजिंग पर दवा का नाम, निर्माता और बैच नंबर दोबारा जांचें तथा योग्य फार्मासिस्ट से समीक्षा कराएं।',
          'काही तपशील सूचना नोंदीसारखे दिसतात, पण जुळणी अपूर्ण आहे. पॅकेजिंगवर औषधाचे नाव, उत्पादक आणि बॅच नंबर तपासा व पात्र फार्मासिस्टकडून पुनरावलोकन करून घ्या.',
        ),
      VerificationStatus.notListed => _pick(
          'No matching record was found in the currently available offline alert database. NOT LISTED does NOT mean SAFE or APPROVED. Always check official CDSCO sources if in doubt.',
          'उपलब्ध ऑफ़लाइन अलर्ट डेटाबेस में कोई मेल खाने वाला रिकॉर्ड नहीं मिला। सूचीबद्ध नहीं होने का अर्थ सुरक्षित या स्वीकृत नहीं है। संदेह होने पर आधिकारिक CDSCO स्रोत जांचें।',
          'सध्याच्या ऑफलाइन सूचना डेटाबेसमध्ये कोणतीही जुळणारी नोंद आढळली नाही. यादीत नाही याचा अर्थ सुरक्षित किंवा मंजूर असा होत नाही. शंका असल्यास अधिकृत CDSCO स्रोत तपासा.',
        ),
    };
  }

  // ---------------------------------------------------------------------------
  // Role-Based Guidance (Pharmacist / ASHA Worker / Shopkeeper)
  // ---------------------------------------------------------------------------

  List<String> roleSpecificSteps(VerificationStatus status, GuidanceRole role) {
    return switch ((status, role)) {
      // MATCH
      (VerificationStatus.match, GuidanceRole.pharmacist) => switch (language) {
          AppLanguage.english => const [
              'Immediately stop dispensing this batch and isolate remaining stock in quarantine.',
              'Cross-check the batch, manufacturer, and expiry against the official CDSCO alert notification.',
              'Document the stock quantity, supplier invoice, and follow applicable recall/reporting procedures.',
              'Inform prescribing doctors or patients who recently received this batch if confirmed by official notice.',
            ],
          AppLanguage.hindi => const [
              'इस बैच का वितरण तुरंत रोकें और बचे हुए स्टॉक को अलग (क्वारंटाइन) रखें।',
              'बैच नंबर, निर्माता और समाप्ति तिथि का मिलान आधिकारिक CDSCO अलर्ट सूचना से करें।',
              'स्टॉक की मात्रा और सप्लायर बिल रिकॉर्ड करें तथा आधिकारिक रिकॉल/रिपोर्टिंग प्रक्रिया अपनाएं।',
              'आधिकारिक पुष्टि होने पर डॉक्टर या हाल ही में दवा लेने वाले मरीजों को सूचित करें।',
            ],
          AppLanguage.marathi => const [
              'या बॅचचे वितरण तात्काळ थांबवा आणि उर्वरित साठा वेगळा (क्वारंटाइन) ठेवा.',
              'बॅच नंबर, उत्पादक व कालबाह्यता तारीख अधिकृत CDSCO सूचनेशी तपासून पहा.',
              'साठ्याची संख्या व पुरवठादाराचे बिल नोंदवा आणि अधिकृत रिकॉल/तक्रार प्रक्रिया पाळा.',
              'अधिकृत पुष्टीनंतर डॉक्टर किंवा अलीकडे हे औषध घेतलेल्या रुग्णांना कळवा.',
            ],
        },
      (VerificationStatus.match, GuidanceRole.ashaWorker) => switch (language) {
          AppLanguage.english => const [
              'Tell the family politely to pause using this medicine until a qualified pharmacist or doctor checks it.',
              'Do not try to judge or announce on your own whether the medicine is fake or legally banned.',
              'Share the photo or batch number with the PHC/ANM, doctor, or authorised pharmacist.',
              'Keep the original medicine strip or bottle safe so the clinic can inspect it.',
            ],
          AppLanguage.hindi => const [
              'परिवार को विनम्रता से बताएं कि डॉक्टर या फार्मासिस्ट के जांचने तक इस दवा का उपयोग रोक दें।',
              'अपने स्तर पर यह निर्णय न लें या न कहें कि दवा नकली या प्रतिबंधित है।',
              'दवा की फ़ोटो या बैच नंबर PHC/ANM, डॉक्टर या अधिकृत फार्मासिस्ट को भेजें।',
              'जांच के लिए मूल दवा का पत्ता या बोतल सुरक्षित रखें।',
            ],
          AppLanguage.marathi => const [
              'डॉक्टर किंवा फार्मासिस्ट तपासणी करीपर्यंत हे औषध घेणे थांबवण्याची कुटुंबाला नम्रपणे विनंती करा.',
              'औषध बनावट किंवा बंदी घातलेले आहे असा वैद्यकीय किंवा कायदेशीर निर्णय स्वतः घेऊ नका.',
              'औषधाचा फोटो किंवा बॅच नंबर PHC/ANM, डॉक्टर किंवा अधिकृत फार्मासिस्टकडे पाठवा.',
              'तपासणीसाठी मूळ औषधाचे पॅकेट किंवा बाटली सुरक्षित ठेवा.',
            ],
        },
      (VerificationStatus.match, GuidanceRole.shopkeeper) => switch (language) {
          AppLanguage.english => const [
              'Do not sell or dispense units from this batch until verified against the official alert list.',
              'Separate the stock from regular shelves and label it "Hold — Verification Pending".',
              'Contact your distributor or supplier with the batch number and purchase invoice.',
              'Follow guidance from your local drug inspector or authorised pharmacist.',
            ],
          AppLanguage.hindi => const [
              'आधिकारिक अलर्ट सूची से पुष्टि होने तक इस बैच की बिक्री तुरंत रोकें।',
              'इस स्टॉक को सामान्य अलमारी से अलग रखें और "रोक — जांच लंबित" लिखकर रखें।',
              'बैच नंबर और खरीद बिल के साथ अपने सप्लायर या डिस्ट्रीब्यूटर से संपर्क करें।',
              'स्थानीय औषधि निरीक्षक या अधिकृत फार्मासिस्ट के निर्देशों का पालन करें।',
            ],
          AppLanguage.marathi => const [
              'अधिकृत सूचना यादीशी खात्री होईपर्यंत या बॅचची विक्री तात्काळ थांबवा.',
              'हा साठा नेहमीच्या रॅकपासून वेगळा ठेवा व त्यावर "थांबवले — तपासणी बाकी" अशी नोंद करा.',
              'बॅच नंबर आणि खरेदी बिलासह तुमच्या पुरवठादाराशी संपर्क साधा.',
              'स्थानिक औषध निरीक्षक किंवा अधिकृत फार्मासिस्टच्या सूचनांचे पालन करा.',
            ],
        },

      // NEAR MATCH
      (VerificationStatus.nearMatch, GuidanceRole.pharmacist) => switch (language) {
          AppLanguage.english => const [
              'Compare every character of the batch number, medicine name, manufacturer, and expiry date on the physical pack.',
              'Check for common OCR misreads such as O vs 0, I vs 1, B vs 8, or S vs 5.',
              'Verify against the latest official CDSCO publication before deciding to release or hold stock.',
            ],
          AppLanguage.hindi => const [
              'दवा के पैक पर बैच नंबर, नाम, निर्माता और समाप्ति तिथि का प्रत्येक अक्षर ध्यान से जांचें।',
              'OCR की सामान्य गलती जैसे O/0, I/1, B/8 या S/5 को देखें।',
              'स्टॉक जारी करने या रोकने से पहले आधिकारिक CDSCO सूची से पुष्टि करें।',
            ],
          AppLanguage.marathi => const [
              'पॅकिंगवरील बॅच नंबर, औषधाचे नाव, उत्पादक आणि कालबाह्यता तारखेचे प्रत्येक अक्षर नीट तपासा.',
              'OCR मध्ये होणाऱ्या सामान्य चुका जसे की O/0, I/1, B/8 किंवा S/5 तपासून पहा.',
              'साठा विक्रीस काढण्यापूर्वी किंवा थांबवण्यापूर्वी अधिकृत CDSCO यादीशी खात्री करा.',
            ],
        },
      (VerificationStatus.nearMatch, GuidanceRole.ashaWorker) => switch (language) {
          AppLanguage.english => const [
              'Explain simply that the details look similar to an alert, so a pharmacist or doctor should double-check it.',
              'Ask the family to wait for confirmation from the clinic or pharmacy before changing treatment.',
              'Help record the medicine name and batch number clearly without making a clinical decision.',
            ],
          AppLanguage.hindi => const [
              'सरल शब्दों में बताएं कि विवरण एक अलर्ट से मिलता-जुलता है, इसलिए फार्मासिस्ट या डॉक्टर से दोबारा जांच जरूरी है।',
              'इलाज बदलने से पहले क्लिनिक या मेडिकल स्टोर से पुष्टि होने दें।',
              'दवा का नाम और बैच नंबर साफ़ लिखने में मदद करें — स्वयं कोई चिकित्सीय निर्णय न लें।',
            ],
          AppLanguage.marathi => const [
              'सोप्या शब्दांत सांगा की माहिती एका सूचनेसारखी दिसत आहे, त्यामुळे फार्मासिस्ट किंवा डॉक्टरांकडून पुन्हा तपासणी आवश्यक आहे.',
              'उपचार बदलण्यापूर्वी दवाखाना किंवा फार्मसीकडून पुष्टी होऊ द्या.',
              'औषधाचे नाव व बॅच नंबर स्पष्ट नोंदविण्यात मदत करा — स्वतः वैद्यकीय निर्णय घेऊ नका.',
            ],
        },
      (VerificationStatus.nearMatch, GuidanceRole.shopkeeper) => switch (language) {
          AppLanguage.english => const [
              'Pause selling this batch temporarily while you re-check the printed characters on the strip or carton.',
              'Have a qualified pharmacist confirm the medicine name, manufacturer, and batch number.',
              'Check the official CDSCO alert list or contact your supplier if any uncertainty remains.',
            ],
          AppLanguage.hindi => const [
              'पत्ते या डिब्बे पर छपे अक्षर दोबारा जांचते समय इस बैच की बिक्री अस्थायी रूप से रोकें।',
              'योग्य फार्मासिस्ट से दवा का नाम, निर्माता और बैच नंबर की पुष्टि कराएं।',
              'संदेह रहने पर आधिकारिक CDSCO सूची देखें या सप्लायर से संपर्क करें।',
            ],
          AppLanguage.marathi => const [
              'पॅकिंगवरील अक्षरे पुन्हा तपासताना या बॅचची विक्री तात्पुरती थांबवा.',
              'पात्र फार्मासिस्टकडून औषधाचे नाव, उत्पादक आणि बॅच नंबर तपासून घ्या.',
              'अजूनही शंका असल्यास अधिकृत CDSCO यादी पहा किंवा पुरवठादाराशी संपर्क साधा.',
            ],
        },

      // NOT LISTED
      (VerificationStatus.notListed, GuidanceRole.pharmacist) => switch (language) {
          AppLanguage.english => const [
              'Treat NOT LISTED as "no local match found" — NOT as proof that the medicine is safe or genuine.',
              'Verify database freshness and check official CDSCO / state drug authority notices if any concern exists.',
              'Inspect packaging seal, printing quality, and purchase records as part of routine quality checks.',
            ],
          AppLanguage.hindi => const [
              'सूचीबद्ध नहीं होने का अर्थ केवल "स्थानीय रिकॉर्ड में नहीं मिला" है — इसे सुरक्षित होने का प्रमाण न मानें।',
              'डेटाबेस कितना नया है यह जांचें और संदेह होने पर आधिकारिक CDSCO या राज्य औषधि प्राधिकरण की सूचनाएं देखें।',
              'नियमित जांच के तहत पैकेजिंग सील, छपाई और खरीद रिकॉर्ड भी देखें।',
            ],
          AppLanguage.marathi => const [
              'यादीत नाही याचा अर्थ फक्त "स्थानिक डेटाबेसमध्ये नोंद नाही" — हा सुरक्षिततेचा पुरावा समजू नका.',
              'डेटाबेस अद्ययावत आहे का ते पहा व शंका असल्यास अधिकृत CDSCO किंवा राज्य औषध विभागाच्या सूचना तपासा.',
              'नियमित तपासणी म्हणून पॅकिंग सील, छपाईचा दर्जा आणि खरेदी नोंद तपासा.',
            ],
        },
      (VerificationStatus.notListed, GuidanceRole.ashaWorker) => switch (language) {
          AppLanguage.english => const [
              'Tell the family clearly that no warning appeared in this app\'s current list, which does NOT guarantee safety.',
              'Encourage asking a doctor or pharmacist if the medicine looks unusual, damaged, or causes side effects.',
              'Do not certify a medicine as safe or approved based only on this app screen.',
            ],
          AppLanguage.hindi => const [
              'परिवार को साफ़ बताएं कि ऐप की वर्तमान सूची में कोई चेतावनी नहीं है, लेकिन यह सुरक्षा की गारंटी नहीं है।',
              'यदि दवा खराब लगे या कोई साइड इफेक्ट हो, तो डॉक्टर या फार्मासिस्ट से सलाह लेने को कहें।',
              'केवल ऐप परिणाम के आधार पर किसी दवा को सुरक्षित या प्रमाणित न बताएं।',
            ],
          AppLanguage.marathi => const [
              'कुटुंबाला स्पष्ट सांगा की ॲपच्या सध्याच्या यादीत सूचना नाही, पण याचा अर्थ औषध पूर्णपणे सुरक्षित आहे असे नाही.',
              'औषध वेगळे दिसल्यास, खराब असल्यास किंवा त्रास झाल्यास डॉक्टर किंवा फार्मासिस्टचा सल्ला घेण्यास सांगा.',
              'केवळ ॲपच्या निकालावरून कोणतेही औषध सुरक्षित किंवा मंजूर आहे असे सांगू नका.',
            ],
        },
      (VerificationStatus.notListed, GuidanceRole.shopkeeper) => switch (language) {
          AppLanguage.english => const [
              'Remember: NOT LISTED does not guarantee the medicine is genuine, safe, or approved.',
              'Check whether the local alert database is outdated or sample-only.',
              'Source medicines only through licensed distributors with proper invoices and check official CDSCO notices.',
            ],
          AppLanguage.hindi => const [
              'याद रखें: सूचीबद्ध नहीं होने का अर्थ सुरक्षित, असली या स्वीकृत होना नहीं है।',
              'जांचें कि लोकल अलर्ट डेटाबेस पुराना या केवल नमूना डेटा तो नहीं है।',
              'दवाएं केवल लाइसेंस प्राप्त सप्लायर से पक्के बिल पर लें और आधिकारिक CDSCO सूचनाएं देखते रहें।',
            ],
          AppLanguage.marathi => const [
              'लक्षात ठेवा: यादीत नाही याचा अर्थ औषध अस्सल, सुरक्षित किंवा मंजूर आहे असे नाही.',
              'स्थानिक सूचना डेटाबेस जुना किंवा फक्त नमुना डेटा आहे का ते तपासा.',
              'औषधे केवळ परवानाधारक पुरवठादाराकडून पक्क्या बिलासह घ्या व अधिकृत CDSCO सूचना तपासत रहा.',
            ],
        },
    };
  }

  // ---------------------------------------------------------------------------
  // Offline Database Status Card
  // ---------------------------------------------------------------------------

  String get dbStatusTitle => _pick(
        'Offline Alert Database Status',
        'ऑफ़लाइन अलर्ट डेटाबेस स्थिति',
        'ऑफलाइन सूचना डेटाबेस स्थिती',
      );

  String get dbCheckUpdates => _pick(
        'Check for updates',
        'अपडेट जांचें',
        'अपडेट तपासा',
      );

  String get dbCheckingUpdates => _pick(
        'Checking for updates...',
        'अपडेट जांचा जा रहा है...',
        'अपडेट तपासले जात आहेत...',
      );

  String get dbIncompleteLabel => _pick(
        'Incomplete — Sample data only',
        'अपूर्ण — केवल नमूना डेटा',
        'अपूर्ण — फक्त नमुना डेटा',
      );

  String get dbOutdatedLabel => _pick(
        'Outdated — Update recommended',
        'पुराना — अपडेट की सलाह',
        'जुना — अपडेट आवश्यक',
      );

  String get dbOfficialLoadedLabel => _pick(
        'Official data loaded',
        'आधिकारिक डेटा उपलब्ध',
        'अधिकृत डेटा उपलब्ध',
      );

  String get dbOnline => _pick('Online', 'ऑनलाइन', 'ऑनलाइन');
  String get dbOffline => _pick('Offline', 'ऑफ़लाइन', 'ऑफलाइन');
  String get dbChecking => _pick('Checking...', 'जांच रहा है...', 'तपासत आहे...');
  String get dbUnknown => _pick('Unknown', 'अज्ञात', 'अज्ञात');

  String get dbTotalRecords => _pick(
        'Total alert records',
        'कुल अलर्ट रिकॉर्ड',
        'एकूण सूचना नोंदी',
      );

  String get dbCoveragePeriod => _pick(
        'Coverage period',
        'कवरेज अवधि',
        'कालावधी',
      );

  String get dbLastUpdate => _pick(
        'Last update',
        'अंतिम अपडेट',
        'शेवटचा अपडेट',
      );

  String get dbDatasetVersion => _pick(
        'Dataset version',
        'डेटासेट संस्करण',
        'डेटासेट आवृत्ती',
      );

  String get dbLastAttempt => _pick(
        'Last attempt status',
        'पिछले प्रयास की स्थिति',
        'शेवटच्या प्रयत्नाची स्थिती',
      );

  String voicePlaybackErrorNotice(String details) => _pick(
        'Audio playback unavailable on this device ($details). Please read the on-screen guidance.',
        'इस डिवाइस पर ऑडियो चलाना उपलब्ध नहीं है ($details)। कृपया स्क्रीन पर दिए निर्देश पढ़ें।',
        'या डिव्हाइसवर ऑडिओ सुरू करता आला नाही ($details). कृपया स्क्रीनवरील सूचना वाचा.',
      );

  String get voicePauseUnsupportedNotice => _pick(
        'Pause is not supported by this device voice engine — stopped instead. Tap Play or Replay to hear again.',
        'इस डिवाइस के वॉइस इंजन में पॉज़ समर्थित नहीं है — ऑडियो रोका गया। दोबारा सुनने के लिए चलाएं या रीप्ले टैप करें।',
        'या डिव्हाइसच्या व्हॉइस इंजिनमध्ये पॉझ उपलब्ध नाही — ऑडिओ थांबवला आहे. पुन्हा ऐकण्यासाठी प्ले किंवा रिप्ले दाबा.',
      );
}
