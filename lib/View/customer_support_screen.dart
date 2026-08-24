import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
/// ===============================================================
/// Customer Support Snackbar
/// ===============================================================

void _showSupportSnackbar(
    String title,
    String message, {
      bool isError = false,
      Color? backgroundColor,
    }) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    borderRadius: 16,
    backgroundColor: backgroundColor ??
        (isError
            ? const Color(0xFFE53935)
            : CustomerSupportScreen.primary),
    colorText: Colors.white,
    icon: Icon(
      isError
          ? Icons.error_outline_rounded
          : Icons.check_circle_outline_rounded,
      color: Colors.white,
    ),
    duration: const Duration(seconds: 2),
    forwardAnimationCurve: Curves.elasticOut,
    reverseAnimationCurve: Curves.easeInBack,
    animationDuration: const Duration(milliseconds: 550),
  );
}

/// ===============================================================
/// Shared theme-aware palette for this screen.
/// Every widget below reads its colors from _SupportColors.of(context)
/// instead of the old fixed CustomerSupportScreen.* constants, so the
/// whole screen adapts to Light / Dark / System automatically.
/// ===============================================================

class _SupportColors {
  final bool isDark;
  final List<Color> bgGradient;
  final Color textPrimary;
  final Color textSecondary;
  final Color textLight;
  final Color cardBg;
  final Color cardBorder;
  final Color iconBg;
  final Color backArrowBg;
  final Color backArrowBorder;

  const _SupportColors({
    required this.isDark,
    required this.bgGradient,
    required this.textPrimary,
    required this.textSecondary,
    required this.textLight,
    required this.cardBg,
    required this.cardBorder,
    required this.iconBg,
    required this.backArrowBg,
    required this.backArrowBorder,
  });

  factory _SupportColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return _SupportColors(
        isDark: true,
        bgGradient: const [
          Color(0xFF071B2F),
          Color(0xFF0F4C5C),
          Color(0xFF15746D),
        ],
        textPrimary: Colors.white,
        textSecondary: Colors.white70,
        textLight: Colors.white38,
        cardBg: Colors.white.withOpacity(.08),
        cardBorder: Colors.white.withOpacity(.12),
        iconBg: Colors.white.withOpacity(.12),
        backArrowBg: Colors.white.withOpacity(.10),
        backArrowBorder: Colors.white.withOpacity(.15),
      );
    }

    return const _SupportColors(
      isDark: false,
      bgGradient: [
        Color(0xFFFFFFFF),
        Color(0xFFF7FCFB),
        Color(0xFFEAF8F5),
      ],
      textPrimary: CustomerSupportScreen.textPrimary,
      textSecondary: CustomerSupportScreen.textSecondary,
      textLight: CustomerSupportScreen.textLight,
      cardBg: Colors.white,
      cardBorder: CustomerSupportScreen.cardBorder,
      iconBg: CustomerSupportScreen.iconBackground,
      backArrowBg: Color(0xFFEAF8F5),
      backArrowBorder: Color(0xFFD6ECE8),
    );
  }
}

/// ===============================================================
/// Customer Support Screen
/// ===============================================================

class CustomerSupportScreen extends StatefulWidget {
  const CustomerSupportScreen({super.key});

  static Color get primary => ThemeController.to.accentColor.value;

  // Light theme colors
  static const Color background = Color(0xFFF7FCFB);
  static const Color background2 = Color(0xFFEFFAF8);

  static const Color textPrimary = Color(0xFF102A30);
  static const Color textSecondary = Color(0xFF60787C);
  static const Color textLight = Color(0xFF8A9EA1);

  static const Color cardBorder = Color(0xFFDCEDEA);
  static const Color iconBackground = Color(0xFFE8F8F5);

  /// Update these with your actual support contact details.
  static const String supportPhone = "+918980888243";
  static const String supportEmail = "support@yourapp.com";

  @override
  State<CustomerSupportScreen> createState() =>
      _CustomerSupportScreenState();
}

