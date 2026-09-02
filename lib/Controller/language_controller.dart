import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A selectable language option shown in the "Language" picker.
class LanguageOption {
  final String label; // Shown in the picker, in that language's own script.
  final Locale locale;

  const LanguageOption(this.label, this.locale);
}

class LanguageController extends GetxController {
  static LanguageController get to => Get.find<LanguageController>();

  static const String _languageCodeKey = 'app_language_code';
  static const String _countryCodeKey = 'app_country_code';

  // ================= SUPPORTED LANGUAGES =================
  // Add/remove entries here to change what shows up in the picker.
  // To add a new language: add a Locale here AND add its translations
  // in app_translations.dart.
  static const List<LanguageOption> supportedLanguages = [
    LanguageOption('English', Locale('en', 'US')),
    LanguageOption('हिन्दी', Locale('hi', 'IN')),
    LanguageOption('ગુજરાતી', Locale('gu', 'IN')),
  ];

  static const Locale defaultLocale = Locale('en', 'US');

  final Rx<Locale> locale = defaultLocale.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLangCode = prefs.getString(_languageCodeKey);
      final savedCountryCode = prefs.getString(_countryCodeKey);

      if (savedLangCode != null) {
        locale.value = Locale(savedLangCode, savedCountryCode);
        Get.updateLocale(locale.value);
      }
    } catch (e) {
      debugPrint('Failed to load saved language: $e');
    }
  }

  /// Change app language and save it.
  Future<void> setLocale(Locale newLocale) async {
    locale.value = newLocale;
    Get.updateLocale(newLocale);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageCodeKey, newLocale.languageCode);
      if (newLocale.countryCode != null) {
        await prefs.setString(_countryCodeKey, newLocale.countryCode!);
      }
    } catch (e) {
      debugPrint('Failed to save language: $e');
    }
  }

  /// Reset language to the app default (English).
  Future<void> resetToDefault() async {
    locale.value = defaultLocale;
    Get.updateLocale(defaultLocale);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_languageCodeKey);
      await prefs.remove(_countryCodeKey);
    } catch (e) {
      debugPrint('Failed to reset language: $e');
    }
  }

}
