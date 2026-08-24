import 'package:flutter/material.dart';
import 'login_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color secondary = Color(0xFF14B8A6);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _contentController;

  @override
  void initState() {
    super.initState();

    // Background glow animation
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    // Main content animation
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _contentController.forward();
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Animation<double> _fade(double begin, double end) {
    return CurvedAnimation(
      parent: _contentController,
      curve: Interval(
        begin,
        end,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Animation<Offset> _slide(
      double begin,
      double end,
      ) {
    return Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: Interval(
          begin,
          end,
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Color> bgGradient = isDark
        ? const [Color(0xFF0F172A), Color(0xFF134E4A), Color(0xFF0F766E)]
        : const [Color(0xFFEFFBF9), Color(0xFFDCF3EE), Color(0xFFC7E9E1)];

    final Color onBg = isDark ? Colors.white : const Color(0xFF0B2530);
    final Color onBgMuted = isDark
        ? Colors.white.withOpacity(.75)
        : const Color(0xFF33555A);
    final Color onBgFaint = isDark
        ? Colors.white.withOpacity(.6)
        : const Color(0xFF5E7B7F);
    final Color glowColor = isDark
        ? Colors.white.withOpacity(.05)
        : HomePage.primary.withOpacity(.06);
    final Color glowColorAlt = isDark
        ? Colors.white.withOpacity(.04)
        : HomePage.primary.withOpacity(.05);
    final Color logoTileBg = isDark ? Colors.white : Colors.white;
    final Color cardBg = isDark
        ? Colors.white.withOpacity(.08)
        : Colors.white;
    final Color cardBorder = isDark
        ? Colors.white.withOpacity(.10)
        : const Color(0xFFD8EDEA);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ============================================================
              // TOP GLOW
              // ============================================================

              AnimatedBuilder(
                animation: _backgroundController,
                builder: (context, child) {
                  final value = Curves.easeInOut.transform(
                    _backgroundController.value,
                  );

                  return Positioned(
                    top: -120 + (value * 30),
                    right: -80 + (value * 20),
                    child: Transform.scale(
                      scale: 1.0 + (value * 0.12),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: glowColor,
                  ),
                ),
              ),

              // ============================================================
              // BOTTOM GLOW
              // ============================================================

              AnimatedBuilder(
                animation: _backgroundController,
                builder: (context, child) {
                  final value = Curves.easeInOut.transform(
                    _backgroundController.value,
                  );

                  return Positioned(
                    bottom: -120 + (value * 25),
                    left: -80 + (value * 15),
                    child: Transform.scale(
                      scale: 1.0 + (value * 0.10),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: glowColorAlt,
                  ),
                ),
              ),

              // ============================================================
              // MAIN CONTENT
              // ============================================================

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(),

                    // ======================================================
                    // LOGO - FADE + SCALE
                    // ======================================================

                    FadeTransition(
                      opacity: _fade(0.0, 0.35),
                      child: ScaleTransition(
                        scale: Tween<double>(
                          begin: 0.65,
                          end: 1.0,
                        ).animate(
                          CurvedAnimation(
                            parent: _contentController,
                            curve: const Interval(
                              0.0,
                              0.40,
                              curve: Curves.easeOutBack,
                            ),
                          ),
                        ),
                        child: Container(
                          height: 130,
                          width: 130,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: logoTileBg,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.18),
                                blurRadius: 25,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/logoemart.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ======================================================
                    // TITLE - FADE + SLIDE
                    // ======================================================

                    FadeTransition(
                      opacity: _fade(0.20, 0.50),
                      child: SlideTransition(
                        position: _slide(0.20, 0.50),
                        child: Text(
                          "eMart\nShop Smarter\nLive Better",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: onBg,
                            fontSize: 38,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ======================================================
                    // DESCRIPTION - FADE + SLIDE
                    // ======================================================

                    FadeTransition(
                      opacity: _fade(0.35, 0.60),
                      child: SlideTransition(
                        position: _slide(0.35, 0.60),
                        child: Text(
                          "Discover premium fashion, accessories,\n"
                              "and lifestyle products from top brands.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: onBgMuted,
                            fontSize: 16,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // ======================================================
                    // GLASS CARD - FADE + SLIDE
                    // ======================================================

                    FadeTransition(
                      opacity: _fade(0.45, 0.75),
                      child: SlideTransition(
                        position: _slide(0.45, 0.75),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: cardBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(.08),
                                blurRadius: 30,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // LOGIN BUTTON
                              _AnimatedButton(
                                text: "Login",
                                isOutlined: false,
                                delay: 0.55,
                                animationController:
                                _contentController,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      transitionDuration:
                                      const Duration(
                                        milliseconds: 500,
                                      ),
                                      pageBuilder:
                                          (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          ) =>
                                      const LoginPage(
                                        isLogin: true,
                                      ),
                                      transitionsBuilder:
                                          (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                          ) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0.15, 0),
                                              end: Offset.zero,
                                            ).animate(
                                              CurvedAnimation(
                                                parent: animation,
                                                curve: Curves.easeOutCubic,
                                              ),
                                            ),
                                            child: child,
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),

                              const SizedBox(height: 16),

                              // CREATE ACCOUNT BUTTON
                              _AnimatedButton(
                                text: "Create Account",
                                isOutlined: true,
                                delay: 0.65,
                                animationController:
                                _contentController,
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      transitionDuration:
                                      const Duration(
                                        milliseconds: 500,
                                      ),
                                      pageBuilder:
                                          (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          ) =>
                                      const LoginPage(
                                        isLogin: false,
                                      ),
                                      transitionsBuilder:
                                          (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                          child,
                                          ) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0.15, 0),
                                              end: Offset.zero,
                                            ).animate(
                                              CurvedAnimation(
                                                parent: animation,
                                                curve: Curves.easeOutCubic,
                                              ),
                                            ),
                                            child: child,
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const Spacer(),

                    // ======================================================
                    // FOOTER - FADE
                    // ======================================================

                    FadeTransition(
                      opacity: _fade(0.75, 1.0),
                      child: Text(
                        "Trusted by thousands of shoppers",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: onBgFaint,
                          fontSize: 13,
                          letterSpacing: 1,
                        ),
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
}

// ============================================================================
// ANIMATED BUTTON
// ============================================================================

class _AnimatedButton extends StatefulWidget {
  final String text;
  final bool isOutlined;
  final double delay;
  final AnimationController animationController;
  final VoidCallback onPressed;

  const _AnimatedButton({
    required this.text,
    required this.isOutlined,
    required this.delay,
    required this.animationController,
    required this.onPressed,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color outlineColor = isDark ? Colors.white : HomePage.primary;
    final Color outlineHoverFill = isDark
        ? Colors.white.withOpacity(.08)
        : HomePage.primary.withOpacity(.08);
    final Color outlineTextColor = isDark ? Colors.white : HomePage.primary;

    final Animation<double> animation = CurvedAnimation(
      parent: widget.animationController,
      curve: Interval(
        widget.delay,
        (widget.delay + 0.30).clamp(0.0, 1.0),
        curve: Curves.easeOutCubic,
      ),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(animation),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            setState(() {
              _isHovered = true;
            });
          },
          onExit: (_) {
            setState(() {
              _isHovered = false;
            });
          },
          child: GestureDetector(
            onTapDown: (_) {
              setState(() {
                _isPressed = true;
              });
            },
            onTapUp: (_) {
              setState(() {
                _isPressed = false;
              });
            },
            onTapCancel: () {
              setState(() {
                _isPressed = false;
              });
            },
            onTap: widget.onPressed,
            child: AnimatedScale(
              scale: _isPressed
                  ? 0.96
                  : (_isHovered ? 1.02 : 1.0),
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: double.infinity,
                height: 58,
                decoration: widget.isOutlined
                    ? BoxDecoration(
                  color: _isHovered
                      ? outlineHoverFill
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: outlineColor,
                    width: _isHovered ? 2 : 1.5,
                  ),
                )
                    : BoxDecoration(
                  gradient:  LinearGradient(
                    colors: [
                      HomePage.secondary,
                      HomePage.primary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: HomePage.secondary.withOpacity(
                        _isHovered ? .65 : .40,
                      ),
                      blurRadius: _isHovered ? 28 : 20,
                      spreadRadius: _isHovered ? 2 : 0,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: widget.isOutlined ? outlineTextColor : Colors.white,
                      fontSize: _isHovered ? 18 : 17,
                      fontWeight: FontWeight.bold,
                    ),
                    child: Text(widget.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}