import 'package:get/get.dart';

/// Central place for all app text so the UI can switch languages.
///
/// HOW TO ADD A NEW STRING:
///   1. Add a key to every language map below (English / Hindi / Gujarati).
///   2. Use it in the UI as `"your_key".tr`.
///
/// HOW TO ADD A NEW LANGUAGE:
///   1. Add a new `<locale_code>: {...}` map below with all the same keys.
///   2. Add it to `LanguageController.supportedLanguages` so it shows up
///      in the picker.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {
        'en_US': _en,
        'hi_IN': _hi,
        'gu_IN': _gu,
      };

  static const Map<String, String> _en = {
    // Profile screen
    'profile': 'Profile',
    'my_profile': 'My Profile',
    'edit_profile': 'Edit Profile',
    'my_orders': 'My Orders',
    'wishlist': 'Wishlist',
    'view_address': 'View Address',
    'change_password': 'Change Password',
    'notifications': 'Notifications',
    'theme': 'Theme',
    'language': 'Language',
    'rate_us': 'Rate Us',
    'share_app': 'Share App',
    'terms_conditions': 'Terms & Conditions',
    'privacy_policy': 'Privacy Policy',
    'delete_account': 'Delete Account',
    'logout': 'Logout',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'retry': 'Retry',
    'profile_not_loaded': 'Profile not loaded',
    'app_theme': 'App Theme',
    'accent_color': 'Accent Color',
    'light': 'Light',
    'dark': 'Dark',
    'system': 'System',
    'choose_language': 'Choose Language',
    'logout_confirm': 'Are you sure you want to logout?',
    'delete_account_confirm':
        'This will permanently delete your account. This action cannot be undone.',
  };

  static const Map<String, String> _hi = {
    'profile': 'प्रोफ़ाइल',
    'my_profile': 'मेरी प्रोफ़ाइल',
    'edit_profile': 'प्रोफ़ाइल संपादित करें',
    'my_orders': 'मेरे ऑर्डर',
    'wishlist': 'विशलिस्ट',
    'view_address': 'पता देखें',
    'change_password': 'पासवर्ड बदलें',
    'notifications': 'सूचनाएं',
    'theme': 'थीम',
    'language': 'भाषा',
    'rate_us': 'हमें रेट करें',
    'share_app': 'ऐप शेयर करें',
    'terms_conditions': 'नियम व शर्तें',
    'privacy_policy': 'गोपनीयता नीति',
    'delete_account': 'खाता हटाएं',
    'logout': 'लॉगआउट',
    'cancel': 'रद्द करें',
    'delete': 'हटाएं',
    'retry': 'पुनः प्रयास करें',
    'profile_not_loaded': 'प्रोफ़ाइल लोड नहीं हुई',
    'app_theme': 'ऐप थीम',
    'accent_color': 'एक्सेंट रंग',
    'light': 'लाइट',
    'dark': 'डार्क',
    'system': 'सिस्टम',
    'choose_language': 'भाषा चुनें',
    'logout_confirm': 'क्या आप वाकई लॉगआउट करना चाहते हैं?',
    'delete_account_confirm':
        'इससे आपका खाता स्थायी रूप से हट जाएगा। यह क्रिया पूर्ववत नहीं की जा सकती।',
  };

  static const Map<String, String> _gu = {
    'profile': 'પ્રોફાઇલ',
    'my_profile': 'મારી પ્રોફાઇલ',
    'edit_profile': 'પ્રોફાઇલ સંપાદિત કરો',
    'my_orders': 'મારા ઓર્ડર',
    'wishlist': 'વિશલિસ્ટ',
    'view_address': 'સરનામું જુઓ',
    'change_password': 'પાસવર્ડ બદલો',
    'notifications': 'સૂચનાઓ',
    'theme': 'થીમ',
    'language': 'ભાષા',
    'rate_us': 'અમને રેટ કરો',
    'share_app': 'એપ શેર કરો',
    'terms_conditions': 'નિયમો અને શરતો',
    'privacy_policy': 'ગોપનીયતા નીતિ',
    'delete_account': 'ખાતું કાઢી નાખો',
    'logout': 'લૉગઆઉટ',
    'cancel': 'રદ કરો',
    'delete': 'કાઢી નાખો',
    'retry': 'ફરી પ્રયાસ કરો',
    'profile_not_loaded': 'પ્રોફાઇલ લોડ થઈ નથી',
    'app_theme': 'એપ થીમ',
    'accent_color': 'એક્સેન્ટ કલર',
    'light': 'લાઇટ',
    'dark': 'ડાર્ક',
    'system': 'સિસ્ટમ',
    'choose_language': 'ભાષા પસંદ કરો',
    'logout_confirm': 'શું તમે ખરેખર લૉગઆઉટ કરવા માંગો છો?',
    'delete_account_confirm':
        'આનાથી તમારું ખાતું કાયમ માટે કાઢી નાખવામાં આવશે. આ ક્રિયા પાછી ફેરવી શકાશે નહીં.',
  };
}
