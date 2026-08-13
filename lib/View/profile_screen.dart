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

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  // 🟢 Reuse the existing singleton if login/register already created and
  // populated it — calling Get.put() again here would replace that
  // instance with a fresh, unfetched one and show stale/empty data.
  final ProfileController controller = Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(ProfileController(), permanent: true);

  static const Color primary = Color(0xFF18C7B8);

  late final AnimationController _animController;
  bool _hasStartedEntrance = false;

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

  /// 🟢 Starts the entrance animation once (guarded), the first time the
  /// profile has actually loaded — avoids re-triggering on every Obx
  /// rebuild (e.g. pull-to-refresh) since forward() would just replay it.
  void _maybeStartEntrance() {
    if (_hasStartedEntrance) return;
    _hasStartedEntrance = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _animController.forward();
    });
  }

  /// Wraps [child] in a fade + upward-slide animation whose start time is
  /// staggered by [index], so list items cascade in one after another
  /// instead of all appearing at once.
  Widget _staggerIn(int index, Widget child) {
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
        return Opacity(
          opacity: curved.value,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - curved.value)),
            child: child,
          ),
        );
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

            // 🟢 Profile is loaded — safe to kick off the entrance animation.
            _maybeStartEntrance();

            // 🟢 Cache-busted URL so a freshly uploaded photo always shows,
            // even if the backend reuses the same filename.
            final String? photoUrl = user.safePhoto.isNotEmpty
                ? "${user.safePhoto}${user.safePhoto.contains('?') ? '&' : '?'}v=${controller.photoVersion.value}"
                : null;

            // 🆕 Phone number, shown only if present — adjust the field
            // name below if your User model uses something else
            // (e.g. user.mobile / user.phoneNumber).
            final String? phone = (user.phone != null && user.phone!.isNotEmpty)
                ? user.phone
                : null;

            // Menu items defined as data so they can be stagger-animated
            // uniformly by index, instead of calling _menuTile ad hoc.
            final menuItems = <Widget>[
              _menuTile(
                Icons.shopping_bag_outlined,
                "My Orders",
                () => Get.to(() => OrderScreen()),
              ),
              _menuTile(
                Icons.favorite_border,
                "Wishlist",
                () => Get.to(() => WishlistScreen()),
              ),
              _menuTile(
                Icons.location_on_outlined,
                "View Address",
                () => Get.to(() => const AddressScreen()),
              ),
              _menuTile(
                Icons.lock_outline,
                "Change Password",
                () => Get.to(() => const ChangePasswordScreen()),
              ),
              _menuTile(
                Icons.notifications_none,
                "Notifications",
                () => Get.to(() => const NotificationScreen()),
              ),
              // 🆕 Rate Us
              _menuTile(Icons.star_border_rounded, "Rate Us", _openRateUs),
              // 🆕 Share App
              _menuTile(Icons.share_outlined, "Share App", _shareApp),
              _menuTile(
                Icons.description_outlined,
                "Terms & Conditions",
                () => Get.to(
                  () => TermsPrivacyScreen(title: "Terms & Conditions"),
                ),
              ),
              _menuTile(
                Icons.privacy_tip_outlined,
                "Privacy Policy",
                () =>
                    Get.to(() => PrivacyPolicyScreen(title: "Privacy Policy")),
              ),
              _menuTile(
                Icons.delete_forever_outlined,
                "Delete Account",
                _showDeleteAccountDialog,
                color: Colors.redAccent.shade100,
              ),
              _menuTile(
                Icons.logout,
                "Logout",
                _showLogoutDialog,
                color: Colors.redAccent,
                showArrow: false,
              ),
            ];

            return RefreshIndicator(
              color: primary,
              onRefresh: controller.refreshProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    /// APP BAR
                    Row(
                      children: [
                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            onPressed: () => Get.back(),
                            icon: const Icon(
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

                    /// PROFILE CARD — fades + slides down, avatar scales in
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
                            TweenAnimationBuilder<double>(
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
                                  border: Border.all(color: primary, width: 3),
                                ),
                                child: ClipOval(
                                  child: SizedBox(
                                    width: 100,
                                    height: 100,
                                    child: photoUrl != null
                                        ? Image.network(
                                            photoUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) =>
                                                    Container(
                                                      color: Colors.white,
                                                      child: const Icon(
                                                        Icons.person,
                                                        size: 50,
                                                        color: primary,
                                                      ),
                                                    ),
                                            loadingBuilder:
                                                (
                                                  context,
                                                  child,
                                                  loadingProgress,
                                                ) {
                                                  if (loadingProgress == null) {
                                                    return child;
                                                  }
                                                  return Container(
                                                    color: Colors.white,
                                                    child: const Center(
                                                      child:
                                                          CircularProgressIndicator(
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

                            const SizedBox(height: 14),

                            // Display User Name Dynamic & Safe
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

                            Text(
                              user.email,
                              style: TextStyle(
                                color: Colors.white.withOpacity(.75),
                                fontSize: 14,
                              ),
                            ),

                            // 🆕 Phone number (only if present on the model)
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

                            InkWell(
                              borderRadius: BorderRadius.circular(30),
                              onTap: () => Get.to(() => EditProfileScreen()),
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
                    ),

                    const SizedBox(height: 24),

                    /// MENU TILES — each one staggers in after the card,
                    /// index 1..n so they cascade in list order.
                    for (int i = 0; i < menuItems.length; i++)
                      _staggerIn(i + 1, menuItems[i]),

                    const SizedBox(height: 16),

                    Text(
                      "Version 1.0.0",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 12,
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

  Widget _menuTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color color = Colors.white,
    bool showArrow = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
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
                decoration: BoxDecoration(
                  color: color == Colors.white
                      ? primary.withOpacity(.15)
                      : color.withOpacity(.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color),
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

  void _showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF173C4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Logout", style: TextStyle(color: Colors.white)),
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

  void _showDeleteAccountDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF173C4B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Delete Account",
          style: TextStyle(color: Colors.redAccent),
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

/// A single arrow that continuously nudges right and fades, looping —
/// a subtle "proceed" cue placed at the end of a menu tile. Self-contained
/// (owns its own AnimationController) so it can drop into any tile/button.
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
