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

  static const Color primary = Color(0xFF18C5B5);

  final TextEditingController searchController = TextEditingController();

  String searchText = "";
  String selectedSort = "Popularity";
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
  // all look identical (Amazon/Flipkart never show the exact same rating
  // on every card). Purely cosmetic — swap for real data when available.
  double _ratingFor(Data product) {
    final id = product.id ?? 0;
    final ratings = [4.0, 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 4.7, 4.8];
    return ratings[id % ratings.length];
  }

  int _reviewCountFor(Data product) {
    final id = product.id ?? 0;
    return 120 + ((id * 37) % 4800);
  }

  String _formatReviewCount(int count) {
    if (count >= 1000) {
      return "${(count / 1000).toStringAsFixed(1)}k";
    }
    return "$count";
  }

  List<Data> get filteredProducts {
    List<Data> products = List<Data>.from(controller.productList);

    // Search
    if (searchText.isNotEmpty) {
      products = products.where((product) {
        final name = (product.name ?? "").toLowerCase();
        return name.contains(searchText);
      }).toList();
    }

    // Price filter
    products = products.where((product) {
      final price = (product.discountPrice ?? 0).toDouble();
      return price >= minPrice && price <= maxPrice;
    }).toList();

    // Discount filter
    if (filterDiscount) {
      products = products.where((product) {
        final oldPrice = (product.previousPrice ?? 0).toDouble();
        final newPrice = (product.discountPrice ?? 0).toDouble();

        return oldPrice > newPrice && oldPrice > 0;
      }).toList();
    }

    double discountOf(Data p) {
      final oldPrice = (p.previousPrice ?? 0).toDouble();
      final newPrice = (p.discountPrice ?? 0).toDouble();
      if (oldPrice <= 0 || newPrice >= oldPrice) return 0;
      return ((oldPrice - newPrice) / oldPrice) * 100;
    }

    // Sort
    if (selectedSort == "Price Low") {
      products.sort(
        (a, b) => ((a.discountPrice ?? 0).toDouble()).compareTo(
          (b.discountPrice ?? 0).toDouble(),
        ),
      );
    } else if (selectedSort == "Price High") {
      products.sort(
        (a, b) => ((b.discountPrice ?? 0).toDouble()).compareTo(
          (a.discountPrice ?? 0).toDouble(),
        ),
      );
    } else if (selectedSort == "Discount") {
      products.sort((a, b) => discountOf(b).compareTo(discountOf(a)));
    } else if (selectedSort == "Rating") {
      products.sort((a, b) => _ratingFor(b).compareTo(_ratingFor(a)));
    }

    return products;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF081C2C), Color(0xFF0D3B45), Color(0xFF157A6E)],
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
                          childAspectRatio: 0.60,
                        ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return _AnimatedProductCard(
                        key: ValueKey(products[index].id),
                        product: products[index],
                        cartController: cartController,
                        index: index,
                        rating: _ratingFor(products[index]),
                        reviewCountLabel: _formatReviewCount(
                          _reviewCountFor(products[index]),
                        ),
                        wishlistController: wishlistController,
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

  // ----------------------------------------------------------
  // HEADER
  // ----------------------------------------------------------

  Widget _buildAnimatedHeader() {
    return AnimatedBuilder(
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
        margin: const EdgeInsets.fromLTRB(18, 15, 18, 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.08),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(.08)),
        ),
        child: Row(
          children: [
            _animatedIconButton(
              icon: Icons.arrow_back_ios_new,
              onTap: () => Get.back(),
            ),

            const Expanded(
              child: Center(
                child: Text(
                  "All Products",
                  style: TextStyle(
                    color: Colors.white,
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
                  tween: Tween(begin: 0.75, end: 1),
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
                                key: ValueKey("badge_$count"),
                                tween: Tween(begin: 0.0, end: 1.0),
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
                                  child: Text(
                                    "$count",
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
        tween: Tween(begin: 0.85, end: 1),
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
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // SEARCH
  // ----------------------------------------------------------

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
                color: Colors.white.withOpacity(.09),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(
                  color: searchText.isNotEmpty
                      ? primary.withOpacity(.6)
                      : Colors.white.withOpacity(.08),
                ),
              ),
              child: TextField(
                controller: searchController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search products, brands and more",
                  hintStyle: const TextStyle(
                    color: Colors.white54,
                    fontSize: 13.5,
                  ),
                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                  suffixIcon: searchText.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            searchController.clear();
                          },
                          icon: const Icon(Icons.close, color: Colors.white70),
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
              child: const Icon(Icons.tune, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // SORT (Flipkart-style scrollable chip row)
  // ----------------------------------------------------------

  Widget _buildFilterRow() {
    final sortOptions = <String, IconData?>{
      "Popularity": Icons.trending_up,
      "Price": selectedSort == "Price High"
          ? Icons.arrow_downward_rounded
          : Icons.arrow_upward_rounded,
      "Discount": Icons.local_offer_outlined,
      "Rating": Icons.star_border_rounded,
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
          setState(() {
            selectedSort = "Popularity";
          });
        } else if (title == "Price") {
          // Toggle directly between Low->High and High->Low, no bottom sheet
          setState(() {
            selectedSort = selectedSort == "Price Low"
                ? "Price High"
                : "Price Low";
          });
        } else if (title == "Discount") {
          setState(() {
            selectedSort = "Discount";
          });
        } else if (title == "Rating") {
          setState(() {
            selectedSort = "Rating";
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? primary.withOpacity(.18)
              : Colors.white.withOpacity(.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary.withOpacity(.5) : Colors.transparent,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 15,
                color: isSelected ? primary : Colors.white70,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              title == "Price" && selectedSort == "Price High"
                  ? "Price: High to Low"
                  : title == "Price" && selectedSort == "Price Low"
                  ? "Price: Low to High"
                  : title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Small Amazon/Flipkart-style bar showing active filters as removable pills.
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
              label: "Discounted",
              onClear: () => setState(() => filterDiscount = false),
            ),
          if (maxPrice < 100000)
            _activePill(
              label: "Under ₹${maxPrice.toInt()}",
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
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onClear,
            child: const Icon(Icons.close, color: Colors.white70, size: 13),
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

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: const EdgeInsets.all(22),
            decoration: const BoxDecoration(
              color: Color(0xFF0B2535),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  "Filter Products",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  "Maximum Price: ₹${tempMaxPrice.toInt()}",
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),

                Slider(
                  value: tempMaxPrice,
                  min: 100,
                  max: 100000,
                  divisions: 100,
                  activeColor: primary,
                  inactiveColor: Colors.white24,
                  onChanged: (value) {
                    setSheetState(() {
                      tempMaxPrice = value;
                    });
                  },
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    "Discounted Products Only",
                    style: TextStyle(color: Colors.white),
                  ),
                  value: tempDiscount,
                  activeColor: primary,
                  onChanged: (value) {
                    setSheetState(() {
                      tempDiscount = value;
                    });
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
                    child: const Text(
                      "Apply Filter",
                      style: TextStyle(
                        color: Colors.white,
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
  // SHIMMER
  // ----------------------------------------------------------

  Widget _buildShimmer() {
    return GridView.builder(
      padding: const EdgeInsets.all(18),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.60,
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
              color: Colors.white.withOpacity(.08),
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------
  // EMPTY
  // ----------------------------------------------------------

  Widget _buildEmptyState() {
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.7, end: 1),
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.search_off_rounded, color: Colors.white38, size: 70),
            SizedBox(height: 15),
            Text(
              "No products found",
              style: TextStyle(
                color: Colors.white70,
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

// ==========================================================
// ANIMATED PRODUCT CARD
// ==========================================================

class _AnimatedProductCard extends StatefulWidget {
  final Data product;
  final CartController cartController;
  final int index;
  final double rating;
  final String reviewCountLabel;
  final WishlistController wishlistController;

  const _AnimatedProductCard({
    super.key,
    required this.product,
    required this.cartController,
    required this.index,
    required this.rating,
    required this.reviewCountLabel,
    required this.wishlistController,
  });

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard>
    with SingleTickerProviderStateMixin {
  static const Color primary = Color(0xFF18C5B5);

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

    if (oldPrice <= 0 || newPrice >= oldPrice) {
      return 0;
    }

    return ((oldPrice - newPrice) / oldPrice) * 100;
  }

  // Amazon/Flipkart-style "Bestseller" tag for highly-rated items that
  // don't already have a discount badge taking up the top-left corner.
  bool get isBestseller => widget.rating >= 4.5;

  @override
  Widget build(BuildContext context) {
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
        onTapDown: (_) {
          setState(() {
            isPressed = true;
          });
        },
        onTapCancel: () {
          setState(() {
            isPressed = false;
          });
        },
        onTapUp: (_) {
          setState(() {
            isPressed = false;
          });

          Get.to(() => ProductDetailsScreen(productId: widget.product.id ?? 0));
        },
        child: AnimatedScale(
          scale: isPressed ? .96 : 1,
          duration: const Duration(milliseconds: 100),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.08),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: Colors.white.withOpacity(.06)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      _buildProductImage(),

                      // Discount badge (top-left)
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
                                "${discountPercentage.round()}% OFF",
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
                        // Bestseller tag only shows where the discount
                        // badge would otherwise be, so they never clash.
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
                            child: const Text(
                              "BESTSELLER",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: .3,
                              ),
                            ),
                          ),
                        ),

                      // Wishlist heart (top-right), Amazon/Flipkart style —
                      // reads/writes the same WishlistController used on
                      // the product details screen, so hearting a product
                      // here shows up there (and vice versa) instantly.
                      Positioned(
                        right: 10,
                        top: 10,
                        child: Obx(() {
                          final id = widget.product.id ?? 0;
                          final isSaved = widget.wishlistController.wishlist
                              .any((e) => e.id == id);

                          return GestureDetector(
                            onTap: () {
                              if (isSaved) {
                                widget.wishlistController.wishlist.removeWhere(
                                  (e) => e.id == id,
                                );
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
                                  "Added to Wishlist",
                                  "${widget.product.name} added to wishlist",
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
                                  color: Colors.black.withOpacity(.35),
                                  shape: BoxShape.circle,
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
                      // Name
                      Text(
                        widget.product.name ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Rating badge, Flipkart-style green pill + review count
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
                            "(${widget.reviewCountLabel})",
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Price + Cart
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(child: _buildPrice()),

                          _buildCartButton(),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // Delivery line, Amazon-style
                      Row(
                        children: const [
                          Icon(
                            Icons.local_shipping_outlined,
                            color: Colors.white38,
                            size: 12,
                          ),
                          SizedBox(width: 4),
                          Text(
                            "Free Delivery",
                            style: TextStyle(
                              color: Colors.white38,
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

  Widget _buildProductImage() {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.network(
          widget.product.photo ?? "",
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) {
              return child;
            }

            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              child: child,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.white.withOpacity(.05),
              child: const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.white38,
                  size: 40,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPrice() {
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
              "₹${price.toStringAsFixed(0)}",
              style: const TextStyle(
                color: primary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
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

        if (oldPrice > price)
          Text(
            "₹${oldPrice.toStringAsFixed(0)}",
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 11,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }

  Widget _buildCartButton() {
    return Obx(() {
      final cartItem = widget.cartController.cartItems.firstWhereOrNull(
        (e) => e.itemId == widget.product.id,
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
                    previousPrice: (widget.product.previousPrice ?? 0)
                        .toDouble(),
                    attributes: const [],
                  ),
                );

                Get.snackbar(
                  "Added to Cart",
                  "${widget.product.name} added to cart",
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
                    decoration: const BoxDecoration(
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
                        key: ValueKey("qty_$qty"),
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
                            "$qty",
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
