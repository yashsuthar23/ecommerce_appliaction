import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  final String title;

  const PrivacyPolicyScreen({
    super.key,
    required this.title,
  });

  static const Color primary = Color(0xFF20D0C2);
  static const Color darkBg = Color(0xFF081C2D);

  @override
  Widget build(BuildContext context) {
    final bool isPrivacy = title.toLowerCase().contains("privacy");

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF081C2D),
              Color(0xFF0E4B4D),
              Color(0xFF15786D),
            ],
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
                  color: Colors.white.withOpacity(.06),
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
                  color: Colors.white.withOpacity(.04),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    isPrivacy ? "Your privacy matters to us 🔒" : "Please read carefully 📄",
                    style: TextStyle(
                      color: Colors.white.withOpacity(.8),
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
                        color: Colors.white.withOpacity(.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white.withOpacity(.12)),
                      ),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Column(
                          children: [
                            _section(
                              isPrivacy ? "Security & Privacy" : "Terms & Conditions",
                              isPrivacy
                                  ? "Your privacy is important to us. We protect your information and ensure a safe shopping experience while using our application."
                                  : "By using this application you agree to follow all policies, terms and conditions provided by our platform.",
                            ),
                            _section(
                              "Consent",
                              "By using our application, you consent to our policies and agree to the collection and use of information according to these terms.",
                            ),
                            _section(
                              "Personal Information",
                              "We may collect your name, email address, phone number, billing address and shipping details to process orders efficiently.",
                            ),
                            _section(
                              "Data Usage",
                              "Collected data helps us improve services, personalize your experience, process transactions and provide customer support.",
                            ),
                            _section(
                              "Price & Availability",
                              "Product prices and availability are subject to change without notice. We reserve the right to update information anytime.",
                            ),
                            _section(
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
                        color: Colors.white.withOpacity(.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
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

  Widget _section(String title, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: primary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              color: Colors.white.withOpacity(.85),
              height: 1.7,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}