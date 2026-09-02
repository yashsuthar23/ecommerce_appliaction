import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:emart/View/product_details_screen.dart';
import 'package:emart/View/profile_screen.dart';
import 'package:emart/View/search_screen.dart';
import 'package:emart/View/website_services_screen.dart';
import 'package:emart/View/wishlist_screen.dart';
import 'package:emart/View/women_clothes_screen.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Controller/flash_sale_controller.dart';
import '../Controller/notification_controller.dart';
import '../Model/product_model.dart';
import 'address_screen.dart';
import 'all_categories_screen.dart';
import 'all_pop_product.dart';
import 'all_products_screen.dart';
import 'beauty_screen.dart';
import 'cart_screen.dart';
import 'clothes_screen.dart';
import 'flash_sale_screen.dart';
import 'notification_screen.dart';
import 'offers_screen.dart';
import 'order_screen.dart';
import 'sports_entertainment_screen.dart';
import 'vehicle_accessories_screen.dart';
import 'customer_support_screen.dart';
import 'electronics_screen.dart';
import 'garden_screen.dart';
import 'login_screen.dart';
import 'medicine_health_screen.dart';

import '../Controller/cart_controller.dart';
import '../Controller/login_controller.dart';
import '../Controller/register_controller.dart';
import '../controller/banner_controller.dart';
import '../controller/category_controller.dart';
import '../controller/product_controller.dart';
import '../Controller/profile_controller.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';

class MenClothingScreen extends StatelessWidget {
  const MenClothingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text('cat_men_clothes'.tr, style: TextStyle(color: Colors.white)),
    ),
  );
}

class WebThemesScreen extends StatelessWidget {
  const WebThemesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text('cat_web_themes'.tr, style: TextStyle(color: Colors.white)),
    ),
  );
}

class HomeGardenScreen extends StatelessWidget {
  const HomeGardenScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Text(
        'home_garden_category'.tr,
        style: TextStyle(color: Colors.white),
      ),
    ),
  );
}

class CategoryScreen extends StatefulWidget {
  final bool isNewRegistration;

