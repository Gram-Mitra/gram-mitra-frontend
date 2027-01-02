import '../../services/sarvam_service.dart';

class AppTranslations {
  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_name': 'Gram Mitra',
      'tagline': 'Connecting Rural Communities, Empowering Farmers',
      'choose_language': 'Choose your language',
      'choose_language_sub': 'Select the language you are most comfortable with.',
      'continue': 'Continue',
      'back': 'Back',
      'login': 'Login',
      'register': 'Register',
      'welcome_title': 'Welcome to Gram Mitra',
      'phone_number': 'Phone Number',
      'email': 'Email Address (Optional)',
      'password': 'Password',
      'full_name': 'Full Name',
      'age': 'Age',
      'state': 'State',
      'district': 'District',
      'village': 'Village',
      'step_1_title': 'Account Credentials',
      'step_2_title': 'Personal Information',
      'step_3_title': 'Village Location',
      'step_progress': 'Step {step} of 3',
      'complete_registration': 'Complete Registration',
      'welcome_success': 'Welcome to Gram Mitra! 🌱',
      'welcome_sub': 'Your journey to smarter rural services starts here.',
      'get_started': 'Get Started',
      'good_morning': 'Good Morning',
      'how_help': 'How can we help you today?',
      'search_placeholder': 'Search services, schemes and care',
      'daily_insights': 'Daily insights',
      'know_better': 'KNOW BETTER, GROW BETTER',
      'swipe_explore': 'Swipe to explore',
      'myth_of_day': 'MYTH OF THE DAY',
      'farm_forecast': 'YOUR FARM FORECAST',
      'weather_today': 'Weather today',
      'updated_recently': 'Updated 5 min ago',
      'humidity': 'Humidity',
      'wind': 'Wind',
      'rain': 'Rain',
      'feedback_title': 'COMMUNITY VOICE & FEEDBACK',
      'feedback_sub': 'Village Suggestions',
      'gov_schemes': 'Government Schemes',
      'search_schemes_hint': 'Search schemes, crops, benefits...',
      'apply_portal': 'Apply / Official Portal',
      'filter_schemes': 'Filter Schemes',
      'krishi_marketplace': 'Krishi Marketplace',
      'add_product': 'Add Product',
      'register_product': 'Register Your Product',
      'publish_product': 'Publish Product',
      'plant_monitor': 'Plant Monitor',
      'register_plant': 'Register Plant',
      'search_your_plant': 'Search your plant',
      'save_plant_reg': 'Save Plant Registration',
      'calendar': 'Calendar',
      'history': 'History',
      'capture': 'Capture',
      'capture_todays_plant': "Capture Today's Plant",
      'plant_history': 'Plant History',
      'health_report': 'Plant Health Report',
      'lifecycle_comparison': 'Lifecycle Comparison',
      'actionable_recommendations': 'Actionable Recommendations',
      'submit_feedback': 'Submit Feedback',
      'nav_home': 'Home',
      'nav_iot': 'Connect IoT',
      'nav_profile': 'Profile',
      'nav_services': 'Quick services',
      'emergency_title': '24/7 Emergency Helplines',
      'ambulance': '108 Ambulance',
      'animal_care': '1962 Animal Care',
      'emergency_112': '112 Emergency',
      'medical_104': '104 Health Help',
      'logout': 'Logout',
    },
    'hi': {
      'app_name': 'ग्राम मित्र',
      'tagline': 'ग्रामीण समुदायों को जोड़ना, किसानों को सशक्त बनाना',
      'choose_language': 'अपनी भाषा चुनें',
      'choose_language_sub': 'वह भाषा चुनें जिसमें आप सबसे सहज हैं।',
      'continue': 'आगे बढ़ें',
      'back': 'पीछे',
      'login': 'लॉग इन',
      'register': 'पंजीकरण करें',
      'welcome_title': 'ग्राम मित्र में आपका स्वागत है',
      'phone_number': 'फ़ोन नंबर',
      'email': 'ईमेल (वैकल्पिक)',
      'password': 'पासवर्ड',
      'full_name': 'पूरा नाम',
      'age': 'उम्र',
      'state': 'राज्य',
      'district': 'ज़िला',
      'village': 'गाँव',
      'step_1_title': 'खाता क्रेडेंशियल',
      'step_2_title': 'व्यक्तिगत जानकारी',
      'step_3_title': 'गाँव का पता',
      'step_progress': 'चरण {step} / 3',
      'complete_registration': 'पंजीकरण पूरा करें',
      'welcome_success': 'ग्राम मित्र में आपका स्वागत है! 🌱',
      'welcome_sub': 'सशक्त ग्रामीण सेवाओं की आपकी यात्रा यहाँ से शुरू होती है।',
      'get_started': 'शुरू करें',
      'good_morning': 'शुभ प्रभात',
      'how_help': 'आज हम आपकी क्या मदद कर सकते हैं?',
      'search_placeholder': 'सेवाएं, योजनाएं और स्वास्थ्य खोजें',
      'daily_insights': 'दैनिक अंतर्दृष्टि',
      'know_better': 'सही जानें, बेहतर उगाएं',
      'swipe_explore': 'देखने के लिए स्वाइप करें',
      'myth_of_day': 'आज का भ्रम और सच',
      'farm_forecast': 'आपके खेत का मौसम',
      'weather_today': 'आज का मौसम',
      'updated_recently': '5 मिनट पहले अपडेट हुआ',
      'humidity': 'आर्द्रता',
      'wind': 'हवा',
      'rain': 'बारिश',
      'feedback_title': 'गाँव की आवाज और सुझाव',
      'feedback_sub': 'ग्राम सुधार सुझाव',
      'submit_feedback': 'सुझाव भेजें',
      'nav_home': 'होम',
      'nav_iot': 'स्मार्ट IoT',
      'nav_profile': 'प्रोफ़ाइल',
      'nav_services': 'सेवाएं',
      'emergency_title': '24/7 आपातकालीन हेल्पलाइन',
      'ambulance': '108 एम्बुलेंस',
      'animal_care': '1962 पशु सहायता',
      'emergency_112': '112 आपातकालीन',
      'medical_104': '104 स्वास्थ्य सलाह',
      'logout': 'लॉग आउट',
    },
    'mr': {
      'app_name': 'ग्राम मित्र',
      'tagline': 'ग्रामीण समुदायांना जोडणे, शेतकऱ्यांना सक्षम करणे',
      'choose_language': 'आपली भाषा निवडा',
      'choose_language_sub': 'आपल्यासाठी सोपी असणारी भाषा निवडा.',
      'continue': 'पुढे जा',
      'back': 'मागे',
      'login': 'लॉगिन करा',
      'register': 'नोंदणी करा',
      'welcome_title': 'ग्राम मित्र मध्ये आपले स्वागत आहे',
      'phone_number': 'फोन नंबर',
      'email': 'ईमेल (पर्यायी)',
      'password': 'पासवर्ड',
      'full_name': 'पूर्ण नाव',
      'age': 'वय',
      'state': 'राज्य',
      'district': 'जिल्हा',
      'village': 'गाव',
      'step_1_title': 'खाते माहिती',
      'step_2_title': 'वैयक्तिक माहिती',
      'step_3_title': 'गावाचा पत्ता',
      'step_progress': 'टप्पा {step} पैकी 3',
      'complete_registration': 'नोंदणी पूर्ण करा',
      'welcome_success': 'ग्राम मित्र मध्ये आपले स्वागत आहे! 🌱',
      'welcome_sub': 'स्मार्ट ग्रामीण सेवेचा प्रवास येथून सुरू होतो.',
      'get_started': 'सुरू करा',
      'good_morning': 'शुभ सकाळ',
      'how_help': 'आज आम्ही आपली कशी मदत करू शकतो?',
      'search_placeholder': 'सेवा, योजना आणि आरोग्य शोधा',
      'daily_insights': 'दैनंदिन अंतर्दृष्टी',
      'know_better': 'योग्य जाणा, अधिक पिकवा',
      'swipe_explore': 'पाहण्यासाठी स्वाइप करा',
      'myth_of_day': 'आजचा गैरसमज व सत्य',
      'farm_forecast': 'तुमच्या शेताचा अंदाज',
      'weather_today': 'आजचे हवामान',
      'updated_recently': '5 मिनिटांपूर्वी अद्यतनित',
      'humidity': 'आर्द्रता',
      'wind': 'वारा',
      'rain': 'पाऊस',
      'feedback_title': 'गावाचा आवाज आणि अभिप्राय',
      'feedback_sub': 'गाव सुधारणा सूचना',
      'submit_feedback': 'अभिप्राय पाठवा',
      'nav_home': 'मुख्यपृष्ठ',
      'nav_iot': 'स्मार्ट IoT',
      'nav_profile': 'प्रोफाइल',
      'nav_services': 'सेवा',
      'emergency_title': '24/7 आपत्कालीन हेल्पलाइन',
      'ambulance': '108 रुग्णवाहिका',
      'animal_care': '1962 पशुसेवा',
      'emergency_112': '112 आपत्कालीन',
      'medical_104': '104 आरोग्य सल्ला',
      'logout': 'लॉग आऊट',
    },
  };

  // Dynamic runtime cache populated by Sarvam AI for languages not statically preloaded
  static final Map<String, Map<String, String>> _dynamicCache = {};

  /// Synchronous translation lookup:
  /// 1. Dynamic cache (populated by Sarvam AI)
  /// 2. Pre-bundled dictionary for the language
  /// 3. English fallback
  /// 4. Key itself
  static String text(String code, String key) {
    if (_dynamicCache[code] != null && _dynamicCache[code]![key] != null) {
      return _dynamicCache[code]![key]!;
    }
    final langMap = _localizedValues[code];
    if (langMap != null && langMap[key] != null) {
      return langMap[key]!;
    }
    return _localizedValues['en']?[key] ?? key;
  }

  /// Check if a language has built-in translations
  static bool hasStaticTranslations(String code) {
    return _localizedValues.containsKey(code);
  }

  /// Translate dynamic text or lookup key asynchronously using Sarvam AI
  static Future<String> translateAsync({
    required String textOrKey,
    required String targetLanguage,
    String sourceLanguage = 'en',
  }) async {
    if (targetLanguage == sourceLanguage || targetLanguage == 'en') {
      return text(targetLanguage, textOrKey);
    }

    // Check static dictionary first
    final staticMatch = _localizedValues[targetLanguage]?[textOrKey];
    if (staticMatch != null) return staticMatch;

    // Check dynamic cache
    final cached = _dynamicCache[targetLanguage]?[textOrKey];
    if (cached != null) return cached;

    // Resolve English source string if textOrKey is a dictionary key
    final sourceText = _localizedValues['en']?[textOrKey] ?? textOrKey;

    // Call Sarvam.ai Translate API
    final translated = await SarvamService.translate(
      text: sourceText,
      targetLanguage: targetLanguage,
      sourceLanguage: sourceLanguage,
    );

    // Save in cache
    _dynamicCache.putIfAbsent(targetLanguage, () => {})[textOrKey] = translated;
    return translated;
  }

  /// Prefetch all core app translations for a selected language via Sarvam AI
  static Future<void> prefetchTranslations(String targetLanguage) async {
    if (targetLanguage == 'en' || hasStaticTranslations(targetLanguage)) {
      return;
    }

    final enEntries = _localizedValues['en']!;
    _dynamicCache.putIfAbsent(targetLanguage, () => {});

    for (final entry in enEntries.entries) {
      if (!_dynamicCache[targetLanguage]!.containsKey(entry.key)) {
        final translated = await SarvamService.translate(
          text: entry.value,
          targetLanguage: targetLanguage,
          sourceLanguage: 'en',
        );
        _dynamicCache[targetLanguage]![entry.key] = translated;
      }
    }
  }
}
