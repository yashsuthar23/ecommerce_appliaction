import 'dart:math';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

import '../Controller/login_controller.dart';
import '../Controller/profile_controller.dart';

import 'address_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'notification_screen.dart';
import 'order_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_privacy_screen.dart';
import 'wishlist_screen.dart';

const String _kPlayStoreUrl =
    "https://play.google.com/store/apps/details?id=com.sparks.ecommerce";

const Transition _kNavTransition = Transition.rightToLeftWithFade;
const Duration _kNavDuration = Duration(milliseconds: 350);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final ProfileController controller = Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(ProfileController(), permanent: true);

  static const Color primary = Color(0xFF18C7B8);

  late final AnimationController _animController;

  bool _hasStartedEntrance = false;

  final GlobalKey<_BounceIconState> _shareIconKey =
      GlobalKey<_BounceIconState>();

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _maybeStartEntrance() {
    if (_hasStartedEntrance) return;

    _hasStartedEntrance = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animController.forward();
      }
    });
  }

  Widget _staggerIn(int index, Widget child, {bool withScale = false}) {
    final start = (0.25 + index * 0.07).clamp(0.0, 1.0);
    final end = (start + 0.45).clamp(0.0, 1.0);

    final curved = CurvedAnimation(
      parent: _animController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        Widget result = Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - curved.value)),
            child: child,
          ),
        );

        if (withScale) {
          final scale = 0.92 + (0.08 * curved.value);

          result = Transform.scale(scale: scale, child: result);
        }

        return result;
      },
    );
  }

  Future<void> _openRateUs() async {
    final Uri url = Uri.parse(_kPlayStoreUrl);

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        "Couldn't open store",
        "Please try again later.",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _shareApp() {
    _shareIconKey.currentState?.play();

    Share.share("Check out this app! Download now: $_kPlayStoreUrl");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF071E33), Color(0xFF0F4F56), Color(0xFF14766B)],
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
            }

            final user = controller.user.value;

            if (user == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      controller.errorMessage.value.isEmpty
                          ? "Profile not loaded"
                          : controller.errorMessage.value,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: primary),
                      onPressed: controller.fetchProfile,
                      child: const Text(
                        "Retry",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            }

            _maybeStartEntrance();

            final File? localPhoto = controller.selectedImage.value;

            final String? photoUrl = user.safePhoto.isNotEmpty
                ? user.safePhoto
                : null;
            final String? phone = (user.phone != null && user.phone!.isNotEmpty)
                ? user.phone
                : null;

            // ============================================================
            // MENU ITEMS
            // ============================================================

            final menuItems = <Widget>[
              // My Orders
              _menuTile(
                Icons.shopping_bag_outlined,
                "My Orders",
                () => Get.to(
                  () => OrderScreen(),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.bounce,
              ),

              // Wishlist
              _menuTile(
                Icons.favorite_border,
                "Wishlist",
                () => Get.to(
                  () => WishlistScreen(),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.heartbeat,
              ),

              // Address
              _menuTile(
                Icons.location_on_outlined,
                "View Address",
                () => Get.to(
                  () => const AddressScreen(),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.bounce,
              ),

              // Change Password
              _menuTile(
                Icons.lock_outline,
                "Change Password",
                () => Get.to(
                  () => const ChangePasswordScreen(),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.rotate,
              ),

              // Notifications
              _menuTile(
                Icons.notifications_none,
                "Notifications",
                () => Get.to(
                  () => const NotificationScreen(),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.shake,
              ),

              // Rate Us
              _menuTile(
                Icons.star_border_rounded,
                "Rate Us",
                _openRateUs,
                animation: MenuIconAnimation.pulseRotate,
              ),

              // Share App
              _menuTile(
                Icons.share_outlined,
                "Share App",
                _shareApp,
                iconOverride: _BounceIcon(
                  key: _shareIconKey,
                  icon: Icons.share_outlined,
                  color: primary,
                ),
              ),

              // Terms & Conditions
              _menuTile(
                Icons.description_outlined,
                "Terms & Conditions",
                () => Get.to(
                  () => TermsPrivacyScreen(title: "Terms & Conditions"),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.scale,
              ),

              // Privacy Policy
              _menuTile(
                Icons.privacy_tip_outlined,
                "Privacy Policy",
                () => Get.to(
                  () => PrivacyPolicyScreen(title: "Privacy Policy"),
                  transition: _kNavTransition,
                  duration: _kNavDuration,
                ),
                animation: MenuIconAnimation.scale,
              ),

              // Delete Account
              _menuTile(
                Icons.delete_forever_outlined,
                "Delete Account",
                _showDeleteAccountDialog,
                color: Colors.redAccent.shade100,
                animation: MenuIconAnimation.shake,
              ),

              // Logout
              _menuTile(
                Icons.logout,
                "Logout",
                _showLogoutDialog,
                color: Colors.redAccent,
                showArrow: false,
                animation: MenuIconAnimation.shake,
              ),
            ];

            return RefreshIndicator(
              color: primary,
              backgroundColor: const Color(0xFF173C4B),
              strokeWidth: 2.5,
              displacement: 44,
              onRefresh: controller.refreshProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // ======================================================
                    // APP BAR
                    // ======================================================
                    Row(
                      children: [
                        _PressScale(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Get.back(),
                          child: Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),

                        const Spacer(),

                        const Text(
                          "My Profile",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const Spacer(),

                        const SizedBox(width: 42),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ======================================================
                    // PROFILE CARD
                    // ======================================================
                    _staggerIn(
                      0,
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.12),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withOpacity(.15),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Avatar
                            _PulseGlow(
                              color: primary,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0.6, end: 1.0),
                                duration: const Duration(milliseconds: 700),
                                curve: Curves.easeOutBack,
                                builder: (context, scale, child) {
                                  return Transform.scale(
                                    scale: scale,
                                    child: child,
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: primary,
                                      width: 3,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: SizedBox(
                                      width: 100,
                                      height: 100,
                                      child: localPhoto != null
                                          ? Image.file(
                                        localPhoto,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                      )
                                          : photoUrl != null
                                          ? Image.network(
                                        photoUrl,
                                        width: 100,
                                        height: 100,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            color: Colors.white,
                                            child: const Icon(
                                              Icons.person,
                                              size: 50,
                                              color: primary,
                                            ),
                                          );
                                        },
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;

                                          return Container(
                                            color: Colors.white,
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: primary,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                          : Container(
                                        color: Colors.white,
                                        child: const Icon(
                                          Icons.person,
                                          size: 50,
                                          color: primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Name
                            Text(
                              user.fullName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // Email
                            Text(
                              user.email,
                              style: TextStyle(
                                color: Colors.white.withOpacity(.75),
                                fontSize: 14,
                              ),
                            ),

                            // Phone
                            if (phone != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                phone,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(.6),
                                  fontSize: 13,
                                ),
                              ),
                            ],

                            const SizedBox(height: 14),

                            // Edit Profile
                            _PressScale(
                              borderRadius: BorderRadius.circular(30),
                              onTap: () => Get.to(
                                () => EditProfileScreen(),
                                transition: _kNavTransition,
                                duration: _kNavDuration,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: primary.withOpacity(.18),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: primary.withOpacity(.6),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: const [
                                    Icon(
                                      Icons.person_outline,
                                      color: primary,
                                      size: 16,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      "Edit Profile",
                                      style: TextStyle(
                                        color: primary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      withScale: true,
                    ),

                    const SizedBox(height: 24),

                    // ======================================================
                    // MENU
                    // ======================================================
                    for (int i = 0; i < menuItems.length; i++)
                      _staggerIn(i + 1, menuItems[i]),

                    const SizedBox(height: 16),

                    // Version
                    _staggerIn(
                      menuItems.length + 1,
                      Text(
                        "Version 1.0.0",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // ==============================================================
  // MENU TILE
  // ==============================================================

  Widget _menuTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color color = Colors.white,
    bool showArrow = true,
    Widget? iconOverride,
    MenuIconAnimation animation = MenuIconAnimation.scale,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: _PressScale(
        borderRadius: BorderRadius.circular(18),
        scaleAmount: 0.97,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color == Colors.white
                      ? primary.withOpacity(.15)
                      : color.withOpacity(.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    iconOverride ??
                    _AnimatedMenuIcon(
                      icon: icon,
                      color: color == Colors.white ? primary : color,
                      animation: animation,
                    ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (showArrow) _FlowingArrow(color: color.withOpacity(.6)),
            ],
          ),
        ),
      ),
    );
  }

  // ==============================================================
  // LOGOUT
  // ==============================================================

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF173C4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const _ShakeOnAppear(
          child: Text("Logout", style: TextStyle(color: Colors.white)),
        ),
        content: const Text(
          "Are you sure you want to logout?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Get.back();
              await _performLogout();
            },
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // DELETE ACCOUNT
  // ==============================================================

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF173C4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const _ShakeOnAppear(
          child: Text(
            "Delete Account",
            style: TextStyle(color: Colors.redAccent),
          ),
        ),
        content: const Text(
          "This action is permanent and cannot be undone. Are you sure?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Get.back();
              await _performLogout();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ==============================================================
  // LOGOUT ACTION
  // ==============================================================

  Future<void> _performLogout() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.clear();

      if (Get.isRegistered<LoginController>()) {
        Get.delete<LoginController>(force: true);
      }

      if (Get.isRegistered<ProfileController>()) {
        Get.delete<ProfileController>(force: true);
      }

      Get.offAll(() => const LoginPage(isLogin: true));
    } catch (e) {
      Get.offAll(() => const LoginPage(isLogin: true));
    }
  }
}

// ============================================================================
// MENU ICON ANIMATION TYPES
// ============================================================================

enum MenuIconAnimation { scale, heartbeat, bounce, rotate, shake, pulseRotate }

// ============================================================================
// PROFESSIONAL MENU ICON ANIMATION
// ============================================================================

class _AnimatedMenuIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final MenuIconAnimation animation;

  const _AnimatedMenuIcon({
    required this.icon,
    required this.color,
    required this.animation,
  });

  @override
  State<_AnimatedMenuIcon> createState() => _AnimatedMenuIconState();
}

class _AnimatedMenuIconState extends State<_AnimatedMenuIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimation(Widget child) {
    switch (widget.animation) {
      // Normal icons
      case MenuIconAnimation.scale:
        return Transform.scale(
          scale: 1.0 + (_controller.value * 0.05),
          child: child,
        );

      // Wishlist
      case MenuIconAnimation.heartbeat:
        final value = Curves.easeInOut.transform(_controller.value);

        return Transform.scale(scale: 1.0 + (value * 0.10), child: child);

      // Orders / Address
      case MenuIconAnimation.bounce:
        final value = Curves.easeInOut.transform(_controller.value);

        return Transform.translate(
          offset: Offset(0, -value * 2.5),
          child: child,
        );

      // Password
      case MenuIconAnimation.rotate:
        return Transform.rotate(
          angle: (_controller.value - 0.5) * 0.08,
          child: child,
        );

      // Notification / Delete / Logout
      case MenuIconAnimation.shake:
        final value = sin(_controller.value * pi * 2);

        return Transform.translate(offset: Offset(value * 2, 0), child: child);

      // Rate Us
      case MenuIconAnimation.pulseRotate:
        final value = Curves.easeInOut.transform(_controller.value);

        return Transform.rotate(
          angle: (_controller.value - 0.5) * 0.12,
          child: Transform.scale(scale: 1.0 + value * 0.10, child: child),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return _buildAnimation(
          Icon(widget.icon, color: widget.color, size: 23),
        );
      },
    );
  }
}

// ============================================================================
// PRESS SCALE + RIPPLE
// ============================================================================

class _PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double scaleAmount;
  final BorderRadius? borderRadius;

  const _PressScale({
    required this.child,
    required this.onTap,
    this.scaleAmount = 0.95,
    this.borderRadius,
  });

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  double _scale = 1.0;

  void _setScale(double value) {
    if (mounted) {
      setState(() {
        _scale = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onTapDown: (_) => _setScale(widget.scaleAmount),
          onTapCancel: () => _setScale(1.0),
          onTapUp: (_) => _setScale(1.0),
          child: widget.child,
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE AVATAR GLOW
// ============================================================================

class _PulseGlow extends StatefulWidget {
  final Widget child;
  final Color color;

  const _PulseGlow({required this.child, required this.color});

  @override
  State<_PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<_PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;

        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.25 + t * 0.25),
                blurRadius: 6 + t * 12,
                spreadRadius: 1 + t * 3,
              ),
            ],
          ),
          child: child,
        );
      },
    );
  }
}

// ============================================================================
// SHARE APP BOUNCE
// ============================================================================

class _BounceIcon extends StatefulWidget {
  final IconData icon;
  final Color color;

  const _BounceIcon({super.key, required this.icon, required this.color});

  @override
  State<_BounceIcon> createState() => _BounceIconState();
}

class _BounceIconState extends State<_BounceIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  late final Animation<double> _bounce = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.30,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 45,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.30,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.elasticOut)),
      weight: 55,
    ),
  ]).animate(_controller);

  void play() {
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounce,
      builder: (context, _) {
        return Transform.scale(
          scale: _bounce.value,
          child: Icon(widget.icon, color: widget.color),
        );
      },
    );
  }
}

// ============================================================================
// DIALOG SHAKE
// ============================================================================

class _ShakeOnAppear extends StatefulWidget {
  final Widget child;

  const _ShakeOnAppear({required this.child});

  @override
  State<_ShakeOnAppear> createState() => _ShakeOnAppearState();
}

class _ShakeOnAppearState extends State<_ShakeOnAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;

        final offset = sin(t * pi * 4) * 8 * (1 - t);

        return Transform.translate(offset: Offset(offset, 0), child: child);
      },
    );
  }
}

// ============================================================================
// FLOWING ARROW
// ============================================================================

class _FlowingArrow extends StatefulWidget {
  final Color color;

  const _FlowingArrow({required this.color});

  @override
  State<_FlowingArrow> createState() => _FlowingArrowState();
}

class _FlowingArrowState extends State<_FlowingArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 24,
      height: 20,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;

          final opacity = t < 0.5 ? (t * 2) : (2 - t * 2);

          return Transform.translate(
            offset: Offset(t * 8, 0),
            child: Opacity(
              opacity: opacity.clamp(0.15, 1.0),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                color: widget.color,
                size: 16,
              ),
            ),
          );
        },
      ),
    );
  }
}
