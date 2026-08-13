import 'package:flutter/material.dart';

class TermsPrivacyScreen extends StatelessWidget {
  final String title;

  const TermsPrivacyScreen({super.key, required this.title});

  static const Color primary = Color(0xFF20C7B7);
  static const Color darkBg = Color(0xFF081C2D);
  static const Color secondaryBg = Color(0xFF0E3D47);

  @override
  Widget build(BuildContext context) {

    final bool isPrivacy = title.toLowerCase().contains("privacy");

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
          child: Column(
            children: [
              _buildHeader(context, isPrivacy),

              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.12),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPrivacy
                              ? "Please read our privacy guidelines carefully. We value your trust and ensure your personal data remains fully protected."
                              : "Please read the following information carefully. By using our services, you agree to comply with all terms, conditions, and policies outlined below.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(.85),
                            height: 1.8,
                            fontSize: 14,
                          ),
                        ),

                        const SizedBox(height: 25),


                        ...(isPrivacy ? _buildPrivacySections() : _buildTermsSections()),

                        const SizedBox(height: 10),

                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.arrow_forward,
                              color: primary,
                            ),
                            label: const Text(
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

  List<Widget> _buildPrivacySections() {
    return [
      buildSection(
        "Data Collection",
        "We safely collect personal details like your name, phone number, and address strictly to provide smooth delivery services and transaction handling.",
      ),
      buildSection(
        "Information Security",
        "Your data security is top priority. We implement advanced standard encryption protocols to prevent unauthorized access or leaks.",
      ),
      buildSection(
        "Third Party Sharing",
        "We never sell your data. Information is only shared with verified shipping providers or payment gateways required to fulfill your orders.",
      ),
    ];
  }

  List<Widget> _buildTermsSections() {
    return [
      buildSection(
        "Our Delivery Services",
        "We strive to provide reliable and timely delivery services. Delivery times may vary depending on location, weather conditions, and product availability.",
      ),
      buildSection(
        "Price & Availability",
        "Prices are subject to change without notice. Product availability depends on current inventory levels and supplier conditions.",
      ),
      buildSection(
        "Copyright & Ownership",
        "All logos, images, content, and materials displayed within the application are protected by copyright laws and remain the property of their respective owners.",
      ),
    ];
  }

  Widget _buildHeader(BuildContext context, bool isPrivacy) {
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
                color: Colors.white.withOpacity(.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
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

  Widget buildSection(String heading, String content) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: const TextStyle(
              color: primary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              color: Colors.white.withOpacity(.8),
              height: 1.7,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}