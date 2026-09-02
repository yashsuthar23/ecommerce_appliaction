import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_colors.dart';

/// A named accent color option shown in the "App Theme" picker.
class AccentOption {
  final String label;
  final Color color;

  const AccentOption(this.label, this.color);
}

class ThemeController extends GetxController {
  static ThemeController get to => Get.find<ThemeController>();

  static const String _themeModeKey = 'app_theme_mode';
  static const String _accentColorKey = 'app_accent_color';

  /// Current theme mode
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;

  // ================= ACCENT COLOR =================
  // Add/remove entries here to change what shows up in the picker.
  static const List<AccentOption> accentOptions = [
    AccentOption('Teal', AppColors.primary), // app's original default
    AccentOption('Blue', Color(0xFF2F80ED)),
    //AccentOption('Purple', Color(0xFF8B5CF6)),
    AccentOption('Orange', Color(0xFFF2994A)),
    //AccentOption('Pink', Color(0xFFEC4899)),
    AccentOption('Green', Color(0xFF22C55E)),
    AccentOption('Red', Color(0xFFE53935)),
  ];

  /// Defaults to the app's original teal so every screen looks the
  /// same as before until the user actively picks a new color.
  final Rx<Color> accentColor = AppColors.primary.obs;

  @override
  void onInit() {
    super.onInit();
    _loadSaved();
  }

  /// Load saved theme mode + accent color from SharedPreferences
  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final savedTheme = prefs.getString(_themeModeKey);
      switch (savedTheme) {
        case 'light':
          themeMode.value = ThemeMode.light;
          break;
        case 'dark':
          themeMode.value = ThemeMode.dark;
          break;
        case 'system':
        default:
          themeMode.value = ThemeMode.system;
          break;
      }

      final savedAccentArgb = prefs.getInt(_accentColorKey);
      if (savedAccentArgb != null) {
        accentColor.value = Color(savedAccentArgb);
      }
    } catch (e) {
      themeMode.value = ThemeMode.system;
    }
  }

  /// Change theme mode and save it
  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeModeKey, mode.name);
    } catch (e) {
      debugPrint('Failed to save theme: $e');
    }
  }

  /// Change accent color and save it.
  ///
  /// Calls [Get.forceAppUpdate] so every screen — including the many
  /// custom widgets that read `SomeScreen.primary` directly instead of
  /// going through an Obx — repaints immediately with the new color.
  Future<void> setAccentColor(Color color) async {
    accentColor.value = color;
    Get.forceAppUpdate();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_accentColorKey, color.value);
    } catch (e) {
      debugPrint('Failed to save accent color: $e');
    }
  }


  /// Reset all user-selected theme customization to the app defaults.
  Future<void> resetToDefault() async {
    themeMode.value = ThemeMode.system;
    accentColor.value = AppColors.primary;
    Get.forceAppUpdate();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_themeModeKey);
      await prefs.remove(_accentColorKey);
    } catch (e) {
      debugPrint('Failed to reset theme: $e');
    }
  }

  /// Set Light Theme
  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor.value,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  /// Set Dark Theme
  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0B2239),
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor.value,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B2239),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF102D46),
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
