import 'package:flutter/material.dart';

/// ===============================================================
/// Single source of truth for the app's brand/accent color.
///
/// Change [primary] here and it updates everywhere — every screen's
/// local `static const Color primary = AppColors.primary;` line
/// points back to this one value, and ThemeController's
/// ColorScheme.fromSeed also uses it, so Material components stay
/// in sync too.
/// ===============================================================
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF00BFA5);
}