  const CategoryScreen({super.key, this.isNewRegistration = false});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen>
    with TickerProviderStateMixin {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF081C2C);

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.10);
  List<Color> _bgGradient = const [
    Color(0xFF081C2C),
    Color(0xFF0D3B3B),
    Color(0xFF16786E),
  ];

  // ===== Theme-aware "surface" colors =====
  // These back the section-card wrapper (Flash Sale / Customer Favourites /
  // Popular Products / Recently Viewed), the individual product tiles, and
  // the bottom nav bar. Previously these three widgets were hardcoded to
  // the dark navy palette (0xFF0B2734 / 0xFF0F2E3B) no matter the theme,
  // which is why switching to light theme left the top bar light but
  // everything below it still dark. They now flip along with _isDark.
  List<Color> _surfaceGradient = const [Color(0xFF0B2734), Color(0xFF0B2734)];
  Color _surfaceSolid = const Color(0xFF0F2E3B);
  Color _navBg = const Color(0xFF0B2734);

  // ===== Fixed colors for the LocationPicker bottom sheet =====
  // The sheet's own surface (its background container) is theme-aware, but
  // its content still needs sensible on-surface colors passed down since
  // it's a standalone widget that no longer hardcodes dark navy.
  Color _sheetBg = const Color(0xFF0B2734);
  Color _sheetText = Colors.white;
  Color _sheetTextMuted = Colors.white54;
  Color _sheetTextFaint = Colors.white38;
  Color _sheetFieldBg = Colors.white.withOpacity(.08);
  Color _sheetDivider = Colors.white12;
  Color _sheetHandle = Colors.white24;

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.12);
      _cardBorder = Colors.white.withOpacity(.08);
      _fieldBg = Colors.white.withOpacity(.10);
      _bgGradient = const [
        Color(0xFF081C2C),
        Color(0xFF0D3B3B),
        Color(0xFF16786E),
      ];
      _surfaceGradient = [
        const Color(0xFF0B2734).withOpacity(0.92),
        const Color(0xFF0B2734).withOpacity(0.72),
      ];
      _surfaceSolid = const Color(0xFF0F2E3B);
      _navBg = const Color(0xFF0B2734).withOpacity(0.92);

      _sheetBg = const Color(0xFF0B2734);
      _sheetText = Colors.white;
      _sheetTextMuted = Colors.white54;
      _sheetTextFaint = Colors.white38;
      _sheetFieldBg = Colors.white.withOpacity(.08);
      _sheetDivider = Colors.white12;
      _sheetHandle = Colors.white24;
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldBg = const Color(0xFFF1FAF8);
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
      _surfaceGradient = [Colors.white, const Color(0xFFF3FBF9)];
      _surfaceSolid = Colors.white;
      _navBg = Colors.white.withOpacity(0.92);

      _sheetBg = Colors.white;
      _sheetText = const Color(0xFF0B2530);
      _sheetTextMuted = const Color(0xFF4B6B70);
      _sheetTextFaint = const Color(0xFF8FA8AB);
      _sheetFieldBg = const Color(0xFFF1FAF8);
      _sheetDivider = const Color(0xFFD8EDEA);
      _sheetHandle = const Color(0xFFD8EDEA);
    }
  }

  static const String _kRecentlyViewedKey = "recently_viewed_product_ids";
  static const String _kDeliveryLocationKey = "delivery_location";
  static const String _kDeliveryPincodeKey = "delivery_pincode";

  // Banner aspect ratio (width / height). Keep this the SAME value used in
  // AllCategoriesScreen's banner so both screens crop identically instead of
  // one screen showing more/less of the image. Adjust this single number to
  // match your actual banner image dimensions (e.g. 1200x600 -> 2/1).

  static const double _bannerAspectRatio = 16 / 9;

  int selectedIndex = 0;

  final BannerController bannerController = Get.put(BannerController());
  final CategoryController categoryController = Get.put(CategoryController());
  final ProductController productController = Get.put(ProductController());
  final NotificationController notificationController =
      Get.find<NotificationController>();
  final CartController cartController = Get.put(CartController());
  final FlashSaleController flashSaleController = Get.put(
    FlashSaleController(),
  );
  final PageController pageController = PageController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int currentPage = 0;
  Timer? timer;

  String userName = "";

  // Delivery location label shown in the top bar (e.g. "Bodakdev, Ahmedabad").
  String deliveryLocation = "Detecting location...";

  String? deliveryPincode;

  // True while an automatic (on-open) GPS lookup is in flight, so the top
  // bar can show a small loading state instead of a stale label.
  bool _isAutoDetectingLocation = false;

  List<int> recentlyViewedIds = [];

  // ================= Entrance / ambient animation controllers =================
  // Fade + slide-up entrance for the whole home feed when the screen opens.
  late final AnimationController _entranceController;
  late final Animation<double> _entranceFade;
  late final Animation<Offset> _entranceSlide;

  // Subtle, slow pulsing scale for the promo banner (never fast/jarring).
  late final AnimationController _promoPulseController;
  late final Animation<double> _promoPulseScale;

  // Fade + slide-down entrance for the top bar (logo/welcome text, delivery
  // location, profile/notification icon) — plays once on open.
  late final AnimationController _topBarController;
  late final Animation<double> _topBarFade;
  late final Animation<Offset> _topBarSlide;

  // Fade + slide transition played whenever the bottom-nav tab changes,
  // wrapping the IndexedStack so state (scroll position, cart, etc.) in
  // each tab is preserved while the switch still feels animated.
  late final AnimationController _tabTransitionController;
  late final Animation<double> _tabFade;
  late final Animation<Offset> _tabSlide;

  // Bumped every time the drawer is opened so each drawer item's entrance
  // animation (fade + slide-in from the left) replays on every open, not
  // just the first time the widget tree is built.
  int _drawerOpenTick = 0;

  @override
  void initState() {
    super.initState();
    startAutoBannerSlider();
    _loadUserName();

    _initDeliveryLocation();
    _loadRecentlyViewed();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _entranceFade = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _entranceSlide =
        Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _entranceController,
            curve: Curves.easeOutCubic,
          ),
        );
    // Kick off just after first frame so it always plays on open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _entranceController.forward();
    });

    _promoPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _promoPulseScale = Tween<double>(begin: 1.0, end: 1.025).animate(
      CurvedAnimation(parent: _promoPulseController, curve: Curves.easeInOut),
    );

    _topBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _topBarFade = CurvedAnimation(
      parent: _topBarController,
      curve: Curves.easeOut,
    );
    _topBarSlide =
        Tween<Offset>(begin: const Offset(0, -0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _topBarController,
            curve: Curves.easeOutCubic,
          ),
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _topBarController.forward();
    });

    _tabTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _tabFade = CurvedAnimation(
      parent: _tabTransitionController,
      curve: Curves.easeOut,
    );
    _tabSlide = Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _tabTransitionController,
            curve: Curves.easeOutCubic,
          ),
        );
    _tabTransitionController.forward();
  }

  Future<void> _loadUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final storedName = prefs.getString("user_name");
    if (storedName != null && storedName.trim().isNotEmpty && mounted) {
      setState(() {
        userName = storedName;
      });
    }
  }

  // On every app open: if a location was already picked/saved before, show
  // it immediately so the top bar never looks empty/loading. Then — exactly
  // like Amazon/Flipkart — silently grab a fresh GPS fix in the background
  // and quietly update the label once it resolves, without showing a
  // spinner over an address that's already on screen.
  //
  // EXCEPTION: right after a login/registration (widget.isNewRegistration
  // == true) we do NOT trust a cached address, even if one exists. The same
  // device may have been used by a different account before, so an old
  // cached location could get shown to the newly logged-in user. In that
  // case we always show the "Detecting location..." spinner and force a
  // fresh GPS lookup.
  //
  // If detection fails: fall back to the cached address when there is one
  // (better than nothing), otherwise prompt the user to select manually.
  Future<void> _initDeliveryLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final loc = prefs.getString(_kDeliveryLocationKey);
    final pin = prefs.getString(_kDeliveryPincodeKey);

    final hasCached = loc != null && loc.trim().isNotEmpty;

    // Only trust the cache instantly when this ISN'T a fresh login.
    final useCacheImmediately = hasCached && !widget.isNewRegistration;

    if (useCacheImmediately) {
      if (mounted) {
        setState(() {
          deliveryLocation = loc;
          deliveryPincode = pin;
        });
      }
    } else if (mounted) {
      setState(() => _isAutoDetectingLocation = true);
    }

    try {
      final result = await LocationHelper.fetchCurrentLocation();
      await _saveDeliveryLocation(result.label, pincode: result.pincode);
    } catch (_) {
      // Detection failed — fall back to cache if we have one (even for a
      // fresh login, a stale address beats an empty "Select Location"
      // prompt), otherwise ask the user to pick manually.
      if (mounted) {
        setState(() {
          deliveryLocation = hasCached ? loc : "Select Location";
          deliveryPincode = hasCached ? pin : null;
        });
      }
    } finally {
      if (mounted) setState(() => _isAutoDetectingLocation = false);
    }
  }

  Future<void> _saveDeliveryLocation(String loc, {String? pincode}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDeliveryLocationKey, loc);
    if (pincode != null && pincode.trim().isNotEmpty) {
      await prefs.setString(_kDeliveryPincodeKey, pincode);
    } else {
      await prefs.remove(_kDeliveryPincodeKey);
    }
    if (mounted) {
      setState(() {
        deliveryLocation = loc;
        deliveryPincode = (pincode != null && pincode.trim().isNotEmpty)
            ? pincode
            : null;
      });
    }
  }

  Future<void> _loadRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_kRecentlyViewedKey) ?? [];
    if (mounted) {
      setState(() {
        recentlyViewedIds = stored
            .map((e) => int.tryParse(e) ?? -1)
            .where((e) => e != -1)
            .toList();
      });
    }
  }

  Future<void> _clearRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kRecentlyViewedKey);
    if (mounted) {
      setState(() {
        recentlyViewedIds = [];
      });
    }
  }

  /// Opens the Amazon/Flipkart-style delivery location picker — used for
  /// manually CHANGING the location later. Auto-detect on open is handled
  /// by _initDeliveryLocation above. Theme colors are passed down so the
  /// sheet matches the app's current light/dark theme instead of always
  /// rendering dark navy.
  void _openLocationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      // Bottom sheet already slides up by default; adding a fade makes the
      // entrance feel softer instead of an abrupt pop-in.
      transitionAnimationController: AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 320),
      ),
      builder: (_) => FadeTransition(
        opacity: const AlwaysStoppedAnimation(1.0),
        child: _LocationPickerSheet(
          primary: primary,
          sheetBg: _sheetBg,
          textColor: _sheetText,
          textMuted: _sheetTextMuted,
          textFaint: _sheetTextFaint,
          fieldBg: _sheetFieldBg,
          dividerColor: _sheetDivider,
          handleColor: _sheetHandle,
          onLocationSelected: (label, pincode) {
            _saveDeliveryLocation(label, pincode: pincode);
          },
        ),
      ),
    );
  }

  void startAutoBannerSlider() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      final sliders = bannerController.bannerModel?.data.sliders ?? [];
      if (sliders.isEmpty) return;

      if (currentPage < sliders.length - 1) {
        currentPage++;
      } else {
        currentPage = 0;
      }

      if (pageController.hasClients) {
        pageController.animateToPage(
          currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    pageController.dispose();
    _entranceController.dispose();
    _promoPulseController.dispose();
    _topBarController.dispose();
    _tabTransitionController.dispose();
    super.dispose();
  }

  List<Widget> get pages => [
    _homeUI(),
    SearchScreen(),
    CartScreen(),
    OrderScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: _isDark ? darkBg : const Color(0xFFEFFBF9),
      drawer: _buildDrawer(),
      onDrawerChanged: (isOpened) {
        if (isOpened) setState(() => _drawerOpenTick++);
      },
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _tabFade,
            child: SlideTransition(
              position: _tabSlide,
              child: IndexedStack(index: selectedIndex, children: pages),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _modernBottomNav(),
    );
  }

  /// ================= HOME UI =================
  Widget _homeUI() {
    return Column(
      children: [
        _topBar(),
        Expanded(
          child: RefreshIndicator(
            color: primary,
            onRefresh: () async {
              try {
                await bannerController.getBannerData();
                await categoryController.fetchCategories();
                await productController.fetchProducts();
                await _loadRecentlyViewed();
                startAutoBannerSlider();
                // Replay the entrance animation so refreshed content feels
                // freshly delivered instead of a dead swap.
                _entranceController
                  ..reset()
                  ..forward();
              } catch (e) {
                debugPrint("Refresh Error: $e");
              }
            },
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              child: FadeTransition(
                opacity: _entranceFade,
                child: SlideTransition(
                  position: _entranceSlide,
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _banner(),
                      const SizedBox(height: 15),
                      _sectionTitle(
                        "Categories",
                        onTap: () {
                          Get.to(() => const AllCategoriesScreen());
                        },
                      ),
                      _categoryHorizontalRow(),
                      const SizedBox(height: 24),
                      _recentlyViewedSection(),
                      _flashSaleSection(),
                      const SizedBox(height: 24),
                      _promoDiscountBanner(),
                      const SizedBox(height: 24),
                      _customerFavouriteSection(),
                      const SizedBox(height: 24),
                      _popularProductsSection(),
                      const SizedBox(height: 90),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ================= TOP APP BAR  =================
  Widget _topBar() {
    return FadeTransition(
      opacity: _topBarFade,
      child: SlideTransition(
        position: _topBarSlide,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _bgGradient,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(35),
              bottomRight: Radius.circular(35),
            ),
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      _scaffoldKey.currentState?.openDrawer();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Icon(Icons.menu_rounded, color: _onBg),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          userName.isEmpty
                              ? "Welcome Back 👋"
                              : (widget.isNewRegistration
                                    ? "Welcome, $userName 👋"
                                    : "Welcome Back, $userName 👋"),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _onBgMuted, fontSize: 13),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          "E-Commerce",
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Get.to(() => const NotificationScreen());
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Obx(() {
                        final hasUnread =
                            notificationController.unreadCount > 0;
                        return Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              color: _onBg,
                            ),
                            if (hasUnread)
                              Positioned(
                                right: -2,
                                top: -2,
                                child: Container(
                                  height: 10,
                                  width: 10,
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _cardBg,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Delivery location selector, above the search bar. Auto-detected
              // on app open (see _initDeliveryLocation); tapping opens the
              // Amazon/Flipkart-style bottom sheet to change it manually.
              GestureDetector(
                onTap: _openLocationPicker,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: primary,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Deliver to:",
                          style: TextStyle(color: _onBgFaint, fontSize: 13),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: _onBgFaint,
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Full address on its own line so it wraps (up to 2 lines)
                    // instead of being cut off with "..." next to the label —
                    // e.g. "Bodakdev, Ahmedabad, Gujarat – 380054, India" shows
                    // in full, same as Amazon/Flipkart.
                    _isAutoDetectingLocation
                        ? Row(
                            children: [
                              SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.6,
                                  color: _onBgMuted,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Detecting location...",
                                style: TextStyle(
                                  color: _onBgFaint,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            // deliveryLocation already carries the full
                            // "Area, City, State – Pincode, Country" label
                            // built in LocationHelper, shown here in full.
                            deliveryLocation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () {
                  Get.to(() => SearchScreen());
                },
                child: Container(
                  height: 58,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: _fieldBg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _cardBg),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, color: _onBgMuted),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "Search products...",
                          style: TextStyle(color: _onBgMuted, fontSize: 15),
                        ),
                      ),
                      Icon(Icons.mic_none_rounded, color: _onBgMuted),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= BANNER =================
  /// Uses AspectRatio (instead of a fixed pixel height) so the banner image
  /// keeps the same visible proportion on every device/screen width, and
  /// matches the crop behaviour of AllCategoriesScreen's banner.
  ///
  /// NOTE on colors: the title/details text here sits on top of a fixed
  /// black gradient overlay drawn over the banner photo (see the Container
  /// with the black-opacity gradient below) — that overlay never changes
  /// with theme, so the text must stay a fixed white/near-white instead of
  /// following `_onBg`/`_onBgMuted`. Using the theme colors here was the
  /// bug that made the banner caption go dark-on-dark in light theme.
  Widget _banner() {
    return Obx(() {
      if (bannerController.isLoading.value) {
        return AspectRatio(
          aspectRatio: _bannerAspectRatio,
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      final sliders = bannerController.bannerModel?.data.sliders ?? [];
      if (sliders.isEmpty) {
        return AspectRatio(
          aspectRatio: _bannerAspectRatio,
          child: Center(
            child: Text("No Banner Found", style: TextStyle(color: _onBg)),
          ),
        );
      }

      return Column(
        children: [
          AspectRatio(
            aspectRatio: _bannerAspectRatio,
            child: PageView.builder(
              controller: pageController,
              itemCount: sliders.length,
              onPageChanged: (value) {
                setState(() {
                  currentPage = value;
                });
              },
              itemBuilder: (context, index) {
                final item = sliders[index];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(.30),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(item.photo, fit: BoxFit.cover),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(.15),
                                Colors.black.withOpacity(.65),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 20,
                          right: 20,
                          bottom: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.details,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              sliders.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: currentPage == index ? 24 : 8,
                decoration: BoxDecoration(
                  color: currentPage == index ? primary : _onBgFainter,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  /// ================= SECTION Title (top-level, non-card sections) =================
  Widget _sectionTitle(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
                color: _onBg,
              ),
            ),
          ),
          if (onTap != null)
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "View All",
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, color: primary, size: 16),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// ================= SECTION HEADER (inside card wrapper) =================
  /// One consistent header style — icon chip + title (+ optional subtitle
  /// tag like the flash-sale countdown) on the left, a "View All"/action
  /// link on the right. Used by every horizontal-card section so Flash
  /// Sale, Customer Favourites, Popular Products and Recently Viewed all
  /// read as the same design system instead of four slightly different ones.
  Widget _cardSectionHeader({
    required IconData icon,
    required Color iconColor,
    required String title,
    Widget? tag,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 12, 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.1,
                      color: _onBg,
                    ),
                  ),
                ),
                if (tag != null) ...[const SizedBox(width: 8), tag],
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel,
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.chevron_right_rounded, color: primary, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// ================= SHARED SECTION CARD WRAPPER =================
  /// Same border/background treatment as the bottom nav bar, reused across
  /// every horizontal section (Flash Sale, Customer Favourites, Popular
  /// Products, Recently Viewed) so they all look visually consistent.
  /// Colors now come from `_surfaceGradient` (set in `_refreshTheme`) so
  /// this wrapper turns white/glassy in light theme instead of always
  /// rendering the dark navy card.
  Widget _sectionCardWrapper({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(top: 18, bottom: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _surfaceGradient,
        ),
        border: Border.all(color: _cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? 0.22 : 0.06),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  /// ================= HORIZONTAL  CATEGORY =================
  Widget _categoryHorizontalRow() {
    return Obx(() {
      if (categoryController.isLoading.value) {
        return SizedBox(
          height: 95,
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      if (categoryController.categoryList.isEmpty) {
        return SizedBox(
          height: 95,
          child: Center(
            child: Text("No Categories Found", style: TextStyle(color: _onBg)),
          ),
        );
      }

      final categories = categoryController.categoryList.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      return SizedBox(
        height: 110,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 20),
          itemBuilder: (context, index) {
            final category = categories[index];

            final categoryColorInfo = getCategoryTheme(category.name);

            return _FadeScaleIn(
              index: index,
              child: GestureDetector(
                onTap: () {
                  Get.to(() => getCategoryScreen(category.name));
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 64,
                      width: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: categoryColorInfo.color.withOpacity(0.14),
                        border: Border.all(
                          color: categoryColorInfo.color.withOpacity(0.28),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          categoryColorInfo.icon,
                          color: categoryColorInfo.color,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: 75,
                      child: Text(
                        getShortCategoryName(category.name),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _onBg.withOpacity(0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    });
  }

  /// =================  FLASH SALE SECTION WITH TIMER =================

  Widget _flashSaleSection() {
    return _sectionCardWrapper(
      child: Column(
        children: [
          _cardSectionHeader(
            icon: Icons.bolt_rounded,
            iconColor: const Color(0xFFFF5252),
            title: 'flash_sale'.tr,
            // The timer chip's background is a fixed `Colors.redAccent`
            // regardless of theme, so its text must stay fixed white too —
            // using `_onBg` here made the countdown unreadable in light mode.
            tag: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Obx(
                () => Text(
                  flashSaleController.formattedTime,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            actionLabel: 'see_all'.tr,
            onAction: () => Get.to(() => const FlashSaleProductScreen()),
          ),
          SizedBox(
            height: 320,
            child: Obx(() {
              if (productController.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: primary));
              }
              final flashProducts = productController.productList
                  .where(
                    (e) =>
                        e.isType?.toLowerCase() == "best" &&
                        (e.previousPrice ?? 0) > (e.discountPrice ?? 0),
                  )
                  .toList();

              final products = flashProducts.isNotEmpty
                  ? flashProducts.take(5).toList()
                  : productController.productList
                        .where(
                          (e) =>
                              (e.previousPrice ?? 0) > (e.discountPrice ?? 0),
                        )
                        .take(5)
                        .toList();
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: products.length,
                itemBuilder: (context, index) => _FadeSlideIn(
                  index: index,
                  child: _horizontalProductCard(
                    products[index],
                    showSaleBadge: true,
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// =================  PROMO DISCOUNT =================
  /// This card's background is a fixed pink/red gradient no matter the
  /// theme, so all text and the "Claim Now" chip inside it must stay fixed
  /// colors too — that's what makes it readable in both themes.
  Widget _promoDiscountBanner() {
    return GestureDetector(
      onTap: () => Get.to(() => const OffersScreen()),
      child: AnimatedBuilder(
        animation: _promoPulseScale,
        builder: (context, child) =>
            Transform.scale(scale: _promoPulseScale.value, child: child),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE91E63), Color(0xFFFF5252)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "BIG FASHION WEEK!",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Get Flat 50% OFF\non Clothes & More",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  "Claim Now",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ================= CUSTOMER FAVOURITE  =================
  Widget _customerFavouriteSection() {
    return _sectionCardWrapper(
      child: Column(
        children: [
          _cardSectionHeader(
            icon: Icons.favorite_rounded,
            iconColor: const Color(0xFFE91E63),
            title: 'customer_favourites'.tr,
            actionLabel: 'view_all'.tr,
            onAction: () => Get.to(() => AllProductsScreen()),
          ),
          SizedBox(
            height: 320,
            child: Obx(() {
              if (productController.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: primary));
              }
              final products = productController.productList.take(10).toList();
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: products.length,
                itemBuilder: (context, index) => _FadeSlideIn(
                  index: index,
                  child: _horizontalProductCard(products[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// ================= POPULAR PRODUCTS =================
  Widget _popularProductsSection() {
    return _sectionCardWrapper(
      child: Column(
        children: [
          _cardSectionHeader(
            icon: Icons.local_fire_department_rounded,
            iconColor: const Color(0xFFFF9F43),
            title: 'popular_products'.tr,
            actionLabel: 'view_all'.tr,
            onAction: () => Get.to(() => AllPopProduct()),
          ),
          SizedBox(
            height: 320,
            child: Obx(() {
              if (productController.isLoading.value) {
                return Center(child: CircularProgressIndicator(color: primary));
              }
              final products = productController.productList.reversed
                  .take(10)
                  .toList();
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: products.length,
                itemBuilder: (context, index) => _FadeSlideIn(
                  index: index,
                  child: _horizontalProductCard(products[index]),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// ================= RECENTLY VIEWED =================
  /// Sits above Flash Sale in the home feed. Uses the same shared header
  /// (`_cardSectionHeader`) as every other section, with a "Clear" action
  /// in place of "View All" since there's no dedicated list screen for it.
  Widget _recentlyViewedSection() {
    if (recentlyViewedIds.isEmpty) return const SizedBox.shrink();

    return Obx(() {
      if (productController.isLoading.value) return const SizedBox.shrink();

      final allProducts = productController.productList;
      final byId = {for (final p in allProducts) p.id: p};

      final products = recentlyViewedIds
          .map((id) => byId[id])
          .whereType<Data>()
          .take(10)
          .toList();

      if (products.isEmpty) return const SizedBox.shrink();

      return Column(
        children: [
          _sectionCardWrapper(
            child: Column(
              children: [
                _cardSectionHeader(
                  icon: Icons.history_rounded,
                  iconColor: primary,
                  title: 'recently_viewed'.tr,
                  actionLabel: 'clear'.tr,
                  onAction: _clearRecentlyViewed,
                ),
                SizedBox(
                  height: 320,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: products.length,
                    itemBuilder: (context, index) => _FadeSlideIn(
                      index: index,
                      child: _horizontalProductCard(products[index]),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      );
    });
  }

  /// ================= CATEGORY THEME (icon + color) =================
  _CategoryThemeData getCategoryTheme(String name) {
    switch (name.toLowerCase()) {
      case "men clothing":
        return _CategoryThemeData(Icons.man_rounded, const Color(0xFFFF9F43));
      case "women clothing":
        return _CategoryThemeData(Icons.woman_rounded, const Color(0xFFE91E63));
      case "electronics":
        return _CategoryThemeData(
          Icons.devices_rounded,
          const Color(0xFF2196F3),
        );
      case "medicine & health care":
        return _CategoryThemeData(
          Icons.health_and_safety_rounded,
          const Color(0xFFFF5252),
        );
      case "home & garden":
        return _CategoryThemeData(Icons.chair, const Color(0xFF2ECC71));
      case "beauty & personal care":
        return _CategoryThemeData(
          Icons.face_retouching_natural_rounded,
          const Color(0xFF00D2C4),
        );
      case "web themes & templates":
        return _CategoryThemeData(
          Icons.language_rounded,
          const Color(0xFF9C27B0),
        );
      case "sports & entertainment":
        return _CategoryThemeData(
          Icons.sports_basketball_rounded,
          const Color(0xFFFF5722),
        );
      case "vehicles & accessories":
        return _CategoryThemeData(
          Icons.directions_car_rounded,
          const Color(0xFF607D8B),
        );
      default:
        return _CategoryThemeData(
          Icons.widgets_rounded,
          const Color(0xFFFFD200),
        );
    }
  }

  /// ================= SHORT CATEGORY NAME (for display only) =================
  String getShortCategoryName(String name) {
    switch (name.toLowerCase()) {
      case "men clothing":
        return "Men";
      case "women clothing":
        return "Women";
      case "electronics":
        return "Electronics";
      case "medicine & health care":
        return "Medicine";
      case "home & garden":
        return "Home";
      case "beauty & personal care":
        return "Beauty";
      case "web themes & templates":
        return "Web Themes";
      case "sports & entertainment":
        return "Sports";
      case "vehicles & accessories":
        return "Vehicles";
      default:
        return name;
    }
  }

  Widget getCategoryScreen(String name) {
    switch (name.toLowerCase()) {
      case "men clothing":
        return const ClothingScreen();
      case "women clothing":
        return const WomenClothingScreen();
      case "electronics":
        return ElectronicsScreen();
      case "sports & entertainment":
        return SportsEntertainmentScreen();
      case "beauty & personal care":
        return BeautyScreen();
      case "web themes & templates":
        return const WebScreen();
      case "medicine & health care":
        return MedHealthScreen();
      case "home & garden":
        return const HGardenScreen();
      case "vehicles & accessories":
        return VehicleAccessoriesScreen();
      default:
        return AllProductsScreen();
    }
  }

  /// ================= PRODUCT CARD =================
  /// Tile background now comes from `_surfaceSolid` (set in
  /// `_refreshTheme`) instead of a hardcoded dark navy, so cards turn white
  /// in light theme instead of staying dark under a light top bar.
  Widget _horizontalProductCard(Data product, {bool showSaleBadge = false}) {
    final previousPrice = product.previousPrice ?? 0;
    final discountPrice = product.discountPrice ?? 0;
    final inStock = (product.stock ?? 0) > 0;

    final int discountPercent = previousPrice > 0
        ? (((previousPrice - discountPrice) / previousPrice) * 100).round()
        : 0;

    return _PressScale(
      onTap: () async {
        if ((product.id ?? 0) == 0) return;

        await CategoryScreenHelpers.trackRecentlyViewed(product.id!);

        await Get.to(() => ProductDetailsScreen(productId: product.id!));

        await _loadRecentlyViewed();
      },
      child: Container(
        width: 190,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: _surfaceSolid,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isDark ? 0.25 : 0.08),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                  child: SizedBox(
                    height: 150,
                    width: double.infinity,
                    child: Image.network(
                      product.photo ?? "",
                      key: ValueKey('product_thumb_${product.id}'),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: _cardBorder,
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: primary,
                              ),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: _cardBorder,
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: _onBgFainter,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                        const Spacer(),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "\$${discountPrice.toStringAsFixed(0)}",
                                style: TextStyle(
                                  color: _onBg,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (previousPrice > discountPrice)
                                TextSpan(
                                  text:
                                      "  \$${previousPrice.toStringAsFixed(0)}",
                                  style: TextStyle(
                                    color: _onBgFainter,
                                    fontSize: 12,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: inStock
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              inStock ? "In Stock" : "Out of Stock",
                              style: TextStyle(
                                color: inStock
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            // The "-X% OFF" badge sits on a fixed red chip, so its text
            // stays fixed white regardless of theme.
            if (showSaleBadge &&
                previousPrice > discountPrice &&
                discountPercent > 0)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    "-$discountPercent% OFF",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// =================  BOTTOM NAVIGATION BAR =================
  /// Fill color now comes from `_navBg` (set in `_refreshTheme`) instead of
  /// a hardcoded dark navy, so the nav bar turns white/light in light
  /// theme instead of always staying dark.
  Widget _modernBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
      child: AnimatedBuilder(
        animation: _promoPulseController,
        builder: (context, child) {
          final t = _promoPulseController.value;

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.12 + (0.18 * t)),
                  blurRadius: 20 + (10 * t),
                  spreadRadius: 1 + (2 * t),
                ),
              ],
            ),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(40),
                color: _navBg,

                // ✨ Animated outer border
                border: Border.all(
                  color: Color.lerp(_cardBorder, primary.withOpacity(0.65), t)!,
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _navItem(Icons.home_rounded, "Home", 0),
                      _navItem(Icons.search_rounded, "Search", 1),
                      _navItem(Icons.shopping_cart_rounded, "Cart", 2),
                      _navItem(Icons.shopping_bag_outlined, "Orders", 3),
                      _navItem(Icons.person_rounded, "Profile", 4),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final bool isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        if (selectedIndex == index) return;
        setState(() => selectedIndex = index);
        _tabTransitionController
          ..reset()
          ..forward();
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.18 : 1.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: index == 2
                  ? Obx(() {
                      final count = cartController.totalCount.value;
                      return Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.shopping_cart_rounded,
                            color: isSelected ? primary : _onBgFaint,
                            size: 24,
                          ),
                          if (count > 0)
                            Positioned(
                              right: -8,
                              top: -8,
                              child: _CartBadgePop(
                                count: count,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  constraints: const BoxConstraints(
                                    minWidth: 18,
                                    minHeight: 18,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      count.toString(),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    })
                  : Icon(
                      icon,
                      color: isSelected ? primary : _onBgFaint,
                      size: 24,
                    ),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              AnimatedOpacity(
                opacity: isSelected ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Text(
                  label,
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// ================= NAVIGATION  MENU DRAWER =================
  Widget _buildDrawer() {
    // Built as a plain list first, then wrapped item-by-item with a
    // staggered fade + slide-from-left entrance below — keyed on
    // _drawerOpenTick so the whole sequence replays every time the drawer
    // is opened, not just the first time it's built.
    final items = <Widget>[
      _drawerTile(
        Icons.home_outlined,
        "Home",
        () => setState(() => selectedIndex = 0),
      ),
      _drawerTile(
        Icons.shopping_bag_outlined,
        "My Orders",
        () => setState(() => selectedIndex = 3),
      ),
      _drawerTile(
        Icons.favorite_border_rounded,
        "Wishlist",
        () => Get.to(() => WishlistScreen()),
      ),
      _drawerTile(
        Icons.local_offer_outlined,
        "Offers",
        () => Get.to(() => const OffersScreen()),
      ),
      _drawerTile(
        Icons.location_on_outlined,
        "Addresses",
        () => Get.to(() => AddressScreen()),
      ),
      _drawerTile(
        Icons.support_agent_rounded,
        "Customer Support",
        () => Get.to(() => const CustomerSupportScreen()),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0),
        child: Divider(color: Colors.white24),
      ),
      _drawerTile(Icons.logout_rounded, "Logout", () async {
        try {
          final SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.clear();
          await Get.delete<LoginController>(force: true);
          await Get.delete<RegisterController>(force: true);
          Get.offAll(() => const LoginPage(isLogin: true));
        } catch (e) {
          print("❌ Logout Error: $e");
          Get.offAll(() => const LoginPage(isLogin: true));
        }
      }, iconColor: Colors.redAccent),
    ];

    return Drawer(
      backgroundColor: darkBg,
      child: Column(
        children: [
          UserDrawerHeader(primary: primary),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: List.generate(
                items.length,
                (i) => _FadeSlideRightIn(
                  key: ValueKey('drawer-$_drawerOpenTick-$i'),
                  index: i,
                  child: items[i],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Fixed (theme-independent) colors for drawer tiles. The drawer surface
  // itself is always dark (backgroundColor: darkBg above), so its text/
  // icons must always be light — using the theme-flipping _onBg/_onBgMuted
  // here caused near-invisible dark-gray-on-dark-navy text whenever the
  // rest of the app was in light theme.
  static const Color _drawerText = Colors.white;
  static const Color _drawerIcon = Colors.white70;

  Widget _drawerTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? _drawerIcon),
      title: Text(
        title,
        style: const TextStyle(
          color: _drawerText,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}

class _CategoryThemeData {
  final IconData icon;
  final Color color;

  const _CategoryThemeData(this.icon, this.color);
}

/// ================= Reusable entrance animation widgets =================

/// Fades and slides a child in from the side, with a small per-index delay
/// so lists of cards (Flash Sale, Customer Favourites, Popular Products,
/// Recently Viewed) appear one after another instead of all at once.
class _FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;

  const _FadeSlideIn({
    required this.child,
    this.index = 0,
    this.baseDelay = const Duration(milliseconds: 70),
  });

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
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
      begin: const Offset(0.18, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    final delay = widget.baseDelay * widget.index;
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

/// Fades and scales a child in (used for the category icons row) with a
/// slight bounce so each icon "pops" into place as the row appears.
class _FadeScaleIn extends StatefulWidget {
  final Widget child;
  final int index;

  const _FadeScaleIn({required this.child, this.index = 0});

  @override
  State<_FadeScaleIn> createState() => _FadeScaleInState();
}

class _FadeScaleInState extends State<_FadeScaleIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    Future.delayed(Duration(milliseconds: 45 * widget.index), () {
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
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// Small "pop" (scale bounce) played whenever the cart badge's count
/// changes, e.g. going from 1 -> 2 -> 3 items.
class _CartBadgePop extends StatelessWidget {
  final int count;
  final Widget child;

  const _CartBadgePop({required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(count),
      tween: Tween<double>(begin: 0.4, end: 1.0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.elasticOut,
      builder: (context, scale, c) => Transform.scale(scale: scale, child: c),
      child: child,
    );
  }
}

/// Small "press" feedback: scales the child down slightly while held and
/// springs back on release, then fires [onTap]. Used on product cards so
/// tapping feels responsive instead of a flat, instant navigation.
class _PressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double pressedScale;

  const _PressScale({
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
  });

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides a child in from the left — used for the drawer's menu
/// items so they cascade into view one after another when the drawer opens.
class _FadeSlideRightIn extends StatefulWidget {
  final Widget child;
  final int index;

  const _FadeSlideRightIn({super.key, required this.child, this.index = 0});

  @override
  State<_FadeSlideRightIn> createState() => _FadeSlideRightInState();
}

class _FadeSlideRightInState extends State<_FadeSlideRightIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(-0.25, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: 45 * widget.index), () {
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

/// ================= Location resolving (shared) =================
/// Result of a GPS -> address lookup: a short display label and, when
/// resolvable, a postal pincode.
class ResolvedLocation {
  final String label;
  final String? pincode;

  const ResolvedLocation(this.label, this.pincode);
}

/// Shared GPS + reverse-geocoding logic, used both for the silent
/// auto-detect on app open (_initDeliveryLocation) and for the "Use current
/// location" button inside the manual picker sheet — so the two stay in
/// sync and there's only one place handling permissions/errors.
class LocationHelper {
  static const Map<String, String> _nominatimHeaders = {
    'User-Agent': 'eMartApp/1.0 (support@anniecabs.com)',
  };

  // Nominatim's India results often carry admin-level names like
  // "Ghatlodiya Taluka" / "... Tehsil" / "... District" in the city/county
  // fields. Amazon/Flipkart never show that — just the locality — so strip
  // these before building the display label.
  static String _cleanAdminName(String s) {
    return s
        .replaceAll(
          RegExp(
            // No leading \b here on purpose: Nominatim sometimes glues these
            // suffixes straight onto the name with no space at all (e.g.
            // "SabarmatiTaluka"), so a leading word-boundary check would
            // never match. A trailing \b is kept since these always sit at
            // the end of the name.
            r'(Taluka|Tehsil|Tahsil|District|Mandal)\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  // Builds an Amazon/Flipkart-style full delivery label, e.g.
  // "Bodakdev, Ahmedabad, Gujarat – 380054, India". Any part that came
  // back empty is skipped instead of leaving a stray comma/dash, and the
  // city is dropped if it duplicates the area (common in dense Nominatim
  // results) so the label doesn't repeat itself.
  static String _buildFullLabel({
    required String area,
    required String city,
    required String state,
    required String country,
    String? pincode,
    required String fallback,
  }) {
    final parts = <String>[];
    if (area.isNotEmpty) parts.add(area);
    if (city.isNotEmpty && city.toLowerCase() != area.toLowerCase()) {
      parts.add(city);
    }
    if (state.isNotEmpty) parts.add(state);

    if (parts.isEmpty) return fallback;

    var label = parts.join(", ");
    if (pincode != null && pincode.trim().isNotEmpty) {
      label += " – $pincode";
    }
    if (country.isNotEmpty) {
      label += ", $country";
    }
    return label;
  }

  static Future<ResolvedLocation> fetchCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Location services are off.");
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Location permission denied.");
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception("Location permission permanently denied.");
    }

    // ⭐ Fix: cold GPS fix (especially right after login) can take longer
    // than 15s to get a satellite lock. Instead of failing immediately and
    // forcing the user to manually retry, try up to 2 times with a longer
    // timeout — this keeps everything automatic, no manual tap needed.
    Position? position;
    Object? lastError;

    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best,
          timeLimit: const Duration(seconds: 25), // 15 -> 25
        );
        break; // success
      } catch (e) {
        lastError = e;
        // GPS chip might just be warming up — brief pause before retry.
        if (attempt == 0) {
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    }

    if (position == null) {
      throw lastError ?? Exception("Couldn't fetch address.");
    }

    final uri = Uri.parse(
      "https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}&addressdetails=1",
    );
    final response = await http.get(uri, headers: _nominatimHeaders);

    if (response.statusCode != 200) {
      throw Exception("Couldn't fetch address.");
    }

    final data = jsonDecode(response.body);
    final address = data['address'] ?? {};
    final area = _cleanAdminName(
      address['suburb'] ??
          address['neighbourhood'] ??
          address['road'] ??
          address['village'] ??
          "",
    );
    final city = _cleanAdminName(
      address['city'] ?? address['town'] ?? address['county'] ?? "",
    );
    final state = (address['state'] ?? "").toString();
    final country = (address['country'] ?? "").toString();
    final pincode = address['postcode'];

    final label = _buildFullLabel(
      area: area,
      city: city,
      state: state,
      country: country,
      pincode: pincode?.toString(),
      fallback: (data['display_name'] ?? "Current Location").toString(),
    );

    return ResolvedLocation(label, pincode);
  }

  // Amazon/Flipkart, when location permission is permanently denied or GPS
  // is off, send the user straight to the relevant settings screen instead
  // of just showing an error they can't act on from inside the app.
  static Future<void> openAppSettings() => Geolocator.openAppSettings();

  static Future<void> openLocationSettings() =>
      Geolocator.openLocationSettings();
}

/// ================= Amazon/Flipkart-style location picker sheet =================
/// Now theme-aware: the caller (`_CategoryScreenState`) passes down the
/// current theme's surface/text colors instead of this sheet hardcoding
/// dark navy + white text on every open regardless of the app's theme.
class _LocationPickerSheet extends StatefulWidget {
  final Color primary;
  final Color sheetBg;
  final Color textColor;
  final Color textMuted;
  final Color textFaint;
  final Color fieldBg;
  final Color dividerColor;
  final Color handleColor;
  final void Function(String label, String? pincode) onLocationSelected;

  const _LocationPickerSheet({
    required this.primary,
    required this.sheetBg,
    required this.textColor,
    required this.textMuted,
    required this.textFaint,
    required this.fieldBg,
    required this.dividerColor,
    required this.handleColor,
    required this.onLocationSelected,
  });

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  bool _isFetchingCurrent = false;
  bool _isSearching = false;
  String? _error;
  List<Map<String, String>> _results = [];

  static const Map<String, String> _nominatimHeaders = {
    'User-Agent': 'eMartApp/1.0 (support@anniecabs.com)',
  };

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isFetchingCurrent = true;
      _error = null;
    });

    try {
      final result = await LocationHelper.fetchCurrentLocation();
      widget.onLocationSelected(result.label, result.pincode);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isFetchingCurrent = false);
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().length < 3) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(
      const Duration(milliseconds: 500),
      () => _searchLocation(query),
    );
  }

  Future<void> _searchLocation(String query) async {
    setState(() {
      _isSearching = true;
      _error = null;
    });
    try {
      final uri = Uri.parse(
        "https://nominatim.openstreetmap.org/search?format=json&q=${Uri.encodeComponent(query)}&addressdetails=1&limit=8&countrycodes=in",
      );
      final response = await http.get(uri, headers: _nominatimHeaders);

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        setState(() {
          _results = data.map<Map<String, String>>((item) {
            final address = item['address'] ?? {};
            final displayName = item['display_name']?.toString() ?? "";

            // Same full-label logic as the "use current location" flow —
            // otherwise picking a search result would set the delivery
            // label to something inconsistent with the auto-detect flow.
            final area = LocationHelper._cleanAdminName(
              address['suburb'] ??
                  address['neighbourhood'] ??
                  address['road'] ??
                  address['village'] ??
                  "",
            );
            final city = LocationHelper._cleanAdminName(
              address['city'] ?? address['town'] ?? address['county'] ?? "",
            );
            final state = (address['state'] ?? "").toString();
            final country = (address['country'] ?? "").toString();
            final pincode = address['postcode']?.toString() ?? "";

            final fullLabel = LocationHelper._buildFullLabel(
              area: area,
              city: city,
              state: state,
              country: country,
              pincode: pincode.isNotEmpty ? pincode : null,
              fallback: displayName,
            );

            return {
              'label': fullLabel,
              'displayName': displayName,
              'pincode': pincode,
            };
          }).toList();
        });
      }
    } catch (e) {
      setState(() => _error = "Search failed. Try again.");
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: widget.sheetBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: widget.handleColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              "Choose your delivery location",
              style: TextStyle(
                color: widget.textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Select a location to see product availability and delivery time.",
              style: TextStyle(color: widget.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 18),

            GestureDetector(
              onTap: _isFetchingCurrent ? null : _useCurrentLocation,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: widget.primary.withOpacity(.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: widget.primary.withOpacity(.4)),
                ),
                child: Row(
                  children: [
                    _isFetchingCurrent
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: widget.primary,
                            ),
                          )
                        : Icon(
                            Icons.my_location_rounded,
                            color: widget.primary,
                          ),
                    const SizedBox(width: 12),
                    Text(
                      _isFetchingCurrent
                          ? "Fetching location..."
                          : "Use current location",
                      style: TextStyle(
                        color: widget.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              ),
              if (_error!.toLowerCase().contains("permanently denied") ||
                  _error!.toLowerCase().contains("services are off")) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    if (_error!.toLowerCase().contains("services are off")) {
                      LocationHelper.openLocationSettings();
                    } else {
                      LocationHelper.openAppSettings();
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.settings, color: widget.primary, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        "Open Settings",
                        style: TextStyle(
                          color: widget.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Divider(color: widget.dividerColor)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    "OR",
                    style: TextStyle(color: widget.textFaint, fontSize: 12),
                  ),
                ),
                Expanded(child: Divider(color: widget.dividerColor)),
              ],
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: TextStyle(color: widget.textColor),
              decoration: InputDecoration(
                hintText: 'search_area_city_pincode'.tr,
                hintStyle: TextStyle(color: widget.textFaint),
                prefixIcon: Icon(Icons.search, color: widget.textMuted),
                suffixIcon: _isSearching
                    ? Padding(
                        padding: const EdgeInsets.all(14),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: widget.textMuted,
                          ),
                        ),
                      )
                    : null,
                filled: true,
                fillColor: widget.fieldBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),

            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: _results.length,
                separatorBuilder: (_, __) =>
                    Divider(color: widget.dividerColor, height: 1),
                itemBuilder: (context, index) {
                  final item = _results[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: widget.textMuted,
                    ),
                    title: Text(
                      item['displayName'] ?? item['label'] ?? "",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: widget.textColor, fontSize: 13),
                    ),
                    onTap: () {
                      widget.onLocationSelected(
                        item['label'] ?? "",
                        (item['pincode']?.isNotEmpty ?? false)
                            ? item['pincode']
                            : null,
                      );
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= Recently-Viewed tracking helper =================
class CategoryScreenHelpers {
  static const String _kRecentlyViewedKey = "recently_viewed_product_ids";
  static const int _maxRecentlyViewed = 20;

  static Future<void> trackRecentlyViewed(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_kRecentlyViewedKey) ?? [];

    final idStr = productId.toString();
    stored.remove(idStr);
    stored.insert(0, idStr);

    final trimmed = stored.take(_maxRecentlyViewed).toList();
    await prefs.setStringList(_kRecentlyViewedKey, trimmed);
  }
}

/// ================= UserDrawerHeader =================
class UserDrawerHeader extends StatelessWidget {
  final Color primary;

  const UserDrawerHeader({super.key, required this.primary});

  @override
  Widget build(BuildContext context) {
    final ProfileController controller = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController(), permanent: true);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 25),
      decoration: const BoxDecoration(
        color: Color(0xFF0D3B3B),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Center(
        child: Obx(() {
          final user = controller.user.value;
          final String? photoUrl = (user != null && user.safePhoto.isNotEmpty)
              ? "${user.safePhoto}${user.safePhoto.contains('?') ? '&' : '?'}v=${controller.photoVersion.value}"
              : null;

          return GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Get.to(() => const ProfileScreen());
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: primary, width: 2.0),
                  ),
                  child: ClipOval(
                    child: SizedBox(
                      width: 90,
                      height: 90,
                      child: photoUrl != null
                          ? Image.network(
                              photoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: primary.withOpacity(.2),
                                child: Icon(
                                  Icons.person,
                                  size: 40,
                                  color: primary,
                                ),
                              ),
                            )
                          : Container(
                              color: primary.withOpacity(.2),
                              child: Icon(
                                Icons.person,
                                size: 40,
                                color: primary,
                              ),
                            ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF0D3B3B),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 10,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
