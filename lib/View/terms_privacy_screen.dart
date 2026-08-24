import 'package:flutter/material.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
/// Small immutable bundle of the colors that change between light/dark mode.
/// Computed fresh on every build() instead of being stored as mutable
/// fields on a StatelessWidget (which is unsafe: a single widget instance
/// can be reused across rebuilds/hot reloads, so mutable instance fields
/// on a StatelessWidget lead to stale or inconsistent theme state).
class _TermsTheme {
  final bool isDark;
  final Color onBg;
  final Color onBgMuted;
  final Color cardBg;
  final Color cardBorder;
  final Color sectionBg;
  final Color iconButtonBg;
  final List<Color> bgGradient;

  const _TermsTheme({
    required this.isDark,
    required this.onBg,
    required this.onBgMuted,
    required this.cardBg,
    required this.cardBorder,
    required this.sectionBg,
    required this.iconButtonBg,
    required this.bgGradient,
  });

  factory _TermsTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return const _TermsTheme(
        isDark: true,
        onBg: Colors.white,
        onBgMuted: Color(0xD9FFFFFF), // white @ 85%
        cardBg: Color(0x1FFFFFFF), // white @ 12%
        cardBorder: Color(0x1AFFFFFF), // white @ 10%
        sectionBg: Color(0x14FFFFFF), // white @ 8%
        // The back-button chip is *not* the same as cardBg: it's a distinct,
        // lighter overlay, same as the original static version's
        // Colors.white.withOpacity(.1).
        iconButtonBg: Color(0x1AFFFFFF), // white @ 10%
        bgGradient: [
          TermsPrivacyScreen.darkBg,
          TermsPrivacyScreen.secondaryBg,
          Color(0xFF15746D),
        ],
      );
    }

    return const _TermsTheme(
      isDark: false,
      onBg: Color(0xFF0B2530),
      onBgMuted: Color(0xFF4B6B70),
      cardBg: Colors.white,
      cardBorder: Color(0xFFD8EDEA),
      sectionBg: Color(0xFFF1FAF8),
      // Opaque in light mode: a translucent chip would wash out against the
      // pale background, so match the card surface instead.
      iconButtonBg: Colors.white,
      bgGradient: [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ],
    );
  }
}

class TermsPrivacyScreen extends StatelessWidget {
  final String title;

  const TermsPrivacyScreen({super.key, required this.title});

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF081C2D);
  static const Color secondaryBg = Color(0xFF0E3D47);

  @override
  Widget build(BuildContext context) {
    final theme = _TermsTheme.of(context);
    final bool isPrivacy = title.toLowerCase().contains("privacy");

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
          child: Column(
            children: [
              _buildHeader(context, isPrivacy, theme),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: theme.cardBg,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: theme.cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPrivacy
                              ? "Please read our privacy guidelines carefully. We value your trust and ensure your personal data remains fully protected."
                              : "Please read the following information carefully. By using our services, you agree to comply with all terms, conditions, and policies outlined below.",
                          style: TextStyle(
                            color: theme.onBgMuted,
                            height: 1.8,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 25),

                        ...(isPrivacy
                            ? _buildPrivacySections(theme)
                            : _buildTermsSections(theme)),

                        const SizedBox(height: 10),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {},
                            icon: Icon(
                              Icons.arrow_forward,
                              color: primary,
                            ),
                            label: Text(
                              "Read More",
                              style: TextStyle(
                                color: primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPrivacySections(_TermsTheme theme) {
    return [
      buildSection(
        theme,
        "Data Collection",
        "We safely collect personal details like your name, phone number, and address strictly to provide smooth delivery services and transaction handling.",
      ),
      buildSection(
        theme,
        "Information Security",
        "Your data security is top priority. We implement advanced standard encryption protocols to prevent unauthorized access or leaks.",
      ),
      buildSection(
        theme,
        "Third Party Sharing",
        "We never sell your data. Information is only shared with verified shipping providers or payment gateways required to fulfill your orders.",
      ),
    ];
  }

  List<Widget> _buildTermsSections(_TermsTheme theme) {
    return [
      buildSection(
        theme,
        "Our Delivery Services",
        "We strive to provide reliable and timely delivery services. Delivery times may vary depending on location, weather conditions, and product availability.",
      ),
      buildSection(
        theme,
        "Price & Availability",
        "Prices are subject to change without notice. Product availability depends on current inventory levels and supplier conditions.",
      ),
      buildSection(
        theme,
        "Copyright & Ownership",
        "All logos, images, content, and materials displayed within the application are protected by copyright laws and remain the property of their respective owners.",
      ),
    ];
  }

  Widget _buildHeader(BuildContext context, bool isPrivacy, _TermsTheme theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(15),
            child: Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color: theme.iconButtonBg,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: theme.onBg,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: theme.onBg,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              isPrivacy ? Icons.privacy_tip_outlined : Icons.description_outlined,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSection(_TermsTheme theme, String heading, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.sectionBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: TextStyle(
              color: primary,
              fontSize: 18,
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