class _CustomerSupportScreenState extends State<CustomerSupportScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;

  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;

  late final Animation<double> _subtitleFade;

  final List<_SupportTileData> _tiles = const [
    _SupportTileData(
      icon: Icons.phone_in_talk_rounded,
      title: "Call Us",
      subtitle: CustomerSupportScreen.supportPhone,
    ),
    _SupportTileData(
      icon: Icons.email_outlined,
      title: "Email Support",
      subtitle: CustomerSupportScreen.supportEmail,
    ),
    _SupportTileData(
      icon: Icons.chat_bubble_outline_rounded,
      title: "Live Chat",
      subtitle: "Available 9:00 AM - 6:00 PM",
    ),
  ];

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    /// Header fade
    _headerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(
        0.0,
        0.45,
        curve: Curves.easeOut,
      ),
    );

    /// Header slide
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(
          0.0,
          0.45,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    /// Title fade
    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(
        0.25,
        0.65,
        curve: Curves.easeOut,
      ),
    );

    /// Title slide
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(
          0.25,
          0.65,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    /// Subtitle fade
    _subtitleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(
        0.5,
        1.0,
        curve: Curves.easeOut,
      ),
    );

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  /// ===============================================================
  /// Call Support
  /// ===============================================================

  Future<void> _callSupport() async {
    final uri = Uri(
      scheme: 'tel',
      path: CustomerSupportScreen.supportPhone,
    );

    try {
      final launched = await launchUrl(uri);

      if (launched) {
        _showSupportSnackbar(
          "Success",
          "Opening dialer…",
        );
      } else {
        _showSupportSnackbar(
          "Error",
          "Could not open dialer",
          isError: true,
        );
      }
    } catch (e) {
      debugPrint("CALL LAUNCH ERROR: $e");

      _showSupportSnackbar(
        "Error",
        "Could not open dialer",
        isError: true,
      );
    }
  }

  /// ===============================================================
  /// Email Support
  /// ===============================================================

  Future<void> _emailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: CustomerSupportScreen.supportEmail,
      queryParameters: const {
        'subject': 'Support Request',
      },
    );

    try {
      final launched = await launchUrl(uri);

      if (launched) {
        _showSupportSnackbar(
          "Success",
          "Opening email app…",
        );
      } else {
        _showSupportSnackbar(
          "Error",
          "Could not open email app",
          isError: true,
        );
      }
    } catch (e) {
      debugPrint("EMAIL LAUNCH ERROR: $e");

      _showSupportSnackbar(
        "Error",
        "Could not open email app",
        isError: true,
      );
    }
  }

  /// ===============================================================
  /// Live Chat
  /// ===============================================================

  void _openLiveChat() {
    _showSupportSnackbar(
      "Live Chat",
      "Live chat is coming soon. Please use Call or Email for now.",
      backgroundColor: CustomerSupportScreen.primary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _SupportColors.of(context);

    final actions = [
      _callSupport,
      _emailSupport,
      _openLiveChat,
    ];

    return Scaffold(
      backgroundColor: c.bgGradient.first,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: c.bgGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// =================================================
              /// Floating Background Circle 1
              /// =================================================

              Positioned(
                top: -120,
                right: -80,
                child: _FloatingCircle(
                  size: 250,
                  opacity: c.isDark ? .09 : .045,
                  travel: 16,
                  duration: const Duration(milliseconds: 4600),
                ),
              ),

              /// =================================================
              /// Floating Background Circle 2
              /// =================================================

              Positioned(
                bottom: -100,
                left: -70,
                child: _FloatingCircle(
                  size: 220,
                  opacity: c.isDark ? .07 : .035,
                  travel: 14,
                  duration: const Duration(milliseconds: 5200),
                ),
              ),

              Column(
                children: [
                  /// =================================================
                  /// Header
                  /// =================================================

                  FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            _AnimatedBackButton(
                              onTap: () {
                                Navigator.pop(context);
                              },
                            ),

                            Expanded(
                              child: Center(
                                child: Text(
                                  "Customer Support",
                                  style: TextStyle(
                                    color: c.textPrimary,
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
                    ),
                  ),

                  const SizedBox(height: 15),

                  /// =================================================
                  /// Main Content
                  /// =================================================

                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      children: [
                        const SizedBox(height: 10),

                        /// Title
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: Text(
                              "How can we help you?",
                              style: TextStyle(
                                color: c.textPrimary,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        /// Subtitle
                        FadeTransition(
                          opacity: _subtitleFade,
                          child: Text(
                            "Our support team is here to assist you.",
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        /// =================================================
                        /// Support Tiles
                        /// =================================================

                        for (int i = 0; i < _tiles.length; i++) ...[
                          _StaggeredEntrance(
                            index: i,
                            child: _SupportTile(
                              data: _tiles[i],
                              onTap: actions[i],
                            ),
                          ),

                          const SizedBox(height: 16),
                        ],

                        const SizedBox(height: 10),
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

/// ===============================================================
/// Support Tile Data
/// ===============================================================

class _SupportTileData {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SupportTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
}

/// ===============================================================
/// Animated Back Button
/// ===============================================================

class _AnimatedBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedBackButton({
    required this.onTap,
  });

  @override
  State<_AnimatedBackButton> createState() =>
      _AnimatedBackButtonState();
}

class _AnimatedBackButtonState
    extends State<_AnimatedBackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final c = _SupportColors.of(context);

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _pressed = true;
        });
      },
      onTapCancel: () {
        setState(() {
          _pressed = false;
        });
      },
      onTapUp: (_) {
        setState(() {
          _pressed = false;
        });
      },
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: c.backArrowBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: c.backArrowBorder,
            ),
            boxShadow: c.isDark
                ? null
                : [
              BoxShadow(
                color: Colors.black.withOpacity(.035),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: c.textPrimary,
            size: 18,
          ),
        ),
      ),
    );
  }
}

/// ===============================================================
/// Floating Background Circle
/// ===============================================================

class _FloatingCircle extends StatefulWidget {
  final double size;
  final double opacity;
  final double travel;
  final Duration duration;

  const _FloatingCircle({
    required this.size,
    required this.opacity,
    required this.travel,
    required this.duration,
  });

  @override
  State<_FloatingCircle> createState() =>
      _FloatingCircleState();
}

class _FloatingCircleState
    extends State<_FloatingCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offset;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    _offset = Tween<double>(
      begin: -widget.travel,
      end: widget.travel,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offset,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            0,
            _offset.value,
          ),
          child: child,
        );
      },
      child: Container(
        height: widget.size,
        width: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: CustomerSupportScreen.primary
              .withOpacity(widget.opacity),
        ),
      ),
    );
  }
}

