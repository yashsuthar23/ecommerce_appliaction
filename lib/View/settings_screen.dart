import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Controller/login_controller.dart';
import '../Controller/profile_controller.dart';
import '../Controller/theme_controller.dart';
import '../Controller/language_controller.dart';

import 'login_screen.dart';
import 'notification_screen.dart';
import 'wallet_screen.dart';

// =============================================================================
// SETTINGS SCREEN
// =============================================================================

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

// =============================================================================
// SETTINGS SCREEN STATE
// =============================================================================

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // ANIMATION
  // ---------------------------------------------------------------------------

  late final AnimationController _animationController;

  // ---------------------------------------------------------------------------
  // THEME GETTERS
  // ---------------------------------------------------------------------------

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get primary =>
      ThemeController.to.accentColor.value;

  Color get textColor =>
      isDark
          ? Colors.white
          : const Color(0xFF0B2530);

  Color get mutedColor =>
      isDark
          ? Colors.white70
          : const Color(0xFF4B6B70);

  Color get cardColor =>
      isDark
          ? Colors.white.withOpacity(.08)
          : Colors.white;

  Color get borderColor =>
      isDark
          ? Colors.white.withOpacity(.15)
          : const Color(0xFFD8EDEA);

  Color get sheetColor =>
      isDark
          ? const Color(0xFF10303C)
          : Colors.white;

  // ---------------------------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      Theme.of(context).scaffoldBackgroundColor,

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        title: Center(
          child: Text(
            'settings'.tr,
            style: TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          18,
          10,
          18,
          30,
        ),
        children: [
          // ===================================================================
          // APPEARANCE
          // ===================================================================

          _animate(
            0,
            _sectionTitle('appearance'.tr),
          ),

          const SizedBox(height: 10),

          // Theme
          _animate(
            1,
            _settingsTile(
              icon: Icons.palette_outlined,
              title: 'theme'.tr,
              subtitle: _themeSubtitle(),
              onTap: _showThemeSheet,
            ),
          ),

          const SizedBox(height: 24),

          // ===================================================================
          // PREFERENCES
          // ===================================================================

          _animate(
            2,
            _sectionTitle('preferences'.tr),
          ),

          const SizedBox(height: 10),

          // Language
          _animate(
            3,
            _settingsTile(
              icon: Icons.language_outlined,
              title: 'language'.tr,
              subtitle: _languageSubtitle(),
              onTap: _showLanguageSheet,
            ),
          ),

          const SizedBox(height: 12),

          // Notifications
          _animate(
            4,
            _settingsTile(
              icon: Icons.notifications_none_rounded,
              title: 'notifications'.tr,
              subtitle:
              'manage_notifications'.tr,
              onTap: _openNotificationScreen,
            ),
          ),

          const SizedBox(height: 24),

          // ===================================================================
          // WALLET & REFERRALS
          // ===================================================================

          _animate(
            5,
            _sectionTitle('Wallet & Referrals'),
          ),

          const SizedBox(height: 10),

          // Wallet
          _animate(
            6,
            _settingsTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'My Wallet',
              subtitle: 'Balance, transactions & refer a friend',
              onTap: () => Get.to(() => const WalletScreen()),
            ),
          ),

          const SizedBox(height: 24),

          // ===================================================================
          // ACCOUNT
          // ===================================================================

          _animate(
            7,
            _sectionTitle('account'.tr),
          ),

          const SizedBox(height: 10),

          // Logout
          _animate(
            8,
            _settingsTile(
              icon: Icons.logout_rounded,
              title: 'logout'.tr,
              subtitle:
              'sign_out_desc'.tr,
              iconColor: Colors.redAccent,
              titleColor: Colors.redAccent,
              onTap: _showLogoutDialog,
            ),
          ),

          const SizedBox(height: 12),

          // Delete Account
          _animate(
            9,
            _settingsTile(
              icon: Icons.delete_forever_outlined,
              title: 'delete_account'.tr,
              subtitle:
              'delete_account_desc'.tr,
              iconColor: Colors.redAccent,
              titleColor: Colors.redAccent,
              onTap: _showDeleteAccountDialog,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ANIMATION
  // ---------------------------------------------------------------------------

  Widget _animate(
      int index,
      Widget child, {
        bool withScale = false,
      }) {
    final start =
    (index * 0.08).clamp(0.0, 0.7);

    final animation = CurvedAnimation(
      parent: _animationController,
      curve: Interval(
        start,
        (start + 0.35).clamp(0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    );

    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        Widget result = Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(
              0,
              20 * (1 - animation.value),
            ),
            child: child,
          ),
        );

        if (withScale) {
          result = Transform.scale(
            scale:
            0.96 +
                (0.04 * animation.value),
            child: result,
          );
        }

        return result;
      },
    );
  }

  // ---------------------------------------------------------------------------
  // SECTION TITLE
  // ---------------------------------------------------------------------------

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: mutedColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SETTINGS TILE
  // ---------------------------------------------------------------------------

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    final finalIconColor =
        iconColor ?? primary;

    final finalTitleColor =
        titleColor ?? textColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius:
        BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: isDark
                ? null
                : [
              BoxShadow(
                color: Colors.black
                    .withOpacity(.04),
                blurRadius: 12,
                offset:
                const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: finalIconColor
                      .withOpacity(.12),
                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                ),
                child: Icon(
                  icon,
                  color: finalIconColor,
                  size: 24,
                ),
              ),

              const SizedBox(width: 15),

              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color:
                        finalTitleColor,
                        fontSize: 16,
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(
                Icons
                    .arrow_forward_ios_rounded,
                color: mutedColor,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // THEME SUBTITLE
  // ---------------------------------------------------------------------------

  String _themeSubtitle() {
    final controller =
        ThemeController.to;

    final mode =
        controller.themeMode.value;

    final accent =
        controller.accentColor.value;

    String modeName;

    switch (mode) {
      case ThemeMode.light:
        modeName = 'Light';
        break;

      case ThemeMode.dark:
        modeName = 'Dark';
        break;

      case ThemeMode.system:
        modeName = 'System';
        break;
    }

    final accentOption =
    ThemeController.accentOptions
        .firstWhere(
          (option) =>
      option.color.value ==
          accent.value,
      orElse: () =>
      ThemeController
          .accentOptions
          .first,
    );

    return '$modeName • ${accentOption.label}';
  }

  // ---------------------------------------------------------------------------
  // THEME BOTTOM SHEET
  // ---------------------------------------------------------------------------

  void _showThemeSheet() {
    Get.bottomSheet(
      Obx(() {
        final controller =
            ThemeController.to;

        final currentMode =
            controller.themeMode.value;

        final currentAccent =
            controller.accentColor.value;

        final options =
        <(IconData, String, ThemeMode)>[
          (
          Icons.wb_sunny_outlined,
          'light'.tr,
          ThemeMode.light,
          ),
          (
          Icons.dark_mode_outlined,
          'dark'.tr,
          ThemeMode.dark,
          ),
          (
          Icons.desktop_windows_outlined,
          'system'.tr,
          ThemeMode.system,
          ),
        ];

        return Container(
          constraints: BoxConstraints(
            maxHeight:
            MediaQuery.of(context)
                .size
                .height *
                .85,
          ),
          padding:
          const EdgeInsets.fromLTRB(
            12,
            12,
            12,
            20,
          ),
          decoration: BoxDecoration(
            color: sheetColor,
            borderRadius:
            const BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Drag Handle
                  Container(
                    width: 42,
                    height: 4,
                    margin:
                    const EdgeInsets.only(
                      bottom: 18,
                    ),
                    decoration:
                    BoxDecoration(
                      color: mutedColor
                          .withOpacity(.4),
                      borderRadius:
                      BorderRadius.circular(
                        10,
                      ),
                    ),
                  ),

                  // Title
                  Text(
                    'app_theme'.tr,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Theme Options
                  ...options.map((option) {
                    final (
                    icon,
                    label,
                    mode,
                    ) = option;

                    final selected =
                        currentMode == mode;

                    return Padding(
                      padding:
                      const EdgeInsets.only(
                        bottom: 8,
                      ),
                      child: InkWell(
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                        onTap: () {
                          controller
                              .setThemeMode(
                            mode,
                          );
                        },
                        child: Container(
                          width:
                          double.infinity,
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 15,
                            vertical: 15,
                          ),
                          decoration:
                          BoxDecoration(
                            color: selected
                                ? primary
                                .withOpacity(
                              .14,
                            )
                                : Colors
                                .transparent,
                            borderRadius:
                            BorderRadius
                                .circular(
                              14,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                icon,
                                color: selected
                                    ? primary
                                    : mutedColor,
                                size: 22,
                              ),

                              const SizedBox(
                                width: 14,
                              ),

                              Expanded(
                                child: Text(
                                  label,
                                  style:
                                  TextStyle(
                                    color:
                                    selected
                                        ? primary
                                        : textColor,
                                    fontSize: 15,
                                    fontWeight:
                                    selected
                                        ? FontWeight
                                        .w700
                                        : FontWeight
                                        .w500,
                                  ),
                                ),
                              ),

                              if (selected)
                                Icon(
                                  Icons
                                      .check_circle_rounded,
                                  color: primary,
                                  size: 21,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 18),

                  // Accent Color Title
                  Align(
                    alignment:
                    Alignment.centerLeft,
                    child: Text(
                      'accent_color'.tr,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 17,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Accent Colors
                  Wrap(
                    spacing: 16,
                    runSpacing: 14,
                    children:
                    ThemeController
                        .accentOptions
                        .map((option) {
                      final selected =
                          currentAccent
                              .value ==
                              option
                                  .color
                                  .value;

                      return GestureDetector(
                        onTap: () {
                          controller
                              .setAccentColor(
                            option.color,
                          );
                        },
                        child: Column(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration:
                              const Duration(
                                milliseconds: 180,
                              ),
                              width:
                              selected
                                  ? 46
                                  : 42,
                              height:
                              selected
                                  ? 46
                                  : 42,
                              decoration:
                              BoxDecoration(
                                color:
                                option.color,
                                shape:
                                BoxShape
                                    .circle,
                                border:
                                Border.all(
                                  color: selected
                                      ? textColor
                                      : Colors
                                      .transparent,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: option
                                        .color
                                        .withOpacity(
                                      .25,
                                    ),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: selected
                                  ? const Icon(
                                Icons.check,
                                color:
                                Colors
                                    .white,
                                size: 19,
                              )
                                  : null,
                            ),

                            const SizedBox(
                              height: 5,
                            ),

                            Text(
                              option.label,
                              style: TextStyle(
                                color: selected
                                    ? textColor
                                    : mutedColor,
                                fontSize: 11,
                                fontWeight: selected
                                    ? FontWeight
                                    .w600
                                    : FontWeight
                                    .w400,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
      backgroundColor:
      Colors.transparent,
      isScrollControlled: true,
    );
  }

  // ---------------------------------------------------------------------------
  // LANGUAGE
  // ---------------------------------------------------------------------------

  String _languageSubtitle() {
    final currentLocale = LanguageController.to.locale.value;

    final option = LanguageController.supportedLanguages.firstWhere(
      (o) =>
          o.locale.languageCode == currentLocale.languageCode &&
          o.locale.countryCode == currentLocale.countryCode,
      orElse: () => LanguageController.supportedLanguages.first,
    );

    return option.label;
  }

  void _showLanguageSheet() {
    Get.bottomSheet(
      Obx(() {
        final currentLocale = LanguageController.to.locale.value;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .85,
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          decoration: BoxDecoration(
            color: sheetColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Drag Handle
                  Container(
                    width: 42,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: mutedColor.withOpacity(.4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  // Title
                  Text(
                    'choose_language'.tr,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Language Options
                  ...LanguageController.supportedLanguages.map((option) {
                    final selected =
                        option.locale.languageCode ==
                            currentLocale.languageCode &&
                        option.locale.countryCode ==
                            currentLocale.countryCode;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          LanguageController.to.setLocale(option.locale);
                          Get.back();
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? primary.withOpacity(.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.language_outlined,
                                color: selected ? primary : mutedColor,
                                size: 22,
                              ),

                              const SizedBox(width: 14),

                              Expanded(
                                child: Text(
                                  option.label,
                                  style: TextStyle(
                                    color: selected ? primary : textColor,
                                    fontSize: 15,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),

                              if (selected)
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: primary,
                                  size: 21,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      }),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  // ---------------------------------------------------------------------------
  // NOTIFICATIONS
  // ---------------------------------------------------------------------------

  void _openNotificationScreen() {
    Get.to(
          () => const NotificationScreen(),
      transition:
      Transition.rightToLeftWithFade,
      duration:
      const Duration(milliseconds: 350),
    );
  }

  // ---------------------------------------------------------------------------
  // LOGOUT DIALOG
  // ---------------------------------------------------------------------------

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: sheetColor,
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(20),
        ),
        title: Text(
          'logout'.tr,
          style: TextStyle(
            color: textColor,
            fontWeight:
            FontWeight.w700,
          ),
        ),
        content: Text(
          'logout_confirm'.tr,
          style: TextStyle(
            color: mutedColor,
          ),
        ),
        actions: [
          // Cancel
          TextButton(
            onPressed: Get.back,
            child: Text(
              'cancel'.tr,
              style: TextStyle(
                color: mutedColor,
              ),
            ),
          ),

          // Logout
          ElevatedButton(
            style:
            ElevatedButton.styleFrom(
              backgroundColor:
              Colors.red,
              foregroundColor:
              Colors.white,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  12,
                ),
              ),
            ),
            onPressed: () async {
              Get.back();
              await _performLogout();
            },
            child:
            Text('logout'.tr),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // DELETE ACCOUNT DIALOG
  // ---------------------------------------------------------------------------

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: sheetColor,
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.redAccent,
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Text(
                'delete_account'.tr,
                style: TextStyle(
                  color: textColor,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'delete_account_warning'.tr,
          style: TextStyle(
            color: mutedColor,
          ),
        ),
        actions: [
          // Cancel
          TextButton(
            onPressed: Get.back,
            child: Text(
              'cancel'.tr,
              style: TextStyle(
                color: mutedColor,
              ),
            ),
          ),

          // Delete
          ElevatedButton(
            style:
            ElevatedButton.styleFrom(
              backgroundColor:
              Colors.redAccent,
              foregroundColor:
              Colors.white,
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  12,
                ),
              ),
            ),
            onPressed: () async {
              Get.back();
              await _performDeleteAccount();
            },
            child:
            Text('delete'.tr),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LOGOUT
  // ---------------------------------------------------------------------------

  Future<void> _performLogout() async {
    try {
      // IMPORTANT: this is a logout, NOT account deletion.
      // Backend user/account data is never deleted here.
      await LoginController.logout();

      if (Get.isRegistered<LoginController>()) {
        Get.delete<LoginController>(force: true);
      }

      Get.offAll(
        () => const LoginPage(isLogin: true),
      );
    } catch (e) {
      debugPrint('Logout error => $e');
      Get.offAll(
        () => const LoginPage(isLogin: true),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE ACCOUNT
  // ---------------------------------------------------------------------------

  Future<void> _performDeleteAccount() async {
    // Account deletion requires a real backend DELETE endpoint.
    // Do NOT call logout here and claim that the account was deleted.
    Get.snackbar(
      'Delete Account',
      'Permanent account deletion requires the backend delete-account API.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}