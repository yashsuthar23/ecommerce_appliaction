import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/cart_controller.dart';
import '../Controller/featured_controller.dart';
import '../Controller/wishlist_controller.dart';
import '../Model/cart_model.dart';
import '../Model/product_model.dart';
import '../Model/wishlist_model.dart';
import 'cart_screen.dart';
import 'product_details_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class AllPopProduct extends StatefulWidget {
  const AllPopProduct({super.key});

  @override
  State<AllPopProduct> createState() => _AllPopProductState();
}

class _AllPopProductState extends State<AllPopProduct>
    with SingleTickerProviderStateMixin {
  final FeaturedController controller = Get.put(FeaturedController());
  final CartController cartController = Get.find<CartController>();

  // Same WishlistController instance product_details_screen.dart uses —
  // find it if it's already registered, otherwise put it, so wishlist
  // state is always shared/synced app-wide instead of living locally here.
  final WishlistController wishlistController =
  Get.isRegistered<WishlistController>()
      ? Get.find<WishlistController>()
      : Get.put(WishlistController());

  static Color get primary => ThemeController.to.accentColor.value;

  // ------------------------------------------------------------------
  // THEME
  // ------------------------------------------------------------------

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white.withOpacity(.75);
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.08);
  List<Color> _bgGradient = const [
    Color(0xFF081C2C),
    Color(0xFF0D3B45),
    Color(0xFF157A6E),
  ];

  void _refreshTheme(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark == dark) return;
    _isDark = dark;

    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white.withOpacity(.75);
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBorder = Colors.white.withOpacity(.08);
      _fieldBg = Colors.white.withOpacity(.08);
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
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldBg = const Color(0xFFF1FAF8);
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  // ------------------------------------------------------------------
  // SEARCH / FILTER STATE
  // ------------------------------------------------------------------

  // FIX: this field was referenced throughout the file but never declared,
  // which would fail to compile.
  final TextEditingController searchController = TextEditingController();

  String searchText = '';
  String selectedSort = 'Popularity';
  bool filterDiscount = false;
  double minPrice = 0;
  double maxPrice = 100000;

  late AnimationController headerAnimationController;

  @override
  void initState() {
    super.initState();

    headerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    headerAnimationController.forward();

    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (!mounted) return;
    setState(() {
      searchText = searchController.text.toLowerCase().trim();
    });
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    headerAnimationController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------
  // RATING (deterministic pseudo values so cards aren't identical)
  // ------------------------------------------------------------------

  double _ratingFor(Data product) {
    final id = product.id ?? 0;
    const ratings = [4.0, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8];
    return ratings[id % ratings.length];
  }

  int _reviewCountFor(Data product) {
    final id = product.id ?? 0;
    return 120 + ((id * 37) % 4800);
  }

  String _formatReviewCount(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return '$count';
  }

  // ------------------------------------------------------------------
  // FILTERED PRODUCTS
  // ------------------------------------------------------------------

  List<Data> get filteredProducts {
    List<Data> products = List<Data>.from(controller.productList);

    if (searchText.isNotEmpty) {
      products = products.where((product) {
        final name = (product.name ?? '').toLowerCase();
        return name.contains(searchText);
      }).toList();
    }

    products = products.where((product) {
      final price = (product.discountPrice ?? 0).toDouble();
      return price >= minPrice && price <= maxPrice;
    }).toList();

    if (filterDiscount) {
      products = products.where((product) {
        final oldPrice = (product.previousPrice ?? 0).toDouble();
        final newPrice = (product.discountPrice ?? 0).toDouble();
        return oldPrice > 0 && newPrice > 0 && newPrice < oldPrice;
      }).toList();
    }

    double discountOf(Data p) {
      final oldPrice = (p.previousPrice ?? 0).toDouble();
      final newPrice = (p.discountPrice ?? 0).toDouble();
      if (oldPrice <= 0 || newPrice >= oldPrice) return 0;
      return ((oldPrice - newPrice) / oldPrice) * 100;
    }

    switch (selectedSort) {
      case 'Price Low':
        products.sort(
              (a, b) => ((a.discountPrice ?? 0).toDouble())
              .compareTo((b.discountPrice ?? 0).toDouble()),
        );
        break;
      case 'Price High':
        products.sort(
              (a, b) => ((b.discountPrice ?? 0).toDouble())
              .compareTo((a.discountPrice ?? 0).toDouble()),
        );
        break;
      case 'Discount':
        products.sort((a, b) => discountOf(b).compareTo(discountOf(a)));
        break;
      case 'Rating':
        products.sort((a, b) => _ratingFor(b).compareTo(_ratingFor(a)));
        break;
      case 'Popularity':
      default:
        break;
    }

    return products;
  }

  // ------------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAnimatedHeader(),
              _buildSearchBar(),
              _buildFilterRow(),
              _buildActiveFilterBar(),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return _buildShimmer();
                  }

                  final products = filteredProducts;

                  if (products.isEmpty) {
                    return _buildEmptyState();
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 25),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: .60,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _AnimatedProductCard(
                        key: ValueKey(product.id),
                        product: product,
                        cartController: cartController,
                        wishlistController: wishlistController,
                        index: index,
                        rating: _ratingFor(product),
                        reviewCountLabel:
                        _formatReviewCount(_reviewCountFor(product)),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // HEADER
  // ------------------------------------------------------------------

  Widget _buildAnimatedHeader() {
    return AnimatedBuilder(
      animation: headerAnimationController,
      builder: (context, child) {
        final value =
        Curves.easeOutCubic.transform(headerAnimationController.value);
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, -30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 15, 18, 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _cardBorder,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          children: [
            _animatedIconButton(
              icon: Icons.arrow_back_ios_new,
              onTap: () => Get.back(),
            ),
            Expanded(
              child: Center(
                child: Text(
                  'all_products'.tr,
                  style: TextStyle(
                    color: _onBg,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => Get.to(() => const CartScreen()),
              child: Obx(() {
                final count = cartController.totalCount.value;

                return TweenAnimationBuilder<double>(
                  key: ValueKey(count),
                  tween: Tween(begin: .75, end: 1),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            // FIX: always white — this sits on the solid
                            // `primary` teal fill regardless of theme, so
                            // it must not follow _onBg (which turns dark
                            // navy in light mode and becomes unreadable).
                            child: const Icon(
                              Icons.shopping_bag_outlined,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                          if (count > 0)
                            Positioned(
                              right: -6,
                              top: -6,
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey('badge_$count'),
                                tween: Tween(begin: 0, end: 1),
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.elasticOut,
                                builder: (context, value, child) {
                                  return Transform.scale(
                                    scale: value,
                                    child: child,
                                  );
                                },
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
                                  // FIX: always white on the red badge.
                                  child: Text(
                                    '$count',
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
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _animatedIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: .85, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withOpacity(.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: _onBg, size: 18),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // SEARCH
  // ------------------------------------------------------------------

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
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
                cursorColor: primary,
                decoration: InputDecoration(
                  hintText: 'search_products_brands'.tr,
                  hintStyle: TextStyle(color: _onBgFaint, fontSize: 13.5),
                  prefixIcon: Icon(Icons.search, color: _onBgMuted),
                  suffixIcon: searchText.isNotEmpty
                      ? IconButton(
                    onPressed: () => searchController.clear(),
                    icon: Icon(Icons.close, color: _onBgMuted),
                  )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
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
              // FIX: fixed white — same solid-teal contrast issue as above.
              child: const Icon(Icons.tune, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // SORT
  // ------------------------------------------------------------------

  Widget _buildFilterRow() {
    final sortOptions = <String, IconData>{
      'Popularity': Icons.trending_up,
      'Price': selectedSort == 'Price High'
          ? Icons.arrow_downward_rounded
          : Icons.arrow_upward_rounded,
      'Discount': Icons.local_offer_outlined,
      'Rating': Icons.star_border_rounded,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 5),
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

  Widget _sortChip(String title, IconData icon) {
    final isSelected = switch (title) {
      'Popularity' => selectedSort == 'Popularity',
      'Price' => selectedSort == 'Price Low' || selectedSort == 'Price High',
      'Discount' => selectedSort == 'Discount',
      'Rating' => selectedSort == 'Rating',
      _ => false,
    };

    String displayTitle = title;
    if (title == 'Price') {
      if (selectedSort == 'Price High') {
        displayTitle = 'Price: High to Low';
      } else if (selectedSort == 'Price Low') {
        displayTitle = 'Price: Low to High';
      }
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          switch (title) {
            case 'Popularity':
              selectedSort = 'Popularity';
              break;
            case 'Price':
              selectedSort =
              selectedSort == 'Price Low' ? 'Price High' : 'Price Low';
              break;
            case 'Discount':
              selectedSort = 'Discount';
              break;
            case 'Rating':
              selectedSort = 'Rating';
              break;
          }
        });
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
            Icon(icon, size: 15, color: isSelected ? primary : _onBgMuted),
            const SizedBox(width: 5),
            Text(
              displayTitle,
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

  // ------------------------------------------------------------------
  // ACTIVE FILTERS
  // ------------------------------------------------------------------

  Widget _buildActiveFilterBar() {
    final hasActive = filterDiscount || maxPrice < 100000;
    if (!hasActive) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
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
              label: 'Under \$${maxPrice.toInt()}',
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

  // ------------------------------------------------------------------
  // FILTER SHEET
  // ------------------------------------------------------------------

  void _showFilterSheet() {
    double tempMaxPrice = maxPrice;
    bool tempDiscount = filterDiscount;

    // FIX: adapt to the current theme instead of a hardcoded dark color.
    final sheetBg = _isDark ? const Color(0xFF0B2535) : Colors.white;
    final sheetOnBg = _isDark ? Colors.white : const Color(0xFF0B2530);
    final sheetMuted = _isDark ? Colors.white38 : const Color(0xFF8FA8AB);

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius:
              const BorderRadius.vertical(top: Radius.circular(28)),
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
                      color: sheetMuted,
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
                  'Maximum Price: \$${tempMaxPrice.toInt()}',
                  style: TextStyle(color: sheetOnBg, fontSize: 15),
                ),
                Slider(
                  // FIX: clamp so the value can never fall outside the
                  // slider's [100, 100000] range and trigger an assertion.
                  value: tempMaxPrice.clamp(100, 100000),
                  min: 100,
                  max: 100000,
                  divisions: 100,
                  activeColor: primary,
                  inactiveColor: sheetMuted,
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
                      elevation: 0,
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
                    // FIX: fixed white — this button is always filled with
                    // solid `primary`, so it must not track theme color.
                    child: Text(
                      'apply_filter'.tr,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                // FIX: keep the sheet clear of the keyboard.
                SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
              ],
            ),
          );
        },
      ),
      // FIX: required for the sheet to resize above the keyboard and to
      // respect its intrinsic (mainAxisSize.min) height.
      isScrollControlled: true,
    );
  }

  // ------------------------------------------------------------------
  // SHIMMER
  // ------------------------------------------------------------------

  Widget _buildShimmer() {
    return GridView.builder(
      padding: const EdgeInsets.all(18),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: .60,
      ),
      itemCount: 6,
      itemBuilder: (_, index) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: .5, end: 1),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            return Opacity(opacity: value, child: child);
          },
          child: Container(
            decoration: BoxDecoration(
              color: _isDark
                  ? Colors.white.withOpacity(.08)
                  : const Color(0xFFB7D3CF),
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // EMPTY
  // ------------------------------------------------------------------

  Widget _buildEmptyState() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: .7, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, color: _onBgFainter, size: 70),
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
      ),
    );
  }
}

// ======================================================================
// PRODUCT CARD
// ======================================================================

class _AnimatedProductCard extends StatefulWidget {
  final Data product;
  final CartController cartController;
  final WishlistController wishlistController;
  final int index;
  final double rating;
  final String reviewCountLabel;

  const _AnimatedProductCard({
    super.key,
    required this.product,
    required this.cartController,
    required this.wishlistController,
    required this.index,
    required this.rating,
    required this.reviewCountLabel,
  });

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard>
    with SingleTickerProviderStateMixin {
  static Color get primary => ThemeController.to.accentColor.value;

  late AnimationController animationController;

  bool isPressed = false;

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400 + (widget.index * 80)),
    );

    Future.delayed(Duration(milliseconds: widget.index * 70), () {
      if (mounted) {
        animationController.forward();
      }
    });
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  double get discountPercentage {
    final oldPrice = (widget.product.previousPrice ?? 0).toDouble();
    final newPrice = (widget.product.discountPrice ?? 0).toDouble();

    if (oldPrice <= 0 || newPrice <= 0 || newPrice >= oldPrice) {
      return 0;
    }
    return ((oldPrice - newPrice) / oldPrice) * 100;
  }

  bool get isBestseller => widget.rating >= 4.5;

  @override
  Widget build(BuildContext context) {
    // Card now follows the app theme instead of staying pinned to dark.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBackground = isDark ? const Color(0xFF102A38) : Colors.white;
    final cardImageBackground =
    isDark ? const Color(0xFF0B202D) : const Color(0xFFF1FAF8);
    final cardBorder =
    isDark ? Colors.white.withOpacity(.08) : const Color(0xFFD8EDEA);
    final nameColor = isDark ? Colors.white : const Color(0xFF0B2530);
    final reviewCountColor =
    isDark ? Colors.white54 : const Color(0xFF6B8A8E);
    final mutedColor = isDark ? Colors.white38 : const Color(0xFF8FA8AB);

    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        final value = Curves.easeOutBack.transform(animationController.value);
        return Opacity(
          opacity: animationController.value,
          child: Transform.translate(
            offset: Offset(0, 35 * (1 - animationController.value)),
            child: Transform.scale(scale: .90 + (.10 * value), child: child),
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => isPressed = true),
        onTapCancel: () => setState(() => isPressed = false),
        onTapUp: (_) {
          setState(() => isPressed = false);
          Get.to(() => ProductDetailsScreen(productId: widget.product.id ?? 0));
        },
        child: AnimatedScale(
          scale: isPressed ? .96 : 1,
          duration: const Duration(milliseconds: 100),
          child: Container(
            decoration: BoxDecoration(
              color: cardBackground,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: cardBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? .18 : .06),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      _buildProductImage(cardImageBackground),
                      if (discountPercentage > 0)
                        Positioned(
                          left: 10,
                          top: 10,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.elasticOut,
                            builder: (context, value, child) {
                              return Transform.scale(
                                scale: value,
                                child: child,
                              );
                            },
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
                                '${discountPercentage.round()}% OFF',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        )
                      else if (isBestseller)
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
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: .3,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Obx(() {
                          final id = widget.product.id ?? 0;
                          final isSaved = widget.wishlistController.wishlist
                              .any((item) => item.id == id);

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (isSaved) {
                                widget.wishlistController.wishlist
                                    .removeWhere((item) => item.id == id);
                              } else {
                                widget.wishlistController.wishlist.add(
                                  WishlistItem(
                                    wishlistId: 0,
                                    id: id,
                                    categoryId: 0,
                                    name: widget.product.name ?? '',
                                    slug: widget.product.slug ?? '',
                                    sku: '',
                                    tags: null,
                                    video: null,
                                    sortDetails: '',
                                    details: '',
                                    photo: widget.product.photo ?? '',
                                    discountPrice:
                                    widget.product.discountPrice ?? 0,
                                    previousPrice: 0,
                                    stock: 1,
                                    thumbnail: widget.product.photo ?? '',
                                  ),
                                );

                                Get.snackbar(
                                  'added_to_wishlist'.tr,
                                  '${widget.product.name} added to wishlist',
                                  backgroundColor: primary,
                                  colorText: Colors.white,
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
                                return Transform.scale(
                                  scale: scale,
                                  child: child,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color:
                                  const Color(0xFF07151F).withOpacity(.85),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(.10),
                                  ),
                                ),
                                child: Icon(
                                  isSaved
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isSaved
                                      ? Colors.redAccent
                                      : Colors.white,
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: nameColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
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
                                  widget.rating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.star,
                                  color: Colors.white,
                                  size: 10,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '(${widget.reviewCountLabel})',
                            style: TextStyle(
                              color: reviewCountColor,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(child: _buildPrice(mutedColor)),
                          _buildCartButton(),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: mutedColor,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'free_delivery'.tr,
                            style: TextStyle(
                              color: mutedColor,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // PRODUCT IMAGE
  // ------------------------------------------------------------------

  Widget _buildProductImage(Color cardImageBackground) {
    final photo = widget.product.photo ?? '';

    // FIX: guard against a blank photo URL — Image.network('') throws.
    if (photo.trim().isEmpty) {
      return _imagePlaceholder(cardImageBackground);
    }

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.network(
          photo,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return AnimatedOpacity(
                opacity: 1,
                duration: const Duration(milliseconds: 350),
                child: child,
              );
            }
            return Container(
              color: cardImageBackground,
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primary,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _imagePlaceholder(cardImageBackground);
          },
        ),
      ),
    );
  }

  Widget _imagePlaceholder(Color cardImageBackground) {
    return Container(
      color: cardImageBackground,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white38,
          size: 40,
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // PRICE
  // ------------------------------------------------------------------

  Widget _buildPrice(Color mutedColor) {
    final price = (widget.product.discountPrice ?? 0).toDouble();
    final oldPrice = (widget.product.previousPrice ?? 0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '\$${price.toStringAsFixed(0)}',
              style: TextStyle(
                color: primary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (discountPercentage > 0) ...[
              const SizedBox(width: 5),
              Text(
                '${discountPercentage.round()}% off',
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        if (oldPrice > price)
          Text(
            '\$${oldPrice.toStringAsFixed(0)}',
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }

  // ------------------------------------------------------------------
  // CART BUTTON
  // ------------------------------------------------------------------

  Widget _buildCartButton() {
    return Obx(() {
      final cartItem = widget.cartController.cartItems.firstWhereOrNull(
            (item) => item.itemId == widget.product.id,
      );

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
              behavior: HitTestBehavior.opaque,
              onTap: () {
                widget.cartController.addToCart(
                  CartItem(
                    cartId: 0,
                    itemId: widget.product.id ?? 0,
                    qty: 1,
                    name: widget.product.name ?? '',
                    slug: widget.product.slug ?? '',
                    photo: widget.product.photo ?? '',
                    discountPrice: widget.product.discountPrice ?? 0,
                    previousPrice:
                    (widget.product.previousPrice ?? 0).toDouble(),
                    gstRate: widget.product.gstRate ?? 18.0,
                    attributes: const [],
                  ),
                );

                Get.snackbar(
                  'added_to_cart'.tr,
                  '${widget.product.name} added to cart',
                  backgroundColor: primary,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.TOP,
                  margin: const EdgeInsets.all(12),
                  borderRadius: 14,
                  duration: const Duration(seconds: 1),
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                  if (qty > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('qty_$qty'),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(scale: value, child: child);
                        },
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
                          child: Text(
                            '$qty',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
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
    });
  }
}