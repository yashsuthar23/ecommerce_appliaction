import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
import '../Controller/notification_controller.dart';

/// Small immutable bundle of the colors that change between light/dark mode.
/// Computed fresh on every build() instead of being stored as mutable
/// fields on a StatelessWidget (which is unsafe: a single widget instance
/// can be reused across rebuilds/hot reloads, so mutable instance fields
/// on a StatelessWidget lead to stale or inconsistent theme state).
class _OffersTheme {
  final bool isDark;
  final Color onBg;
  final Color onBgMuted;
  final Color cardBg;
  final Color cardBorder;
  final Color circle1;
  final Color circle2;
  final List<Color> bgGradient;

  const _OffersTheme({
    required this.isDark,
    required this.onBg,
    required this.onBgMuted,
    required this.cardBg,
    required this.cardBorder,
    required this.circle1,
    required this.circle2,
    required this.bgGradient,
  });

  factory _OffersTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return _OffersTheme(
        isDark: true,
        onBg: Colors.white,
        onBgMuted: Colors.white.withOpacity(.75),
        cardBg: Colors.white.withOpacity(.10),
        cardBorder: Colors.white.withOpacity(.15),
        circle1: Colors.white.withOpacity(.05),
        circle2: Colors.white.withOpacity(.04),
        bgGradient: const [
          OffersScreen.darkBg,
          OffersScreen.secondaryBg,
          Color(0xFF15746D),
        ],
      );
    }

    return _OffersTheme(
      isDark: false,
      onBg: const Color(0xFF0B2530),
      onBgMuted: const Color(0xFF4B6B70),
      cardBg: Colors.white,
      cardBorder: const Color(0xFFD8EDEA),
      circle1: Colors.teal.withOpacity(.05),
      circle2: Colors.teal.withOpacity(.04),
      bgGradient: const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ],
    );
  }
}

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF071B2F);
  static const Color secondaryBg = Color(0xFF0F7A72);

  // 🆕 Applies a coupon: shows the same style of confirmation snackbar the
  // copy button already uses, and pushes an "offer" notification so it
  // shows up on the Notification screen too. NOTE: this only records that
  // the coupon was applied on the Offers screen itself — if there's a
  // separate cart/checkout controller that needs to actually validate and
  // deduct the discount, this callback should also call that controller;
  // wire it in here once that controller is available.
  void _applyCoupon(BuildContext context, String code, String description) {
    Get.find<NotificationController>().addNotification(
      title: "Offer Applied",
      subtitle: "Coupon \"$code\" applied — $description",
      iconKey: "offer",
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF13A89B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text("✅ Coupon '$code' applied!"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = _OffersTheme.of(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.bgGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// Background Circles
              Positioned(
                top: -120,
                right: -80,
                child: Container(
                  height: 250,
                  width: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.circle1,
                  ),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -70,
                child: Container(
                  height: 220,
                  width: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.circle2,
                  ),
                ),
              ),

              Column(
                children: [
                  /// Custom AppBar
                  Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: theme.cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: theme.cardBorder),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              color: theme.onBg,
                              size: 18,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'offers_coupons'.tr,
                              style: TextStyle(
                                color: theme.onBg,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// Offers List
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        const SizedBox(height: 10),
                        Text(
                          'available_offers'.tr,
                          style: TextStyle(
                            color: theme.onBg,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'apply_coupons_checkout'.tr,
                          style: TextStyle(
                            color: theme.onBgMuted,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 25),

                        OfferCard(
                          code: "WELCOME50",
                          description: 'welcome50_desc'.tr,
                          color: const Color(0xff22E5D5),
                          // 🆕 wired up (was a no-op `() {}` before)
                          onApply: () => _applyCoupon(
                            context,
                            "WELCOME50",
                            'welcome50_desc'.tr,
                          ),
                          theme: theme,
                        ),
                        const SizedBox(height: 18),

                        OfferCard(
                          code: "SAVE100",
                          description: 'save100_desc'.tr,
                          color: const Color(0xff00C896),
                          onApply: () => _applyCoupon(
                            context,
                            "SAVE100",
                            'save100_desc'.tr,
                          ),
                          theme: theme,
                        ),
                        const SizedBox(height: 18),

                        OfferCard(
                          code: "FREESHIP",
                          description: 'freeship_desc'.tr,
                          color: const Color(0xff00D4FF),
                          onApply: () => _applyCoupon(
                            context,
                            "FREESHIP",
                            'freeship_desc'.tr,
                          ),
                          theme: theme,
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OfferCard extends StatelessWidget {
  final String code;
  final String description;
  final Color color;
  final VoidCallback onApply;
  final _OffersTheme theme;

  const OfferCard({
    super.key,
    required this.code,
    required this.description,
    required this.color,
    required this.onApply,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.local_offer_outlined,
                  color: color,
                  size: 22,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  code,
                  style: TextStyle(
                    color: theme.onBg,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              IconButton(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF13A89B),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        content: Text("🎉 Code '$code' copied to clipboard!"),
                      ),
                    );
                  }
                },
                icon: Icon(
                  Icons.copy_rounded,
                  color: theme.onBgMuted,
                  size: 20,
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              color: theme.onBgMuted,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),

          InkWell(
            onTap: onApply,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(.2)),
              ),
              child: Center(
                child: Text(
                  'apply_coupon'.tr,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}