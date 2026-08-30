import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/login_controller.dart';
import 'category_screen.dart';
import 'home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _mainController;
  late final AnimationController _backgroundController;
  late final AnimationController _glowController;
  late final AnimationController _loadingController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoRotation;

  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;

  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;

  // ============================================================
  // BRAND PALETTE — matches CategoryScreen (primary / darkBg) so the
  // splash screen doesn't hand off to a visibly different teal/navy the
  // instant the app loads. `accent` is a lighter tint of the same primary
  // hue (not a separate blue-cyan) so the logo gradient and shader-mask
  // title read as one consistent brand color, just lit from a different
  // angle, rather than two different color families.
  // ============================================================
  static const Color darkBg = Color(0xFF081C2C);
  static const Color darkBgAlt = Color(0xFF0D3B3B);
  static const Color primary = Color(0xFF18C4B8);
  static const Color accent = Color(0xFF5EEAD4);

  @override
  void initState() {
    super.initState();

    _setupAnimations();

    _mainController.forward();
    _backgroundController.repeat(reverse: true);
    _glowController.repeat(reverse: true);
    _loadingController.repeat();

    _navigate();
  }

  // ============================================================
  // ANIMATIONS
  // ============================================================

  void _setupAnimations() {
    // Main animation
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // Logo fade
    _logoFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.28, curve: Curves.easeOut),
    );

    // Logo scale
    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.48, curve: Curves.elasticOut),
      ),
    );

    // Logo rotation
    _logoRotation = Tween<double>(begin: -0.10, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    // Title
    _titleFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.30, 0.62, curve: Curves.easeOut),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.45), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.30, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    // Tagline
    _taglineFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.52, 0.82, curve: Curves.easeOut),
    );

    _taglineSlide =
        Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _mainController,
            curve: const Interval(0.52, 0.86, curve: Curves.easeOutCubic),
          ),
        );

    // Background
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );

    // Glow
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    // Loading dots
    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  // ============================================================
  // NAVIGATION or timing
  // ============================================================

  Future<void> _navigate() async {
    // Keep splash visible for a smooth experience.
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;

    bool isLoggedIn = false;

    try {
      isLoggedIn = await LoginController.isLoggedIn();
    } catch (_) {
      isLoggedIn = false;
    }

    if (!mounted) return;

    final nextScreen = isLoggedIn ? const CategoryScreen() : const HomePage();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 700),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (context, animation, secondaryAnimation) {
          return nextScreen;
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );

          final slide =
          Tween<Offset>(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );

          return FadeTransition(
            opacity: fade,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _mainController.dispose();
    _backgroundController.dispose();
    _glowController.dispose();
    _loadingController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: AnimatedBuilder(
        animation: _backgroundController,
        builder: (context, child) {
          final value = _backgroundController.value;

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1.0 + (value * 0.35), -1.0 + (value * 0.25)),
                end: Alignment(1.0 - (value * 0.35), 1.0 - (value * 0.25)),
                // Same three-stop navy -> teal wash used behind the home
                // feed in CategoryScreen, so the transition from splash to
                // home reads as one continuous background, not a hand-off
                // between two different themes.
                colors: const [darkBg, Color(0xFF0D2D3F), darkBgAlt, darkBg],
                stops: const [0.0, 0.35, 0.70, 1.0],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Stack(
            children: [
              // ==================================================
              // TOP GLOW
              // ==================================================
              AnimatedBuilder(
                animation: _backgroundController,
                builder: (context, child) {
                  final value = _backgroundController.value;

                  return Positioned(
                    top: 40 + (value * 45),
                    right: -90 + (value * 25),
                    child: _blurBlob(250, accent.withOpacity(0.08)),
                  );
                },
              ),

              // ==================================================
              // BOTTOM GLOW
              // ==================================================
              AnimatedBuilder(
                animation: _backgroundController,
                builder: (context, child) {
                  final value = _backgroundController.value;

                  return Positioned(
                    bottom: 60 + (value * 35),
                    left: -100 + (value * 25),
                    child: _blurBlob(280, primary.withOpacity(0.08)),
                  );
                },
              ),

              // ==================================================
              // CENTER GLOW
              // ==================================================
              Center(
                child: AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    final value = _glowController.value;

                    final size = 280 + (value * 25);

                    return Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            primary.withOpacity(0.10 + (value * 0.05)),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ==================================================
              // MAIN CONTENT
              // ==================================================
              Center(
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    _mainController,
                    _glowController,
                  ]),
                  builder: (context, child) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ========================================
                        // LOGO
                        // ========================================
                        Opacity(
                          opacity: _logoFade.value,
                          child: Transform.rotate(
                            angle: _logoRotation.value * math.pi,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: _buildLogo(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // ========================================
                        // eMart TITLE
                        // ========================================
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: ShaderMask(
                              shaderCallback: (bounds) {
                                return const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [Colors.white, accent],
                                ).createShader(bounds);
                              },
                              child: const Text(
                                'eMart',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 11),

                        // ========================================
                        // TAGLINE
                        // ========================================
                        FadeTransition(
                          opacity: _taglineFade,
                          child: SlideTransition(
                            position: _taglineSlide,
                            child: Text(
                              'everything_you_need'.tr,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.72),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 2.5,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 38),

                        // ========================================
                        // LOADING DOTS
                        // ========================================
                        FadeTransition(
                          opacity: _taglineFade,
                          child: _buildLoadingDots(),
                        ),
                      ],
                    );
                  },
                ),
              ),

              // ==================================================
              // BOTTOM TEXT
              // ==================================================
              Positioned(
                left: 0,
                right: 0,
                bottom: 28,
                child: FadeTransition(
                  opacity: _taglineFade,
                  child: Text(
                    'shopping_made_simple'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.32),
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.8,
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

  // ============================================================
  // LOGO WIDGET
  // ============================================================

  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final glow = _glowController.value;

        return Container(
          width: 136,
          height: 136,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [accent, primary, Color(0xFF0F766E)],
            ),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.18 + (glow * 0.16)),
                blurRadius: 24 + (glow * 14),
                spreadRadius: 2 + (glow * 4),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.30),
                blurRadius: 25,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(31),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Image.asset(
                'assets/images/logoemart.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.shopping_cart_rounded,
                    size: 58,
                    color: primary,
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // LOADING DOTS
  // ============================================================

  Widget _buildLoadingDots() {
    return AnimatedBuilder(
      animation: _loadingController,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final raw = (_loadingController.value - (index * 0.20)) % 1.0;

            final wave = math.sin(raw * math.pi);

            final scale = 0.65 + (wave * 0.55);

            final opacity = 0.45 + (wave * 0.55);

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(colors: [accent, primary]),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.35 * opacity),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  // ============================================================
  // BLUR BLOB
  // ============================================================

  Widget _blurBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [BoxShadow(color: color, blurRadius: 100, spreadRadius: 45)],
      ),
    );
  }
}