import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  static const Color primary = Color(0xFF1CC7B8);
  static const Color darkBg = Color(0xFF071B2F);
  static const Color secondaryBg = Color(0xFF0F7A72);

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
            colors: [
              darkBg,
              secondaryBg,
              Color(0xFF15746D),
            ],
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
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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
                              "Offers & Coupons",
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

                  /// Offers List
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        const SizedBox(height: 10),
                        const Text(
                          "Available Offers",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Apply these coupons during checkout.",
                          style: TextStyle(
                            color: Colors.white.withOpacity(.75),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 25),

                        OfferCard(
                          code: "WELCOME50",
                          description: "Get 50% OFF on your first order",
                          color: const Color(0xff22E5D5),
                          onApply: () {},
                        ),
                        const SizedBox(height: 18),

                        OfferCard(
                          code: "SAVE100",
                          description: "Flat ₹100 OFF on orders above ₹999",
                          color: const Color(0xff00C896),
                          onApply: () {},
                        ),
                        const SizedBox(height: 18),

                        OfferCard(
                          code: "FREESHIP",
                          description: "Free Delivery on all orders",
                          color: const Color(0xff00D4FF),
                          onApply: () {},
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

  const OfferCard({
    super.key,
    required this.code,
    required this.description,
    required this.color,
    required this.onApply,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(.08),
        ),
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
                  style: const TextStyle(
                    color: Colors.white,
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        content: Text("🎉 Code '$code' copied to clipboard!"),
                      ),
                    );
                  }
                },
                icon: Icon(
                  Icons.copy_rounded,
                  color: Colors.white.withOpacity(.6),
                  size: 20,
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              color: Colors.white.withOpacity(.8),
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
                  "Apply Coupon",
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