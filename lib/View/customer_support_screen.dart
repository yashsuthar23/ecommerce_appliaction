import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shared, animated snackbar (slide + a little bounce) used for every
/// success/error/info toast on this screen instead of the default GetX one.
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
        (isError ? Colors.red.shade600 : CustomerSupportScreen.secondaryBg),
    colorText: Colors.white,
    icon: Icon(
      isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
      color: Colors.white,
    ),
    duration: Duration(seconds: isError ? 2 : 2),
    forwardAnimationCurve: Curves.elasticOut,
    reverseAnimationCurve: Curves.easeInBack,
    animationDuration: const Duration(milliseconds: 550),
  );
}

class CustomerSupportScreen extends StatefulWidget {
  const CustomerSupportScreen({super.key});

  static const Color primary = Color(0xFF1CC7B8);
  static const Color darkBg = Color(0xFF071B2F);
  static const Color secondaryBg = Color(0xFF0F7A72);

  /// Update these with your actual support contact details
  static const String supportPhone = "+919876543210";
  static const String supportEmail = "support@yourapp.com";

  @override
  State<CustomerSupportScreen> createState() => _CustomerSupportScreenState();
}

class _CustomerSupportScreenState extends State<CustomerSupportScreen>
    with TickerProviderStateMixin {
  static const Color primary = CustomerSupportScreen.primary;
  static const Color secondaryBg = CustomerSupportScreen.secondaryBg;

  // ---- Intro sequence: header, title, subtitle ----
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
      icon: Icons.chat_bubble_outline,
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

    // Header → Fade + Slide Down
    _headerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
    ));

    // Title → Fade + Slide Up
    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 0.65, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 0.65, curve: Curves.easeOutCubic),
    ));

    // Subtitle → Delayed Fade (comes in after the title)
    _subtitleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  Future<void> _callSupport() async {
    final uri = Uri(scheme: 'tel', path: CustomerSupportScreen.supportPhone);
    try {
      final launched = await launchUrl(uri);
      if (launched) {
        _showSupportSnackbar("Success", "Opening dialer…");
      } else {
        _showSupportSnackbar("Error", "Could not open dialer", isError: true);
      }
    } catch (e) {
      debugPrint("CALL LAUNCH ERROR: $e");
      _showSupportSnackbar("Error", "Could not open dialer", isError: true);
    }
  }

  Future<void> _emailSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: CustomerSupportScreen.supportEmail,
      query: 'subject=Support Request',
    );
    try {
      final launched = await launchUrl(uri);
      if (launched) {
        _showSupportSnackbar("Success", "Opening email app…");
      } else {
        _showSupportSnackbar("Error", "Could not open email app", isError: true);
      }
    } catch (e) {
      debugPrint("EMAIL LAUNCH ERROR: $e");
      _showSupportSnackbar("Error", "Could not open email app", isError: true);
    }
  }

  void _openLiveChat() {
    _showSupportSnackbar(
      "Live Chat",
      "Live chat is coming soon. Please use Call or Email for now.",
      backgroundColor: secondaryBg,
    );
  }

  @override
  Widget build(BuildContext context) {
    final actions = [_callSupport, _emailSupport, _openLiveChat];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              CustomerSupportScreen.darkBg,
              CustomerSupportScreen.secondaryBg,
              Color(0xFF15746D),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// Background Circles → slow floating animation
              const Positioned(
                top: -120,
                right: -80,
                child: _FloatingCircle(
                  size: 250,
                  opacity: .05,
                  travel: 16,
                  duration: Duration(milliseconds: 4600),
                ),
              ),
              const Positioned(
                bottom: -100,
                left: -70,
                child: _FloatingCircle(
                  size: 220,
                  opacity: .04,
                  travel: 14,
                  duration: Duration(milliseconds: 5200),
                ),
              ),

              Column(
                children: [
                  /// Custom AppBar — Fade + Slide Down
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
                              onTap: () => Navigator.pop(context),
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

                        // Title → Fade + Slide Up
                        FadeTransition(
                          opacity: _titleFade,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: const Text(
                              "How can we help you?",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Subtitle → Delayed Fade
                        FadeTransition(
                          opacity: _subtitleFade,
                          child: Text(
                            "Our support team is here to assist you.",
                            style: TextStyle(
                              color: Colors.white.withOpacity(.75),
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),

                        // Support Tiles → Staggered Fade + Slide Up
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

/// ============================= Back button =====================================

class _AnimatedBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedBackButton({required this.onTap});

  @override
  State<_AnimatedBackButton> createState() => _AnimatedBackButtonState();
}

class _AnimatedBackButtonState extends State<_AnimatedBackButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      // Back button → Press Scale
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(.15)),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}

/// ============================= Floating background circle =====================================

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
  State<_FloatingCircle> createState() => _FloatingCircleState();
}

class _FloatingCircleState extends State<_FloatingCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
    _offset = Tween<double>(begin: -widget.travel, end: widget.travel).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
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
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _offset.value),
        child: child,
      ),
      child: Container(
        height: widget.size,
        width: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(widget.opacity),
        ),
      ),
    );
  }
}

/// ============================= Staggered list entrance =====================================

class _StaggeredEntrance extends StatefulWidget {
  final int index;
  final Widget child;

  const _StaggeredEntrance({required this.index, required this.child});

  @override
  State<_StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<_StaggeredEntrance>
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
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Call → Email → Live Chat, one after another.
    final delay = Duration(milliseconds: 350 + widget.index * 140);
    Future.delayed(delay, () {
      if (mounted) _controller.forward();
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
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// ============================= Support tile =====================================

class _SupportTile extends StatefulWidget {
  final _SupportTileData data;
  final VoidCallback onTap;

  const _SupportTile({required this.data, required this.onTap});

  @override
  State<_SupportTile> createState() => _SupportTileState();
}

class _SupportTileState extends State<_SupportTile>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  // Arrow → subtle continuous slide/pulse
  late final AnimationController _arrowController;
  late final Animation<double> _arrowOffset;

  static const Color primary = CustomerSupportScreen.primary;

  @override
  void initState() {
    super.initState();
    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _arrowOffset = Tween<double>(begin: 0, end: 4).animate(
      CurvedAnimation(parent: _arrowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _arrowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      // Tile Tap → Scale
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(.08)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    // Icon → Scale/Bounce pop-in
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.elasticOut,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: primary.withOpacity(.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(widget.data.icon, color: primary),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.data.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.data.subtitle,
                            style: TextStyle(
                              color: Colors.white.withOpacity(.70),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedBuilder(
                      animation: _arrowOffset,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(_arrowOffset.value, 0),
                        child: child,
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: Colors.white.withOpacity(.5),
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