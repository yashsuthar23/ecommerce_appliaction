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
import '../Controller/wallet_controller.dart';
import '../controller/banner_controller.dart';
import '../controller/category_controller.dart';
import '../controller/product_controller.dart';
import '../Controller/profile_controller.dart';
import 'wallet_screen.dart';

class MenClothingScreen extends StatelessWidget {
  const MenClothingScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text("Men Clothing", style: TextStyle(color: Colors.white)),
    ),
  );
}

class WebThemesScreen extends StatelessWidget {
  const WebThemesScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text("Web Themes", style: TextStyle(color: Colors.white)),
    ),
  );
}

class HomeGardenScreen extends StatelessWidget {
  const HomeGardenScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Text("Home & Garden", style: TextStyle(color: Colors.white)),
    ),
  );
}

class CategoryScreen extends StatefulWidget {

  final bool isNewRegistration;
  const CategoryScreen({super.key, this.isNewRegistration = false});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  static const Color primary = Color(0xFF18C4B8);
  static const Color darkBg = Color(0xFF081C2C);

  static const String _kRecentlyViewedKey = "recently_viewed_product_ids";
  static const String _kDeliveryLocationKey = "delivery_location";
  static const String _kDeliveryPincodeKey = "delivery_pincode";

  // Banner aspect ratio (width / height). Keep this the SAME value used in
  // AllCategoriesScreen's banner so both screens crop identically instead of
  // one screen showing more/less of the image. Adjust this single number to
  // match your actual banner image dimensions (e.g. 1200x600 -> 2/1).
  // yashsuthar40@gmail.com
  static const double _bannerAspectRatio = 16 / 9;

  int selectedIndex = 0;

  final BannerController bannerController = Get.put(BannerController());
  final CategoryController categoryController = Get.put(CategoryController());
  final ProductController productController = Get.put(ProductController());
  final CartController cartController = Get.put(CartController());
  final FlashSaleController flashSaleController = Get.put(
    FlashSaleController(),
  );
  final WalletController walletController = Get.put(WalletController());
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