/// ===============================================================
/// Staggered Entrance
/// ===============================================================

class _StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;

  const _StaggeredEntrance({
    required this.index,
    required this.child,
  });

  @override
  State<_StaggeredEntrance> createState() =>
      _StaggeredEntranceState();
}

class _StaggeredEntranceState
    extends State<_StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    final delay = Duration(
      milliseconds: 350 + widget.index * 140,
    );

    Future.delayed(delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// ===============================================================
/// Support Tile
/// ===============================================================

class _SupportTile extends StatefulWidget {
  final _SupportTileData data;
  final VoidCallback onTap;

  const _SupportTile({
    required this.data,
    required this.onTap,
  });

  @override
  State<_SupportTile> createState() =>
      _SupportTileState();
}

class _SupportTileState
    extends State<_SupportTile>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  late final AnimationController _arrowController;
  late final Animation<double> _arrowOffset;

  @override
  void initState() {
    super.initState();

    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _arrowOffset = Tween<double>(
      begin: 0,
      end: 4,
    ).animate(
      CurvedAnimation(
        parent: _arrowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _arrowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _SupportColors.of(context);

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _pressed = true;
        });
      },
      onTapCancel: () {
        setState(() {
          _pressed = false;
        });
      },
      onTapUp: (_) {
        setState(() {
          _pressed = false;
        });
      },
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: c.cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: c.cardBorder,
            ),
            boxShadow: c.isDark
                ? null
                : [
              BoxShadow(
                color: Colors.black.withOpacity(.055),
                blurRadius: 18,
                spreadRadius: 0,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              splashColor:
              CustomerSupportScreen.primary.withOpacity(.08),
              highlightColor:
              CustomerSupportScreen.primary.withOpacity(.04),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    /// =================================================
                    /// Icon
                    /// =================================================

                    TweenAnimationBuilder<double>(
                      tween: Tween(
                        begin: 0.0,
                        end: 1.0,
                      ),
                      duration:
                      const Duration(milliseconds: 500),
                      curve: Curves.elasticOut,
                      builder: (
                          context,
                          scale,
                          child,
                          ) {
                        return Transform.scale(
                          scale: scale,
                          child: child,
                        );
                      },
                      child: Container(
                        height: 58,
                        width: 58,
                        decoration: BoxDecoration(
                          color: c.iconBg,
                          borderRadius:
                          BorderRadius.circular(17),
                        ),
                        child: Icon(
                          widget.data.icon,
                          color: CustomerSupportScreen.primary,
                          size: 27,
                        ),
                      ),
                    ),

                    const SizedBox(width: 18),

                    /// =================================================
                    /// Text
                    /// =================================================

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.data.title,
                            style: TextStyle(
                              color: c.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            widget.data.subtitle,
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 10),

                    /// =================================================
                    /// Arrow
                    /// =================================================

                    AnimatedBuilder(
                      animation: _arrowOffset,
                      builder: (
                          context,
                          child,
                          ) {
                        return Transform.translate(
                          offset: Offset(
                            _arrowOffset.value,
                            0,
                          ),
                          child: child,
                        );
                      },
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: c.textLight,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
