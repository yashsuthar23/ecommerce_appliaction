import 'package:flutter/material.dart';
import 'login_screen.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const Color primary = Color(0xFF0F766E);
  static const Color secondary = Color(0xFF14B8A6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A),
              Color(0xFF134E4A),
              Color(0xFF0F766E),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // TOP GLOW
              Positioned(
                top: -120,
                right: -80,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(.05),
                  ),
                ),
              ),

              // BOTTOM GLOW
              Positioned(
                bottom: -120,
                left: -80,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(.04),
                  ),
                ),
              ),

              // MAIN CONTENT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(),

                    Container(
                      height: 130,
                      width: 130,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logoemart.png',
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // TITLE
                    const Text(
                      "eMart\nShop Smarter\nLive Better",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // DESCRIPTION
                    Text(
                      "Discover premium fashion, accessories,\n"
                          "and lifestyle products from top brands.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(.75),
                        fontSize: 16,
                        height: 1.55,
                      ),
                    ),

                    const SizedBox(height: 35),

                    // GLASS CARD
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.08),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(.1),
                        ),
                      ),
                      child: Column(
                        children: [
                          // LOGIN
                          _button(
                            context,
                            text: "Login",
                            isLogin: true,
                          ),

                          const SizedBox(height: 16),

                          // CREATE ACCOUNT
                          _button(
                            context,
                            text: "Create Account",
                            isLogin: false,
                            isOutlined: true,
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // FOOTER
                    Text(
                      "Trusted by thousands of shoppers",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(.6),
                        fontSize: 13,
                        letterSpacing: 1,
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button(
      BuildContext context, {
        required String text,
        required bool isLogin,
        bool isOutlined = false,
      }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: isOutlined
          ? OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: const BorderSide(
            color: Colors.white,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LoginPage(
                isLogin: isLogin,
              ),
            ),
          );
        },
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      )
          : Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              secondary,
              primary,
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.teal.withOpacity(.4),
              blurRadius: 20,
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LoginPage(
                  isLogin: isLogin,
                ),
              ),
            );
          },
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}