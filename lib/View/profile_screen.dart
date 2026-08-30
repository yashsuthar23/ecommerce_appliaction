import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Controller/profile_controller.dart';
import '../Controller/theme_controller.dart';

import 'address_screen.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'order_screen.dart';
import 'privacy_policy_screen.dart';
import 'settings_screen.dart';
import 'terms_privacy_screen.dart';
import 'wishlist_screen.dart';

// =============================================================================
// CONSTANTS
// =============================================================================

const String _kPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=com.sparks.ecommerce';

const Transition _kNavTransition = Transition.rightToLeftWithFade;

const Duration _kNavDuration = Duration(milliseconds: 350);

// =============================================================================
// PROFILE SCREEN
// =============================================================================

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// =============================================================================
// PROFILE SCREEN STATE
// =============================================================================

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  // ---------------------------------------------------------------------------
  // CONTROLLER
  // ---------------------------------------------------------------------------

  final ProfileController controller =
  Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(
    ProfileController(),
    permanent: true,
  );

  // ---------------------------------------------------------------------------
  // ANIMATION
  // ---------------------------------------------------------------------------

  late final AnimationController _animController;

  bool _hasStartedEntrance = false;

  final GlobalKey<_BounceIconState> _shareIconKey =
  GlobalKey<_BounceIconState>();

  // ---------------------------------------------------------------------------
  // THEME
  // ---------------------------------------------------------------------------

  static Color get primary =>
      ThemeController.to.accentColor.value;

  bool _isDark = true;

  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white38;

  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white.withOpacity(.15);
  Color _tileBg = Colors.white.withOpacity(.08);

  Color _avatarPlaceholderBg = Colors.white;

  List<Color> _bgGradient = const [
    Color(0xFF071E33),
    Color(0xFF0F4F56),
    Color(0xFF14766B),
  ];

  // ---------------------------------------------------------------------------
  // LIFECYCLE
  // ---------------------------------------------------------------------------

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

  // ---------------------------------------------------------------------------
  // THEME COLORS
  // ---------------------------------------------------------------------------

  void _refreshThemeColors(BuildContext context) {
    _isDark =
        Theme.of(context).brightness == Brightness.dark;

    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white38;

      _cardBg = Colors.white.withOpacity(.12);
      _cardBorder = Colors.white.withOpacity(.15);
      _tileBg = Colors.white.withOpacity(.08);

      _avatarPlaceholderBg = Colors.white;

      _bgGradient = const [
        Color(0xFF071E33),
        Color(0xFF0F4F56),
        Color(0xFF14766B),
      ];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF7C9599);

      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _tileBg = Colors.white;

      _avatarPlaceholderBg = const Color(0xFFEAF6F4);

      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  // ---------------------------------------------------------------------------
  // ENTRANCE ANIMATION
  // ---------------------------------------------------------------------------

  void _maybeStartEntrance() {
    if (_hasStartedEntrance) return;

    _hasStartedEntrance = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animController.forward();
      }
    });
  }

  Widget _staggerIn(
      int index,
      Widget child, {
        bool withScale = false,
      }) {
    final start =
    (0.25 + index * 0.07).clamp(0.0, 1.0);

    final end =
    (start + 0.45).clamp(0.0, 1.0);

    final curved = CurvedAnimation(
      parent: _animController,
      curve: Interval(
        start,
        end,
        curve: Curves.easeOutCubic,
      ),
    );

    return AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) {
        Widget result = Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(
              0,
              24 * (1 - curved.value),
            ),
            child: child,
          ),
        );

        if (withScale) {
          final scale =
              0.92 + (0.08 * curved.value);

          result = Transform.scale(
            scale: scale,
            child: result,
          );
        }

        return result;
      },
    );
  }

  // ---------------------------------------------------------------------------
  // APP ACTIONS
  // ---------------------------------------------------------------------------

  Future<void> _openRateUs() async {
    final Uri url = Uri.parse(_kPlayStoreUrl);

    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    } else {
      Get.snackbar(
        "Couldn't open store",
        'Please try again later.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _shareApp() {
    _shareIconKey.currentState?.play();

    Share.share(
      'Check out this app! Download now: $_kPlayStoreUrl',
    );
  }

  // ---------------------------------------------------------------------------
  // NAVIGATION
  // ---------------------------------------------------------------------------

  void _openAddress() {
    Get.to(
          () => const AddressScreen(),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openChangePassword() {
    Get.to(
          () => const ChangePasswordScreen(),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openEditProfile() {
    Get.to(
          () => EditProfileScreen(),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openOrders() {
    Get.to(
          () => OrderScreen(),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openPrivacyPolicy() {
    Get.to(
          () => PrivacyPolicyScreen(
        title: 'privacy_policy'.tr,
      ),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openSettings() {
    Get.to(
          () => const SettingsScreen(),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openTerms() {
    Get.to(
          () => TermsPrivacyScreen(
        title: 'terms_conditions'.tr,
      ),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  void _openWishlist() {
    Get.to(
          () => WishlistScreen(),
      transition: _kNavTransition,
      duration: _kNavDuration,
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    _refreshThemeColors(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            // -----------------------------------------------------------------
            // LOADING
            // -----------------------------------------------------------------

            if (controller.isLoading.value) {
              return Center(
                child: CircularProgressIndicator(
                  color: primary,
                ),
              );
            }

            // -----------------------------------------------------------------
            // USER ERROR
            // -----------------------------------------------------------------

            final user = controller.user.value;

            if (user == null) {
              return Center(
                child: Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Text(
                      controller
                          .errorMessage
                          .value
                          .isEmpty
                          ? 'Profile not loaded'
                          : controller
                          .errorMessage
                          .value,
                      style: TextStyle(
                        color: _onBgMuted,
                      ),
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      style:
                      ElevatedButton.styleFrom(
                        backgroundColor: primary,
                      ),
                      onPressed:
                      controller.fetchProfile,
                      child: const Text(
                        'Retry',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            _maybeStartEntrance();

            // -----------------------------------------------------------------
            // USER DATA
            // -----------------------------------------------------------------

            final File? localPhoto =
                controller.selectedImage.value;

            final String? photoUrl =
            user.safePhoto.isNotEmpty
                ? user.safePhoto
                : null;

            final String? phone =
            user.phone != null &&
                user.phone!.isNotEmpty
                ? user.phone
                : null;

            // -----------------------------------------------------------------
            // MENU ITEMS
            // -----------------------------------------------------------------

            final menuItems = <Widget>[

              // View Address
              _menuTile(
                Icons.location_on_outlined,
                ' ${'view_address'.tr}',
                _openAddress,
                animation: MenuIconAnimation.bounce,
              ),

              // Change Password
              _menuTile(
                Icons.lock_outline,
                'change_password'.tr,
                _openChangePassword,
                animation: MenuIconAnimation.rotate,
              ),

              // My Orders
              _menuTile(
                Icons.shopping_bag_outlined,
                'my_orders'.tr,
                _openOrders,
                animation: MenuIconAnimation.bounce,
              ),

              // Privacy Policy
              _menuTile(
                Icons.privacy_tip_outlined,
                'privacy_policy'.tr,
                _openPrivacyPolicy,
                animation: MenuIconAnimation.scale,
              ),

              // Rate Us
              _menuTile(
                Icons.star_border_rounded,
                'rate_us'.tr,
                _openRateUs,
                animation: MenuIconAnimation.pulseRotate,
              ),

              // Settings
              _menuTile(
                Icons.settings_outlined,
                'settings'.tr,
                _openSettings,
                animation: MenuIconAnimation.rotate,
              ),

              // Share App
              _menuTile(
                Icons.share_outlined,
                'share_app'.tr,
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
                'terms_conditions'.tr,
                _openTerms,
                animation: MenuIconAnimation.scale,
              ),



              // Wishlist
              _menuTile(
                Icons.favorite_border,
                'wishlist'.tr,
                _openWishlist,
                animation: MenuIconAnimation.heartbeat,
              ),
            ];

            // -----------------------------------------------------------------
            // MAIN CONTENT
            // -----------------------------------------------------------------

            return RefreshIndicator(
              color: primary,
              backgroundColor: _isDark
                  ? const Color(0xFF173C4B)
                  : Colors.white,
              strokeWidth: 2.5,
              displacement: 44,
              onRefresh:
              controller.refreshProfile,
              child: SingleChildScrollView(
                physics:
                const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // ---------------------------------------------------------
                    // APP BAR
                    // ---------------------------------------------------------

                    Row(
                      children: [
                        _PressScale(
                          borderRadius:
                          BorderRadius.circular(12),
                          onTap: Get.back,
                          child: Container(
                            height: 42,
                            width: 42,
                            decoration:
                            BoxDecoration(
                              color: _cardBg,
                              borderRadius:
                              BorderRadius.circular(
                                12,
                              ),
                            ),
                            child: Icon(
                              Icons
                                  .arrow_back_ios_new,
                              color: _onBg,
                              size: 18,
                            ),
                          ),
                        ),

                        const Spacer(),

                        Text(
                          'my_profile'.tr,
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 24,
                            fontWeight:
                            FontWeight.w700,
                          ),
                        ),

                        const Spacer(),

                        const SizedBox(width: 42),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ---------------------------------------------------------
                    // PROFILE CARD
                    // ---------------------------------------------------------

                    _staggerIn(
                      0,
                      Container(
                        width: double.infinity,
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          color: _cardBg,
                          borderRadius:
                          BorderRadius.circular(28),
                          border: Border.all(
                            color: _cardBorder,
                          ),
                          boxShadow: _isDark
                              ? null
                              : [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(.05),
                              blurRadius: 16,
                              offset:
                              const Offset(
                                0,
                                6,
                              ),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // -------------------------------------------------
                            // AVATAR
                            // -------------------------------------------------

                            _PulseGlow(
                              color: primary,
                              child:
                              TweenAnimationBuilder<
                                  double>(
                                tween: Tween(
                                  begin: 0.6,
                                  end: 1.0,
                                ),
                                duration:
                                const Duration(
                                  milliseconds: 700,
                                ),
                                curve:
                                Curves.easeOutBack,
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
                                  decoration:
                                  BoxDecoration(
                                    shape:
                                    BoxShape.circle,
                                    border: Border.all(
                                      color: primary,
                                      width: 3,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: SizedBox(
                                      width: 100,
                                      height: 100,
                                      child:
                                      localPhoto !=
                                          null
                                          ? Image.file(
                                        localPhoto,
                                        fit: BoxFit
                                            .cover,
                                      )
                                          : photoUrl !=
                                          null
                                          ? Image
                                          .network(
                                        photoUrl,
                                        fit: BoxFit
                                            .cover,
                                        errorBuilder:
                                            (
                                            context,
                                            error,
                                            stackTrace,
                                            ) {
                                          return _avatarPlaceholder();
                                        },
                                        loadingBuilder:
                                            (
                                            context,
                                            child,
                                            loadingProgress,
                                            ) {
                                          if (loadingProgress ==
                                              null) {
                                            return child;
                                          }

                                          return Container(
                                            color:
                                            _avatarPlaceholderBg,
                                            child:
                                            Center(
                                              child:
                                              CircularProgressIndicator(
                                                color:
                                                primary,
                                                strokeWidth:
                                                2,
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                          : _avatarPlaceholder(),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // -------------------------------------------------
                            // NAME
                            // -------------------------------------------------

                            Text(
                              user.fullName,
                              textAlign:
                              TextAlign.center,
                              style: TextStyle(
                                color: _onBg,
                                fontSize: 22,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6),

                            // -------------------------------------------------
                            // EMAIL
                            // -------------------------------------------------

                            Text(
                              user.email,
                              style: TextStyle(
                                color: _onBgMuted,
                                fontSize: 14,
                              ),
                            ),

                            // -------------------------------------------------
                            // PHONE
                            // -------------------------------------------------

                            if (phone != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                phone,
                                style: TextStyle(
                                  color: _onBgFaint,
                                  fontSize: 13,
                                ),
                              ),
                            ],

                            const SizedBox(height: 14),

                            // -------------------------------------------------
                            // EDIT PROFILE
                            // -------------------------------------------------

                            _PressScale(
                              borderRadius:
                              BorderRadius.circular(
                                30,
                              ),
                              onTap:
                              _openEditProfile,
                              child: Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  horizontal: 18,
                                  vertical: 8,
                                ),
                                decoration:
                                BoxDecoration(
                                  color: primary
                                      .withOpacity(.18),
                                  borderRadius:
                                  BorderRadius.circular(
                                    30,
                                  ),
                                  border: Border.all(
                                    color: primary
                                        .withOpacity(.6),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize:
                                  MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons
                                          .person_outline,
                                      color: primary,
                                      size: 16,
                                    ),

                                    const SizedBox(
                                      width: 6,
                                    ),

                                    Text(
                                      'Edit Profile',
                                      style: TextStyle(
                                        color: primary,
                                        fontSize: 13,
                                        fontWeight:
                                        FontWeight
                                            .w600,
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

                    // ---------------------------------------------------------
                    // MENU
                    // ---------------------------------------------------------

                    for (
                    int i = 0;
                    i < menuItems.length;
                    i++
                    )
                      _staggerIn(
                        i + 1,
                        menuItems[i],
                      ),

                    const SizedBox(height: 16),

                    // ---------------------------------------------------------
                    // VERSION
                    // ---------------------------------------------------------

                    _staggerIn(
                      menuItems.length + 1,
                      Text(
                        'Version 1.0.0',
                        style: TextStyle(
                          color: _onBgFaint,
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

  // ---------------------------------------------------------------------------
  // AVATAR PLACEHOLDER
  // ---------------------------------------------------------------------------

  Widget _avatarPlaceholder() {
    return Container(
      color: _avatarPlaceholderBg,
      child: Icon(
        Icons.person,
        size: 50,
        color: primary,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MENU TILE
  // ---------------------------------------------------------------------------

  Widget _menuTile(
      IconData icon,
      String title,
      VoidCallback onTap, {
        Color? color,
        bool showArrow = true,
        Widget? iconOverride,
        MenuIconAnimation animation =
            MenuIconAnimation.scale,
      }) {
    final Color textColor =
        color ?? _onBg;

    final Color iconColor =
        color ?? primary;

    return Padding(
      padding: const EdgeInsets.only(
        bottom: 14,
      ),
      child: _PressScale(
        borderRadius:
        BorderRadius.circular(18),
        scaleAmount: 0.97,
        onTap: onTap,
        child: Container(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 16,
          ),
          decoration: BoxDecoration(
            color: _tileBg,
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: _cardBorder,
            ),
            boxShadow: _isDark
                ? null
                : [
              BoxShadow(
                color: Colors.black
                    .withOpacity(.04),
                blurRadius: 10,
                offset:
                const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment:
                Alignment.center,
                decoration: BoxDecoration(
                  color: iconColor
                      .withOpacity(.15),
                  borderRadius:
                  BorderRadius.circular(
                    14,
                  ),
                ),
                child:
                iconOverride ??
                    _AnimatedMenuIcon(
                      icon: icon,
                      color: iconColor,
                      animation: animation,
                    ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),

              if (showArrow)
                _FlowingArrow(
                  color:
                  textColor.withOpacity(.6),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// MENU ICON ANIMATION TYPES
// =============================================================================

enum MenuIconAnimation {
  scale,
  heartbeat,
  bounce,
  rotate,
  shake,
  pulseRotate,
}

// =============================================================================
// ANIMATED MENU ICON
// =============================================================================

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
  State<_AnimatedMenuIcon> createState() =>
      _AnimatedMenuIconState();
}

class _AnimatedMenuIconState
    extends State<_AnimatedMenuIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(
    vsync: this,
    duration:
    const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimation(Widget child) {
    switch (widget.animation) {
      case MenuIconAnimation.scale:
        return Transform.scale(
          scale:
          1.0 + (_controller.value * 0.05),
          child: child,
        );

      case MenuIconAnimation.heartbeat:
        final value =
        Curves.easeInOut.transform(
          _controller.value,
        );

        return Transform.scale(
          scale: 1.0 + (value * 0.10),
          child: child,
        );

      case MenuIconAnimation.bounce:
        final value =
        Curves.easeInOut.transform(
          _controller.value,
        );

        return Transform.translate(
          offset:
          Offset(0, -value * 2.5),
          child: child,
        );

      case MenuIconAnimation.rotate:
        final value =
        Curves.easeInOut.transform(
          _controller.value,
        );

        return Transform.rotate(
          angle: value * 0.35,
          child: child,
        );

      case MenuIconAnimation.shake:
        final value =
        sin(_controller.value * pi * 2);

        return Transform.translate(
          offset:
          Offset(value * 2, 0),
          child: child,
        );

      case MenuIconAnimation.pulseRotate:
        final value =
        Curves.easeInOut.transform(
          _controller.value,
        );

        return Transform.rotate(
          angle:
          (_controller.value - 0.5) * 0.12,
          child: Transform.scale(
            scale: 1.0 + value * 0.10,
            child: child,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return _buildAnimation(
          Icon(
            widget.icon,
            color: widget.color,
            size: 23,
          ),
        );
      },
    );
  }
}

// =============================================================================
// PRESS SCALE + RIPPLE
// =============================================================================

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
  State<_PressScale> createState() =>
      _PressScaleState();
}

class _PressScaleState
    extends State<_PressScale> {
  double _scale = 1.0;

  void _setScale(double value) {
    if (!mounted) return;

    setState(() {
      _scale = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _scale,
      duration:
      const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius:
        widget.borderRadius,
        child: InkWell(
          borderRadius:
          widget.borderRadius,
          onTap: widget.onTap,
          onTapDown: (_) =>
              _setScale(
                widget.scaleAmount,
              ),
          onTapCancel: () =>
              _setScale(1.0),
          onTapUp: (_) =>
              _setScale(1.0),
          child: widget.child,
        ),
      ),
    );
  }
}

// =============================================================================
// PROFILE AVATAR GLOW
// =============================================================================

class _PulseGlow extends StatefulWidget {
  final Widget child;
  final Color color;

  const _PulseGlow({
    required this.child,
    required this.color,
  });

  @override
  State<_PulseGlow> createState() =>
      _PulseGlowState();
}

class _PulseGlowState
    extends State<_PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(
    vsync: this,
    duration:
    const Duration(milliseconds: 1600),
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
                color: widget.color
                    .withOpacity(
                  0.25 + t * 0.25,
                ),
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

// =============================================================================
// SHARE APP BOUNCE
// =============================================================================

class _BounceIcon extends StatefulWidget {
  final IconData icon;
  final Color color;

  const _BounceIcon({
    super.key,
    required this.icon,
    required this.color,
  });

  @override
  State<_BounceIcon> createState() =>
      _BounceIconState();
}

class _BounceIconState
    extends State<_BounceIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(
    vsync: this,
    duration:
    const Duration(milliseconds: 420),
  );

  late final Animation<double> _bounce =
  TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.30,
      ).chain(
        CurveTween(
          curve: Curves.easeOut,
        ),
      ),
      weight: 45,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.30,
        end: 1.0,
      ).chain(
        CurveTween(
          curve: Curves.elasticOut,
        ),
      ),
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
      builder: (context, child) {
        return Transform.scale(
          scale: _bounce.value,
          child: Icon(
            widget.icon,
            color: widget.color,
          ),
        );
      },
    );
  }
}

// =============================================================================
// FLOWING ARROW
// =============================================================================

class _FlowingArrow extends StatefulWidget {
  final Color color;

  const _FlowingArrow({
    required this.color,
  });

  @override
  State<_FlowingArrow> createState() =>
      _FlowingArrowState();
}

class _FlowingArrowState
    extends State<_FlowingArrow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(
    vsync: this,
    duration:
    const Duration(milliseconds: 1200),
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
        builder: (context, child) {
          final t = _controller.value;

          final opacity =
          t < 0.5
              ? t * 2
              : 2 - t * 2;

          return Transform.translate(
            offset: Offset(t * 8, 0),
            child: Opacity(
              opacity:
              opacity.clamp(0.15, 1.0),
              child: Icon(
                Icons
                    .arrow_forward_ios_rounded,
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