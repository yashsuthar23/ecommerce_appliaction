import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerSupportScreen extends StatelessWidget {
  const CustomerSupportScreen({super.key});

  static const Color primary = Color(0xFF1CC7B8);
  static const Color darkBg = Color(0xFF071B2F);
  static const Color secondaryBg = Color(0xFF0F7A72);

  /// Update these with your actual support contact details
  static const String supportPhone = "+919876543210";
  static const String supportEmail = "support@yourapp.com";

  Future<void> _callSupport() async {
    final uri = Uri(scheme: 'tel', path: supportPhone);
    try {
      final launched = await launchUrl(uri);
      if (!launched) {
        Get.snackbar(
          "Error",
          "Could not open dialer",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("CALL LAUNCH ERROR: $e");
      Get.snackbar(
        "Error",
        "Could not open dialer",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _emailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=Support Request',
    );
    try {
      final launched = await launchUrl(uri);
      if (!launched) {
        Get.snackbar(
          "Error",
          "Could not open email app",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      debugPrint("EMAIL LAUNCH ERROR: $e");
      Get.snackbar(
        "Error",
        "Could not open email app",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _openLiveChat() {
    Get.snackbar(
      "Live Chat",
      "Live chat is coming soon. Please use Call or Email for now.",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: secondaryBg,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [darkBg, secondaryBg, Color(0xFF15746D)],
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
                    color: Colors.white.withOpacity(.05),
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
                    color: Colors.white.withOpacity(.04),
                  ),
                ),
              ),

              Column(
                children: [
                  /// Custom AppBar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.10),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(.15),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              "Customer Support",
                              style: TextStyle(
                                color: Colors.white,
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

                  /// Main Content List
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          "How can we help you?",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Our support team is here to assist you.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(.75),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 30),

                        _supportTile(
                          icon: Icons.phone_in_talk_rounded,
                          title: "Call Us",
                          subtitle: supportPhone,
                          onTap: _callSupport,
                        ),
                        const SizedBox(height: 16),

                        _supportTile(
                          icon: Icons.email_outlined,
                          title: "Email Support",
                          subtitle: supportEmail,
                          onTap: _emailSupport,
                        ),
                        const SizedBox(height: 16),

                        _supportTile(
                          icon: Icons.chat_bubble_outline,
                          title: "Live Chat",
                          subtitle: "Available 9:00 AM - 6:00 PM",
                          onTap: _openLiveChat,
                        ),
                        const SizedBox(height: 16),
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

  Widget _supportTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(.08)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: primary),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: Colors.white.withOpacity(.70),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: Colors.white.withOpacity(.5),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
