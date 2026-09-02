import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/cart_controller.dart';
import '../Controller/wishlist_controller.dart';
import '../Model/cart_model.dart';
import '../Model/wishlist_model.dart';
import '../controller/product_controller.dart';
import 'cart_screen.dart';
import 'product_details_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class AllProductsScreen extends StatefulWidget {
  const AllProductsScreen({super.key});

  @override
  State<AllProductsScreen> createState() => _AllProductsScreenState();
}

class _AllProductsScreenState extends State<AllProductsScreen>
    with SingleTickerProviderStateMixin {
  final ProductController productController =
  Get.isRegistered<ProductController>()
      ? Get.find<ProductController>()
      : Get.put(ProductController());

  final CartController cartController = Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController());

  // Same WishlistController instance product_details_screen.dart uses —
  // find it if it's already registered, otherwise put it, so wishlist
  // state is shared/synced app-wide instead of living locally here.
  final WishlistController wishlistController =
  Get.isRegistered<WishlistController>()
      ? Get.find<WishlistController>()
      : Get.put(WishlistController());

  static Color get primary => ThemeController.to.accentColor.value;

  // Fixed color for text/icons drawn on top of solid, saturated
  // backgrounds (teal buttons, red/amber badges, the black wishlist
  // circle, snackbars). These backgrounds don't change with theme,
  // so their foreground shouldn't either — always white for contrast.
  static const Color onSolid = Colors.white;

  // ---- Theme-adaptive colors (only used on transparent/glass panels
  // that sit directly over the page gradient, where contrast actually
  // needs to flip between light and dark mode) ----
  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white.withOpacity(.75);
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.10);
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.08);
  Color _sheetBg = const Color(0xFF0B2535);
  List<Color> _bgGradient = const [
    Color(0xFF081C2C),
    Color(0xFF0D3B45),
    Color(0xFF157A6E),
  ];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white.withOpacity(.75);
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.10);
      _cardBorder = Colors.white.withOpacity(.08);
      _fieldBg = Colors.white.withOpacity(.08);
      _sheetBg = const Color(0xFF0B2535);
      _bgGradient = const [
        Color(0xFF081C2C),
        Color(0xFF0D3B45),
        Color(0xFF157A6E),
      ];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldBg = const Color(0xFFF1FAF8);
      _sheetBg = Colors.white;
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  final TextEditingController searchController = TextEditingController();

  String searchText = "";
  String selectedSort = "Popularity";
  bool filterDiscount = false;
  double maxPrice = 100000;

  // Fades + slides the header in on first build, same feel as AllPopProduct.
  late AnimationController headerAnimationController;

  @override
  void initState() {
    super.initState();

    headerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    headerAnimationController.forward();

    searchController.addListener(() {
      setState(() {
        searchText = searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    headerAnimationController.dispose();
    super.dispose();
  }

  // Deterministic pseudo rating/review-count per product so cards don't
  // all look identical. Purely cosmetic — swap for real data once the
  // product model exposes rating/review fields.
  double _ratingFor(dynamic product) {
    final id = (product.id ?? 0) as int;
    final ratings = [4.0, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8];
    return ratings[id % ratings.length];
  }

  int _reviewCountFor(dynamic product) {
    final id = (product.id ?? 0) as int;
    return 120 + ((id * 37) % 4800);
  }

  String _formatReviewCount(int count) {
    if (count >= 1000) return "${(count / 1000).toStringAsFixed(1)}k";
    return "$count";
  }

  double _discountOf(dynamic product) {
    final oldPrice = ((product.previousPrice ?? 0) as num).toDouble();
    final newPrice = ((product.discountPrice ?? 0) as num).toDouble();
    if (oldPrice <= 0 || newPrice >= oldPrice) return 0;
    return ((oldPrice - newPrice) / oldPrice) * 100;
  }

  List<dynamic> get filteredProducts {
    List<dynamic> products = List<dynamic>.from(productController.productList);

    if (searchText.isNotEmpty) {
      products = products.where((p) {
        final name = (p.name ?? "").toString().toLowerCase();
        return name.contains(searchText);
      }).toList();
    }

    products = products.where((p) {
      final price = ((p.discountPrice ?? 0) as num).toDouble();
      return price <= maxPrice;
    }).toList();

    if (filterDiscount) {
      products = products.where((p) => _discountOf(p) > 0).toList();
    }

    if (selectedSort == "Price Low") {
      products.sort(
            (a, b) => ((a.discountPrice ?? 0) as num).compareTo(
          (b.discountPrice ?? 0) as num,
        ),
      );
    } else if (selectedSort == "Price High") {
      products.sort(
            (a, b) => ((b.discountPrice ?? 0) as num).compareTo(
          (a.discountPrice ?? 0) as num,
        ),
      );
    } else if (selectedSort == "Discount") {
      products.sort((a, b) => _discountOf(b).compareTo(_discountOf(a)));
    } else if (selectedSort == "Rating") {
      products.sort((a, b) => _ratingFor(b).compareTo(_ratingFor(a)));
    }

    return products;
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// TOP BACKGROUND DECORATION
              Positioned(
                top: -100,
                right: -80,
                child: Container(
                  height: 250,
                  width: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _onBg.withOpacity(.05),
                  ),
                ),
              ),

              /// BOTTOM BACKGROUND DECORATION
              Positioned(
                bottom: -120,
                left: -100,
                child: Container(
                  height: 280,
                  width: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _cardBorder,
                  ),
                ),
              ),

              /// MAIN LAYOUT FRAME
              Column(
                children: [
                  /// STATIC HEADER WITH REACTIVE BADGE ONLY (fades + slides
                  /// in on first build)
                  AnimatedBuilder(
                    animation: headerAnimationController,
                    builder: (context, child) {
                      final value = Curves.easeOutCubic.transform(
                        headerAnimationController.value,
                      );
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, -30 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => Get.back(),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: primary.withOpacity(.20),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              // Sits on a light teal tint, not a solid
                              // color — keep adaptive so it stays legible
                              // over both light and dark tints.
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                color: _onBg,
                                size: 18,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                'all_products'.tr,
                                style: TextStyle(
                                  color: _onBg,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              GestureDetector(
                                onTap: () => Get.to(() => const CartScreen()),
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  // Solid teal in both themes — fixed white.
                                  child: const Icon(
                                    Icons.shopping_bag_outlined,
                                    color: onSolid,
                                  ),
                                ),
                              ),
                              Obx(
                                    () => cartController.totalCount.value > 0
                                    ? Positioned(
                                  right: -6,
                                  top: -6,
                                  child: Container(
                                    height: 20,
                                    width: 20,
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: _isDark
                                            ? const Color(0xFF0D3B45)
                                            : Colors.white,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        cartController.totalCount.value
                                            .toString(),
                                        // Solid red circle — fixed white.
                                        style: const TextStyle(
                                          color: onSolid,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                    : const SizedBox(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// SEARCH BAR
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            height: 52,
                            decoration: BoxDecoration(
                              color: _fieldBg,
                              borderRadius: BorderRadius.circular(17),
                              border: Border.all(
                                color: searchText.isNotEmpty
                                    ? primary.withOpacity(.6)
                                    : _cardBorder,
                              ),
                            ),
                            child: TextField(
                              controller: searchController,
                              style: TextStyle(color: _onBg),
                              decoration: InputDecoration(
                                hintText: 'search_products_brands'.tr,
                                hintStyle: TextStyle(
                                  color: _onBgFaint,
                                  fontSize: 13.5,
                                ),
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: _onBgMuted,
                                ),
                                suffixIcon: searchText.isNotEmpty
                                    ? IconButton(
                                  onPressed: () =>
                                      searchController.clear(),
                                  icon: Icon(
                                    Icons.close,
                                    color: _onBgMuted,
                                  ),
                                )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: _showFilterSheet,
                          child: Container(
                            height: 52,
                            width: 52,
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(17),
                            ),
                            // Solid teal in both themes — fixed white.
                            child: const Icon(Icons.tune, color: onSolid),
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// SORT ROW (Flipkart-style scrollable chips)
                  _buildSortRow(),

                  /// ACTIVE FILTER PILLS
                  _buildActiveFilterBar(),

                  const SizedBox(height: 4),

                  /// ISOLATED REACTIVE PRODUCTS BODY
                  Expanded(
                    child: Obx(() {
                      if (productController.isLoading.value) {
                        return Center(
                          child: CircularProgressIndicator(color: primary),
                        );
                      }

                      if (productController.productList.isEmpty) {
                        return Center(
                          child: Text(
                            'no_products_available'.tr,
                            style: TextStyle(color: _onBgMuted, fontSize: 16),
                          ),
                        );
                      }

                      final products = filteredProducts;

                      if (products.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                color: _onBgFainter,
                                size: 70,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                'no_products_found'.tr,
                                style: TextStyle(
                                  color: _onBgMuted,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
                        physics: const BouncingScrollPhysics(),
                        itemCount: products.length,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: 0.60,
                        ),
                        itemBuilder: (context, index) {
                          final product = products[index];
                          return _AnimatedProductCard(
                            key: ValueKey(product.id ?? index),
                            index: index,
                            child: _buildProductCard(product),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // SORT ROW
  // ----------------------------------------------------------

  Widget _buildSortRow() {
    final sortOptions = <String, IconData?>{
      "Popularity": Icons.trending_up,
      "Price": selectedSort == "Price High"
          ? Icons.arrow_downward_rounded
          : Icons.arrow_upward_rounded,
      "Discount": Icons.local_offer_outlined,
      "Rating": Icons.star_border_rounded,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 5),
      child: SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          children: [
            for (final entry in sortOptions.entries) ...[
              _sortChip(entry.key, entry.value),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sortChip(String title, IconData? icon) {
    final isSelected = switch (title) {
      "Popularity" => selectedSort == "Popularity",
      "Price" => selectedSort == "Price Low" || selectedSort == "Price High",
      "Discount" => selectedSort == "Discount",
      "Rating" => selectedSort == "Rating",
      _ => false,
    };

    return GestureDetector(
      onTap: () {
        if (title == "Popularity") {
          setState(() => selectedSort = "Popularity");
        } else if (title == "Price") {
          // Toggle directly between Low->High and High->Low, no bottom sheet
          setState(() {
            selectedSort = selectedSort == "Price Low"
                ? "Price High"
                : "Price Low";
          });
        } else if (title == "Discount") {
          setState(() => selectedSort = "Discount");
        } else if (title == "Rating") {
          setState(() => selectedSort = "Rating");
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primary.withOpacity(.18) : _cardBorder,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary.withOpacity(.5) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: isSelected ? primary : _onBgMuted),
              const SizedBox(width: 5),
            ],
            Text(
              title == "Price" && selectedSort == "Price High"
                  ? "Price: High to Low"
                  : title == "Price" && selectedSort == "Price Low"
                  ? "Price: Low to High"
                  : title,
              style: TextStyle(
                color: isSelected ? _onBg : _onBgMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveFilterBar() {
    final hasActive = filterDiscount || maxPrice < 100000;
    if (!hasActive) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (filterDiscount)
            _activePill(
              label: 'discounted'.tr,
              onClear: () => setState(() => filterDiscount = false),
            ),
          if (maxPrice < 100000)
            _activePill(
              label: "Under \$${maxPrice.toInt()}",
              onClear: () => setState(() => maxPrice = 100000),
            ),
        ],
      ),
    );
  }

  Widget _activePill({required String label, required VoidCallback onClear}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: primary.withOpacity(.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: _onBg,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onClear,
            child: Icon(Icons.close, color: _onBgMuted, size: 13),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // FILTER SHEET
  // ----------------------------------------------------------

  void _showFilterSheet() {
    double tempMaxPrice = maxPrice;
    bool tempDiscount = filterDiscount;

    // Snapshot the current theme colors so the sheet matches whatever
    // mode the screen was in when opened.
    final sheetBg = _sheetBg;
    final sheetOnBg = _onBg;
    final sheetOnBgFainter = _onBgFainter;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: sheetOnBgFainter,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'filter_products'.tr,
                  style: TextStyle(
                    color: sheetOnBg,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  "Maximum Price: \$${tempMaxPrice.toInt()}",
                  style: TextStyle(color: sheetOnBg, fontSize: 15),
                ),
                Slider(
                  value: tempMaxPrice,
                  min: 100,
                  max: 100000,
                  divisions: 100,
                  activeColor: primary,
                  inactiveColor: sheetOnBgFainter,
                  onChanged: (value) {
                    setSheetState(() => tempMaxPrice = value);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'discounted_products_only'.tr,
                    style: TextStyle(color: sheetOnBg),
                  ),
                  value: tempDiscount,
                  activeColor: primary,
                  onChanged: (value) {
                    setSheetState(() => tempDiscount = value);
                  },
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () {
                      setState(() {
                        maxPrice = tempMaxPrice;
                        filterDiscount = tempDiscount;
                      });
                      Get.back();
                    },
                    // Solid teal button — fixed white.
                    child: Text(
                      'apply_filter'.tr,
                      style: TextStyle(
                        color: onSolid,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ----------------------------------------------------------
  // PRODUCT CARD
  // ----------------------------------------------------------

  Widget _buildProductCard(dynamic product) {
    final rating = _ratingFor(product);
    final reviewLabel = _formatReviewCount(_reviewCountFor(product));
    final discountPercentage = _discountOf(product);
    final isBestseller = rating >= 4.5;
    final int id = (product.id ?? 0) as int;

    return _PressScaleButton(
      onTap: () {
        Get.to(() => ProductDetailsScreen(productId: product.id ?? 0));
      },
      child: Container(
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: _cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// PRODUCT IMAGE
            Expanded(
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(23),
                      ),
                      color: Colors.black12,
                    ),
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(23),
                      ),
                      child: Image.network(
                        product.photo ?? '',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (_, __, ___) => const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.white38,
                            size: 32,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Discount badge (top-left) — solid red, fixed white text.
                  if (discountPercentage > 0)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          "${discountPercentage.round()}% OFF",
                          style: const TextStyle(
                            color: onSolid,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    )
                  else if (isBestseller)
                  // Bestseller tag only shows where the discount badge
                  // would otherwise be, so they never clash. Solid
                  // amber, fixed white text.
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade700,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          'bestseller'.tr,
                          style: TextStyle(
                            color: onSolid,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: .3,
                          ),
                        ),
                      ),
                    ),

                  // Wishlist heart (top-right) — reads/writes the same
                  // WishlistController used on the product details screen.
                  // Sits on a fixed translucent-black circle, so keep the
                  // icon fixed white (red when saved) regardless of theme.
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Obx(() {
                      final isSaved = wishlistController.wishlist.any(
                            (e) => e.id == id,
                      );

                      return GestureDetector(
                        onTap: () {
                          if (isSaved) {
                            wishlistController.wishlist.removeWhere(
                                  (e) => e.id == id,
                            );
                          } else {
                            wishlistController.wishlist.add(
                              WishlistItem(
                                wishlistId: 0,
                                id: id,
                                categoryId: 0,
                                name: product.name ?? '',
                                slug: product.slug ?? '',
                                sku: '',
                                tags: null,
                                video: null,
                                sortDetails: '',
                                details: '',
                                photo: product.photo ?? '',
                                discountPrice:
                                ((product.discountPrice ?? 0) as num)
                                    .toDouble(),
                                previousPrice: 0,
                                stock: 1,
                                thumbnail: product.photo ?? '',
                              ),
                            );

                            Get.snackbar(
                              'added_to_wishlist'.tr,
                              "${product.name} added to wishlist",
                              backgroundColor: primary,
                              colorText: onSolid,
                              snackPosition: SnackPosition.TOP,
                              margin: const EdgeInsets.all(12),
                              borderRadius: 14,
                              duration: const Duration(seconds: 1),
                            );
                          }
                        },
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(isSaved),
                          tween: Tween(begin: .6, end: 1),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.elasticOut,
                          builder: (context, scale, child) {
                            return Transform.scale(scale: scale, child: child);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(.35),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isSaved ? Icons.favorite : Icons.favorite_border,
                              color: isSaved ? Colors.redAccent : onSolid,
                              size: 15,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            /// DESCRIPTION DETAILS
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _onBg,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Rating badge, Flipkart-style teal pill + review count.
                  // Solid teal pill — fixed white text/star.
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: onSolid,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(Icons.star, color: onSolid, size: 10),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "($reviewLabel)",
                        style: TextStyle(color: _onBgFaint, fontSize: 10.5),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Price + Cart
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Flexible(
                                  child: Text(
                                    "\$${product.discountPrice ?? 0}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: primary,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                if (discountPercentage > 0) ...[
                                  const SizedBox(width: 5),
                                  Text(
                                    "${discountPercentage.round()}% off",
                                    style: const TextStyle(
                                      color: Colors.greenAccent,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (((product.previousPrice ?? 0) as num) >
                                ((product.discountPrice ?? 0) as num))
                              Text(
                                "\$${product.previousPrice}",
                                style: TextStyle(
                                  color: _onBgFainter,
                                  fontSize: 11,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Obx(() {
                        final cartItem = cartController.cartItems
                            .firstWhereOrNull((e) => e.itemId == product.id);
                        final qty = cartItem?.qty ?? 0;

                        return TweenAnimationBuilder<double>(
                          key: ValueKey(qty),
                          tween: Tween(begin: .8, end: 1),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.elasticOut,
                          builder: (context, scale, child) {
                            return Transform.scale(
                              scale: scale,
                              child: GestureDetector(
                                onTap: () {
                                  cartController.addToCart(
                                    CartItem(
                                      cartId: 0,
                                      itemId: product.id ?? 0,
                                      qty: 1,
                                      name: product.name ?? '',
                                      slug: product.slug ?? '',
                                      photo: product.photo ?? '',
                                      discountPrice: product.discountPrice ?? 0,
                                      previousPrice: product.previousPrice ?? 0,
                                      gstRate: product.gstRate ?? 18.0,
                                      attributes: const [],
                                    ),
                                  );

                                  Get.snackbar(
                                    'success'.tr,
                                    "${product.name} added to cart",
                                    snackPosition: SnackPosition.TOP,
                                    backgroundColor: primary,
                                    colorText: onSolid,
                                    margin: const EdgeInsets.all(15),
                                    duration: const Duration(seconds: 2),
                                  );
                                },
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      height: 38,
                                      width: 38,
                                      decoration: BoxDecoration(
                                        color: primary,
                                        shape: BoxShape.circle,
                                      ),
                                      // Solid teal — fixed white.
                                      child: const Icon(
                                        Icons.shopping_cart_outlined,
                                        color: onSolid,
                                        size: 18,
                                      ),
                                    ),
                                    if (qty > 0)
                                      Positioned(
                                        right: -4,
                                        top: -4,
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          constraints: const BoxConstraints(
                                            minWidth: 16,
                                            minHeight: 16,
                                          ),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          // Solid red — fixed white.
                                          child: Text(
                                            "$qty",
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              color: onSolid,
                                              fontSize: 9,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Delivery line, Amazon-style
                  Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        color: _onBgFainter,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'free_delivery'.tr,
                        style: TextStyle(color: _onBgFainter, fontSize: 10.5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Wraps a grid item with a staggered pop-in — fades, slides up, and
/// scales in, with each card's start delayed a little more than the one
/// before it (based on its grid index), same feel as AllPopProduct.
/// ---------------------------------------------------------------------
class _AnimatedProductCard extends StatefulWidget {
  final Widget child;
  final int index;

  const _AnimatedProductCard({
    super.key,
    required this.child,
    required this.index,
  });

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + (widget.index * 80)),
    );

    Future.delayed(Duration(milliseconds: widget.index * 70), () {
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
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = Curves.easeOutBack.transform(_controller.value);
        return Opacity(
          opacity: _controller.value,
          child: Transform.translate(
            offset: Offset(0, 35 * (1 - _controller.value)),
            child: Transform.scale(scale: .90 + (.10 * value), child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// ---------------------------------------------------------------------
/// Reusable press-scale wrapper — scales down slightly on tap-down and
/// springs back on tap-up/cancel, same feel as the Add To Cart / Buy Now
/// buttons on the product details screen.
/// ---------------------------------------------------------------------
class _PressScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  const _PressScaleButton({
    required this.child,
    required this.onTap,
    this.scaleDown = 0.96,
  });

  @override
  State<_PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<_PressScaleButton> {
  double _scale = 1.0;

  void _setPressed(bool pressed) {
    if (widget.onTap == null) return;
    setState(() => _scale = pressed ? widget.scaleDown : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}