  @override
  void initState() {
    super.initState();
    startAutoBannerSlider();
    _loadUserName();
    walletController.fetchBalance();
    _initDeliveryLocation();
    _loadRecentlyViewed();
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
  // spinner over an address that's already on screen. Only when there's
  // NO cached address yet do we show the "Detecting location..." spinner,
  // and only then do we fall back to a manual "Select Location" prompt if
  // detection fails (permission denied, GPS off, no network, etc).
  Future<void> _initDeliveryLocation() async {
    final prefs = await SharedPreferences.getInstance();
    final loc = prefs.getString(_kDeliveryLocationKey);
    final pin = prefs.getString(_kDeliveryPincodeKey);

    final hasCached = loc != null && loc.trim().isNotEmpty;
    if (hasCached) {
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
      // No cached address AND detection failed -> ask the user manually.
      // If we already had a cached address, keep showing it silently;
      // a background refresh failing (no GPS/network right now) shouldn't
      // wipe out a perfectly good saved address.
      if (!hasCached && mounted) {
        setState(() => deliveryLocation = "Select Location");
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
  /// by _initDeliveryLocation above.
  void _openLocationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _LocationPickerSheet(
        primary: primary,
        onLocationSelected: (label, pincode) {
          _saveDeliveryLocation(label, pincode: pincode);
        },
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
    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: darkBg,
      drawer: _buildDrawer(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF081C2C), Color(0xFF0D3B3B), Color(0xFF16786E)],
          ),
        ),
        child: SafeArea(
          child: IndexedStack(index: selectedIndex, children: pages),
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
                await walletController.fetchBalance();
                await _loadRecentlyViewed();
                startAutoBannerSlider();
              } catch (e) {
                debugPrint("Refresh Error: $e");
              }
            },
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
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
                  const SizedBox(height: 15),
                  _recentlyViewedSection(),
                  _flashSaleSection(),
                  const SizedBox(height: 20),
                  _promoDiscountBanner(),
                  const SizedBox(height: 20),
                  _customerFavouriteSection(),
                  const SizedBox(height: 20),
                  _popularProductsSection(),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// ================= TOP APP BAR  =================
  Widget _topBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF081C2C), Color(0xFF0D3B3B), Color(0xFF16786E)],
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
                    color: Colors.white.withOpacity(.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(.08)),
                  ),
                  child: const Icon(Icons.menu_rounded, color: Colors.white),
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
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      "E-Commerce",
                      style: TextStyle(
                        color: Colors.white,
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
                    color: Colors.white.withOpacity(.12),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(.08)),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                  ),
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
                    const Icon(
                      Icons.location_on_rounded,
                      color: primary,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      "Deliver to:",
                      style: TextStyle(color: Colors.white60, fontSize: 13),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white60,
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
                    ? const Row(
                        children: [
                          SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.6,
                              color: Colors.white70,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Detecting location...",
                            style: TextStyle(
                              color: Colors.white60,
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
                        style: const TextStyle(
                          color: Colors.white,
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
                color: Colors.white.withOpacity(.10),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(.12)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: Colors.white70),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Search products...",
                      style: TextStyle(color: Colors.white70, fontSize: 15),
                    ),
                  ),
                  Icon(Icons.tune_rounded, color: Colors.white70),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= BANNER =================
  /// Uses AspectRatio (instead of a fixed pixel height) so the banner image
  /// keeps the same visible proportion on every device/screen width, and
  /// matches the crop behaviour of AllCategoriesScreen's banner. Previously
  /// this used a fixed `SizedBox(height: 230)` which, combined with
  /// BoxFit.cover, cropped more of the image on some screens than the
  /// all-categories screen (height: 200) did — that mismatch is what caused
  /// "banner cut thay 6 categories ma pan all categories ma nahi thatu".
  Widget _banner() {
    return Obx(() {
      if (bannerController.isLoading.value) {
        return AspectRatio(
          aspectRatio: _bannerAspectRatio,
          child: const Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      final sliders = bannerController.bannerModel?.data.sliders ?? [];
      if (sliders.isEmpty) {
        return AspectRatio(
          aspectRatio: _bannerAspectRatio,
          child: const Center(
            child: Text(
              "No Banner Found",
              style: TextStyle(color: Colors.white),
            ),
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
                                style: const TextStyle(
                                  color: Colors.white70,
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
                  color: currentPage == index ? primary : Colors.white24,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  /// ================= SECTION Title =================
  Widget _sectionTitle(String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: const Text(
              "View All",
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ================= HORIZONTAL  CATEGORY =================
  Widget _categoryHorizontalRow() {
    return Obx(() {
      if (categoryController.isLoading.value) {
        return const SizedBox(
          height: 95,
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      if (categoryController.categoryList.isEmpty) {
        return const SizedBox(
          height: 95,
          child: Center(
            child: Text(
              "No Categories Found",
              style: TextStyle(color: Colors.white),
            ),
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

            return GestureDetector(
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
                      color: Colors.white.withOpacity(0.06),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.03),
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
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  /// =================  FLASH SALE SECTION WITH TIMER =================
  Widget _flashSaleSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text(
                "Flash Sale",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Container(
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
              const Spacer(),
              TextButton(
                onPressed: () => Get.to(() => const FlashSaleProductScreen()),
                child: const Text("See All", style: TextStyle(color: primary)),
              ),
            ],
          ),
        ),
        SizedBox(height: 10),
        SizedBox(
          height: 320,
          child: Obx(() {
            if (productController.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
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
                        (e) => (e.previousPrice ?? 0) > (e.discountPrice ?? 0),
                      )
                      .take(5)
                      .toList();
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  _horizontalProductCard(products[index], showSaleBadge: true),
            );
          }),
        ),
      ],
    );
  }

  /// =================  PROMO DISCOUNT =================
  Widget _promoDiscountBanner() {
    return GestureDetector(
      onTap: () => Get.to(() => const OffersScreen()),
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
              color: Colors.red.withOpacity(0.2),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "BIG FASHION WEEK!",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
    );
  }

  /// ================= CUSTOMER FAVOURITE  =================
  Widget _customerFavouriteSection() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  "Customer Favourites",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => Get.to(() => AllProductsScreen()),
                child: const Text(
                  "View All",
                  style: TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 320,
          child: Obx(() {
            if (productController.isLoading.value) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
            }
            final products = productController.productList.take(10).toList();
            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  _horizontalProductCard(products[index]),
            );
          }),
        ),
      ],
    );
  }

  /// ================= POPULAR PRODUCTS =================
  Widget _popularProductsSection() {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    "Popular Products",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Get.to(() => AllPopProduct()),
                  child: const Text(
                    "View All",
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 320,
            child: Obx(() {
              if (productController.isLoading.value) {
                return const Center(
                  child: CircularProgressIndicator(color: primary),
                );
              }
              final products = productController.productList.reversed
                  .take(10)
                  .toList();
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: products.length,
                itemBuilder: (context, index) =>
                    _horizontalProductCard(products[index]),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// ================= RECENTLY VIEWED =================
  /// Sits above Flash Sale in the home feed. Heading styled to match the
  /// other primary-colored section headers (Customer Favourites, Popular
  /// Products) instead of the plain white `_sectionTitle`. Includes a
  /// "Clear" action since there's no dedicated "View All" screen for this.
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    "Recently Viewed",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: _clearRecentlyViewed,
                  child: const Text(
                    "Clear",
                    style: TextStyle(
                      color: primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 320,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: products.length,
              itemBuilder: (context, index) =>
                  _horizontalProductCard(products[index]),
            ),
          ),
          const SizedBox(height: 20),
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
  Widget _horizontalProductCard(Data product, {bool showSaleBadge = false}) {
    final previousPrice = product.previousPrice ?? 0;
    final discountPrice = product.discountPrice ?? 0;

    final int discountPercent = previousPrice > 0
        ? (((previousPrice - discountPrice) / previousPrice) * 100).round()
        : 0;

    return GestureDetector(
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
          color: Colors.white.withOpacity(.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(.10)),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(.15),
              blurRadius: 15,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 160,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    child: Image.network(
                      product.photo ?? "",
                      key: ValueKey('product_thumb_${product.id}'),
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(color: primary),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.white10,
                        child: const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.white54,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),

                        const Spacer(),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text:
                                              "₹${discountPrice.toStringAsFixed(0)}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (previousPrice > discountPrice)
                                          TextSpan(
                                            text:
                                                "  ₹${previousPrice.toStringAsFixed(0)}",
                                            style: const TextStyle(
                                              color: Colors.white54,
                                              fontSize: 13,
                                              decoration:
                                                  TextDecoration.lineThrough,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    (product.stock ?? 0) > 0
                                        ? "In Stock"
                                        : "Out of Stock",
                                    style: TextStyle(
                                      color: (product.stock ?? 0) > 0
                                          ? Colors.greenAccent
                                          : Colors.redAccent,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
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

            if (showSaleBadge &&
                previousPrice > discountPrice &&
                discountPercent > 0)
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(8),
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
  Widget _modernBottomNav() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.30),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF0B2734).withOpacity(0.75),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: Colors.white.withOpacity(0.12),
                  width: 1,
                ),
              ),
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
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final bool isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => selectedIndex = index),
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
            index == 2
                ? Obx(() {
                    final count = cartController.totalCount.value;
                    return Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_rounded,
                          color: isSelected ? primary : Colors.white60,
                          size: 24,
                        ),
                        if (count > 0)
                          Positioned(
                            right: -8,
                            top: -8,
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
                      ],
                    );
                  })
                : Icon(
                    icon,
                    color: isSelected ? primary : Colors.white60,
                    size: 24,
                  ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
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
    return Drawer(
      backgroundColor: darkBg,
      child: Column(
        children: [
          UserDrawerHeader(primary: primary),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerTile(
                  Icons.home_outlined,
                  "Home",
                  () => setState(() => selectedIndex = 0),
                ),
                _walletDrawerTile(),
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
                  child: Divider(color: Colors.white10),
                ),
                _drawerTile(Icons.logout_rounded, "Logout", () async {
                  try {
                    final SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    await prefs.clear();
                    await Get.delete<LoginController>(force: true);
                    await Get.delete<RegisterController>(force: true);
                    Get.offAll(() => const LoginPage(isLogin: true));
                  } catch (e) {
                    print("❌ Logout Error: $e");
                    Get.offAll(() => const LoginPage(isLogin: true));
                  }
                }, iconColor: Colors.redAccent),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// My Wallet — a drawer tile with a live balance badge on the right.
  Widget _walletDrawerTile() {
    return ListTile(
      leading: const Icon(
        Icons.account_balance_wallet_rounded,
        color: Colors.white70,
      ),
      title: const Text(
        "My Wallet",
        style: TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Obx(() {
        if (walletController.isLoading.value &&
            walletController.balance.value == 0) {
          return const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 1.5,
              color: Colors.white54,
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: primary.withOpacity(.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary.withOpacity(.4)),
          ),
          child: Text(
            "₹${walletController.balance.value.toStringAsFixed(0)}",
            style: const TextStyle(
              color: primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      }),
      onTap: () {
        Navigator.pop(context);
        Get.to(() => const WalletScreen());
      },
    );
  }

  Widget _drawerTile(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color iconColor = Colors.white70,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.w500,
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

    // LocationAccuracy.medium can resolve via network/cell-tower positioning
    // on Android, which sometimes lands on a coarse, wrong point (e.g. the
    // city center) instead of the actual GPS fix. Force a real high-accuracy
    // GPS reading instead, with a timeout so it doesn't hang if signal is
    // weak (e.g. indoors).
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.best,
      timeLimit: const Duration(seconds: 15),
    );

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

    // Flipkart/Amazon-style: show the full "Area, City, State – Pincode,
    // Country" label (e.g. "Bodakdev, Ahmedabad, Gujarat – 380054, India")
    // instead of just the bare locality name.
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
class _LocationPickerSheet extends StatefulWidget {
  final Color primary;
  final void Function(String label, String? pincode) onLocationSelected;

  const _LocationPickerSheet({
    required this.primary,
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
        decoration: const BoxDecoration(
          color: Color(0xFF0B2734),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              "Choose your delivery location",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              "Select a location to see product availability and delivery time.",
              style: TextStyle(color: Colors.white54, fontSize: 12),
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
              children: const [
                Expanded(child: Divider(color: Colors.white12)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    "OR",
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ),
                Expanded(child: Divider(color: Colors.white12)),
              ],
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search area, city or pincode",
                hintStyle: const TextStyle(color: Colors.white38),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: _isSearching
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white54,
                          ),
                        ),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(.08),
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
                    const Divider(color: Colors.white12, height: 1),
                itemBuilder: (context, index) {
                  final item = _results[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: Colors.white54,
                    ),
                    title: Text(
                      item['displayName'] ?? item['label'] ?? "",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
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
