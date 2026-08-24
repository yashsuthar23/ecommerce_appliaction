import 'package:flutter/material.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
/// Small immutable bundle of the colors that change between light/dark mode.
/// Computed fresh on every build() instead of being stored as mutable
/// fields on a StatelessWidget (which is unsafe: a single widget instance
/// can be reused across rebuilds/hot reloads, so mutable instance fields
/// on a StatelessWidget lead to stale or inconsistent theme state).
class _PolicyTheme {
  final bool isDark;
  final Color onBg;
  final Color onBgMuted;
  final Color cardBg;
  final Color cardBorder;
  final Color sectionBg;
  final Color circle1;
  final Color circle2;
  final List<Color> bgGradient;

  const _PolicyTheme({
    required this.isDark,
    required this.onBg,
    required this.onBgMuted,
    required this.cardBg,
    required this.cardBorder,
    required this.sectionBg,
    required this.circle1,
    required this.circle2,
    required this.bgGradient,
  });

  factory _PolicyTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return const _PolicyTheme(
        isDark: true,
        onBg: Colors.white,
        onBgMuted: Color(0xCCFFFFFF), // white @ 80%
        cardBg: Color(0x1FFFFFFF), // white @ 12%
        cardBorder: Color(0x1FFFFFFF), // white @ 12%
        sectionBg: Color(0x0FFFFFFF), // white @ 6%
        circle1: Color(0x0FFFFFFF), // white @ 6%
        circle2: Color(0x0AFFFFFF), // white @ 4%
        bgGradient: [
          PrivacyPolicyScreen.darkBg,
          Color(0xFF0E4B4D),
          Color(0xFF15786D),
        ],
      );
    }

    return const _PolicyTheme(
      isDark: false,
      onBg: Color(0xFF0B2530),
      onBgMuted: Color(0xFF4B6B70),
      cardBg: Colors.white,
      cardBorder: Color(0xFFD8EDEA),
      sectionBg: Color(0xFFF1FAF8),
      circle1: Color(0x0D009688), // teal @ 5%
      circle2: Color(0x0A009688), // teal @ 4%
      bgGradient: [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ],
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  final String title;

  const PrivacyPolicyScreen({
    super.key,
    required this.title,
  });

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF081C2D);

  @override
  Widget build(BuildContext context) {
    final theme = _PolicyTheme.of(context);
    final bool isPrivacy = title.toLowerCase().contains("privacy");

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.bgGradient,
          ),
        ),
        child: Stack(
          children: [
            /// Background Circles
            Positioned(
              top: -120,
              right: -80,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: theme.circle1,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -70,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: theme.circle2,
                  shape: BoxShape.circle,
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 60),

                  /// Header Icon
                  Container(
                    height: 95,
                    width: 95,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF27E1D0), Color(0xFF13A79C)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(.35),
                          blurRadius: 25,
                          spreadRadius: 3,
                        ),
                      ],
                    ),
                    child: Icon(
                      isPrivacy ? Icons.privacy_tip_rounded : Icons.description_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    title,
                    style: TextStyle(
                      color: theme.onBg,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isPrivacy ? "Your privacy matters to us 🔒" : "Please read carefully 📄",
                    style: TextStyle(
                      color: theme.onBgMuted,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 25),

                  /// Content Card
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: theme.cardBg,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: theme.cardBorder),
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            _section(
                              theme,
                              isPrivacy ? "Security & Privacy" : "Terms & Conditions",
                              isPrivacy
                                  ? "Your privacy is important to us. We protect your information and ensure a safe shopping experience while using our application."
                                  : "By using this application you agree to follow all policies, terms and conditions provided by our platform.",
                            ),
                            _section(
                              theme,
                              "Consent",
                              "By using our application, you consent to our policies and agree to the collection and use of information according to these terms.",
                            ),
                            _section(
                              theme,
                              "Personal Information",
                              "We may collect your name, email address, phone number, billing address and shipping details to process orders efficiently.",
                            ),
                            _section(
                              theme,
                              "Data Usage",
                              "Collected data helps us improve services, personalize your experience, process transactions and provide customer support.",
                            ),
                            _section(
                              theme,
                              "Price & Availability",
                              "Product prices and availability are subject to change without notice. We reserve the right to update information anytime.",
                            ),
                            _section(
                              theme,
                              "Copyright",
                              "All content including logos, designs, images and text belongs to the company and is protected by copyright laws.",
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: const Text(
                                  "Read More",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            /// Back Button
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: theme.cardBg,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: theme.onBg,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(_PolicyTheme theme, String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.sectionBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              color: theme.onBgMuted,
              height: 1.7,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}