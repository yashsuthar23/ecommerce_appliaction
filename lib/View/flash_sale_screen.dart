import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/flash_sale_controller.dart';
import '../controller/product_controller.dart';
import '../Model/product_model.dart';
import 'product_details_screen.dart';

/// ---------------------------------------------------------------------
/// Pseudo-metric helpers
/// ---------------------------------------------------------------------

double pseudoRating(int? id) {
  final seed = id ?? 7;
  final value = 3.5 + ((seed % 15) / 10);
  return value > 5.0 ? 5.0 : value;
}

int pseudoReviewCount(int? id) {
  final seed = id ?? 7;
  return 25 + ((seed * 13) % 900);
}

int stockDisplayPercent(int? stock, {int max = 50}) {
  final value = stock ?? 0;
  if (value <= 0) return 0;
  final percent = ((value / max) * 100).round();
  return percent.clamp(4, 100);
}

String formatIndianCurrency(num value) {
  final raw = value.toStringAsFixed(0);
  final reversedChars = raw.split('').reversed.toList();
  final buffer = StringBuffer();

  for (int i = 0; i < reversedChars.length; i++) {
    buffer.write(reversedChars[i]);

    final positionFromEnd = i + 1;
    final remaining = reversedChars.length - positionFromEnd;

    if (remaining > 0) {
      if (positionFromEnd == 3) {
        buffer.write(',');
      } else if (positionFromEnd > 3 && (positionFromEnd - 3) % 2 == 0) {
        buffer.write(',');
      }
    }
  }

  return buffer.toString().split('').reversed.join();
}

/// ---------------------------------------------------------------------
/// Category chip definitions
/// ---------------------------------------------------------------------

enum FlashSaleCategory { trending, bestSeller, newArrivals, topRated }

class _ChipConfig {
  final String label;
  final IconData icon;
  final FlashSaleCategory category;

  const _ChipConfig(this.label, this.icon, this.category);
}

const List<_ChipConfig> _kChips = [
  _ChipConfig(
    "Trending",
    Icons.trending_up_rounded,
    FlashSaleCategory.trending,
  ),
  _ChipConfig(
    "Best Seller",
    Icons.workspace_premium_rounded,
    FlashSaleCategory.bestSeller,
  ),
  _ChipConfig(
    "New Arrivals",
    Icons.fiber_new_rounded,
    FlashSaleCategory.newArrivals,
  ),
  _ChipConfig("Top Rated", Icons.star_rounded, FlashSaleCategory.topRated),
];

class FlashSaleProductScreen extends StatefulWidget {
  const FlashSaleProductScreen({super.key});

  @override
  State<FlashSaleProductScreen> createState() => _FlashSaleProductScreenState();
}

class _FlashSaleProductScreenState extends State<FlashSaleProductScreen>
    with TickerProviderStateMixin {
  // ---------------------------------------------------------------------
  // Palette
  // ---------------------------------------------------------------------

  static const Color primary = Color(0xFF18C4B8);
  static const Color primaryDark = Color(0xFF0E8F86);
  static const Color darkBg = Color(0xFF081C2C);
  static const Color secondaryBg = Color(0xFF0D3B3B);
  static const Color tertiaryBg = Color(0xFF16786E);
  static const Color gold = Color(0xFFFFC94D);
  static const Color danger = Color(0xFFFF4D5E);
  static const Color dangerDark = Color(0xFFC7233A);

  static const List<Color> backgroundGradient = [
    darkBg,
    secondaryBg,
    tertiaryBg,
  ];

  late final ProductController productController;
  late final FlashSaleController flashSaleController;

  final Rx<FlashSaleCategory> selectedCategory = FlashSaleCategory.trending.obs;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();

    productController = Get.find<ProductController>();
    flashSaleController = Get.find<FlashSaleController>();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // Responsive helpers
  // ---------------------------------------------------------------------

  /// Max width a single card is allowed to grow to. The grid then figures
  /// out on its own how many columns fit — same behaviour Amazon/Flipkart
  /// use, so phones get 2 columns, tablets get 3-4, etc. automatically.
  double _maxCardExtent(double width) {
    if (width >= 1000) return 230;
    if (width >= 680) return 210;
    return width / 2; // exactly 2 columns on phones, no half-cut card
  }

  /// Height reserved for each card. Calculated to comfortably fit the
  /// tallest possible card: 132px image + card padding (14+16) + a
  /// 2-line title (~33) + rating row (~20) + price row (~22) +
  /// free-delivery chip (~16) + stock progress bar (~24) + buy-now
  /// button (36), plus the gaps between each of those (10+12+12+12+14).
  /// That totals ~372px — extra buffer added so nothing clips even with
  /// slightly taller system fonts.
  double _cardExtent(double width) {
    if (width >= 1000) return 385;
    if (width >= 680) return 395;
    return 405;
  }

  // ---------------------------------------------------------------------
  // Category sorting/filtering
  // ---------------------------------------------------------------------

  /// Sorts [products] according to the selected chip. Uses the pseudo
  /// rating/review helpers since the model has no dedicated "trending",
  /// "best seller", etc. fields. Swap these out for real fields
  /// (e.g. product.createdAt, product.soldCount) if/when they exist.
  List<Data> _applyCategorySort(
      List<Data> products,
      FlashSaleCategory category,
      ) {
    final list = List<Data>.from(products);

    switch (category) {
      case FlashSaleCategory.trending:
      // Most-reviewed first.
        list.sort(
              (a, b) => pseudoReviewCount(b.id).compareTo(pseudoReviewCount(a.id)),
        );
        break;

      case FlashSaleCategory.bestSeller:
      // Rating weighted by review volume.
        list.sort((a, b) {
          final scoreA = pseudoRating(a.id) * pseudoReviewCount(a.id);
          final scoreB = pseudoRating(b.id) * pseudoReviewCount(b.id);
          return scoreB.compareTo(scoreA);
        });
        break;

      case FlashSaleCategory.newArrivals:
      // Highest id assumed to be most recently added.
        list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
        break;

      case FlashSaleCategory.topRated:
        list.sort((a, b) => pseudoRating(b.id).compareTo(pseudoRating(a.id)));
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
        ),
      ),
      child: Scaffold(
        backgroundColor: darkBg,
        body: Stack(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: backgroundGradient,
                ),
              ),
              child: SizedBox.expand(),
            ),
            _buildBackgroundOrbs(),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: Obx(() {
                      if (productController.isLoading.value) {
                        return _buildShimmerGrid(context);
                      }
                      final products = productController.productList;

                      if (products.isEmpty) {
                        return _buildEmptyState();
                      }

                      // Reading selectedCategory.value here registers it
                      // with this Obx, so tapping a chip rebuilds the grid.
                      final sorted = _applyCategorySort(
                        products,
                        selectedCategory.value,
                      );

                      return _buildContent(context, sorted);
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Decorative background orbs (depth, glassmorphism backdrop)
  // ---------------------------------------------------------------------

  Widget _buildBackgroundOrbs() {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: _blurOrb(180, primary.withValues(alpha: 0.25)),
          ),
          Positioned(
            top: 220,
            left: -70,
            child: _blurOrb(160, dangerDark.withValues(alpha: 0.18)),
          ),
          Positioned(
            bottom: -80,
            right: -60,
            child: _blurOrb(220, tertiaryBg.withValues(alpha: 0.35)),
          ),
        ],
      ),
    );
  }

  Widget _blurOrb(double size, Color color) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Top bar
  // ---------------------------------------------------------------------

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          _circleIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Get.back(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      "Flash Sale",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  "Deals refresh soon — grab them fast",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _circleIconButton(
            icon: Icons.search_rounded,
            onTap: () {
              showSearch(
                context: context,
                delegate: FlashSaleSearchDelegate(productController),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Content (banner + chips + grid) wrapped in a refreshable scroll view
  // ---------------------------------------------------------------------

  Widget _buildContent(BuildContext context, List<Data> products) {
    final width = MediaQuery.of(context).size.width;
    final maxExtent = _maxCardExtent(width);
    final cardExtent = _cardExtent(width);

    return RefreshIndicator(
      color: primary,
      backgroundColor: secondaryBg,
      onRefresh: () async {
        await productController.fetchProducts();
      },
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(child: _buildBanner()),
          SliverToBoxAdapter(child: _buildCategoryChips()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: maxExtent,
                crossAxisSpacing: 16,
                mainAxisSpacing: 20,
                mainAxisExtent: cardExtent,
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildProductCard(products[index]),
                childCount: products.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Flash Sale banner with live countdown
  // ---------------------------------------------------------------------

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  dangerDark.withValues(alpha: 0.85),
                  danger.withValues(alpha: 0.55),
                  primaryDark.withValues(alpha: 0.45),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              boxShadow: [
                BoxShadow(
                  color: danger.withValues(alpha: 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: gold,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "Flash Sale is LIVE",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "UP TO 70% OFF",
                        style: TextStyle(
                          color: gold,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      color: Colors.white.withValues(alpha: 0.85),
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "Deal ends in",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _buildCountdownRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountdownRow() {
    return Obx(() {
      final parts = flashSaleController.formattedTime.split(':');
      final hours = parts.isNotEmpty ? parts[0] : '00';
      final minutes = parts.length > 1 ? parts[1] : '00';
      final seconds = parts.length > 2 ? parts[2] : '00';

      return Row(
        children: [
          _timeBox(hours, "HRS"),
          _timeSeparator(),
          _timeBox(minutes, "MIN"),
          _timeSeparator(),
          _timeBox(seconds, "SEC"),
        ],
      );
    });
  }

  Widget _timeSeparator() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        ":",
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _timeBox(String value, String label) {
    return Column(
      children: [
        Container(
          width: 46,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          alignment: Alignment.center,
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Category chips row — tapping one re-sorts the product grid
  // ---------------------------------------------------------------------

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 48,
      child: Obx(() {
        final selected = selectedCategory.value;

        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: _kChips.length,
          separatorBuilder: (_, __) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final chip = _kChips[index];
            final isSelected = chip.category == selected;

            return GestureDetector(
              onTap: () => selectedCategory.value = chip.category,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? primary.withValues(alpha: 0.9)
                      : Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      chip.icon,
                      size: 15,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      chip.label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  // ---------------------------------------------------------------------
  // Product card
  // ---------------------------------------------------------------------

  Widget _buildProductCard(Data product) {
    final oldPrice = product.previousPrice ?? 0;
    final price = product.discountPrice ?? 0;
    final stock = product.stock;

    int discount = 0;
    if (oldPrice > price && oldPrice > 0) {
      discount = (((oldPrice - price) / oldPrice) * 100).round();
    }

    final rating = pseudoRating(product.id);
    final reviews = pseudoReviewCount(product.id);
    final freeDelivery = price >= 500;
    final isOutOfStock = (stock ?? 0) <= 0;

    return GestureDetector(
      onTap: () {
        final id = product.id;
        if (id != null) {
          Get.to(() => ProductDetailsScreen(productId: id));
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _productImageStack(product, discount, isOutOfStock),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Opacity(
                        opacity: isOutOfStock ? 0.55 : 1,
                        child: Text(
                          product.name ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            height: 1.25,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      _ratingRow(rating, reviews),
                      const SizedBox(height: 12),
                      _priceRow(price, oldPrice, discount),
                      const SizedBox(height: 12),
                      if (freeDelivery)
                        _freeDeliveryChip()
                      else
                        const SizedBox(height: 16),
                      const SizedBox(height: 12),
                      _stockProgress(stock),
                      const SizedBox(height: 14),
                      _buyNowButton(product, stock),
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

  Widget _productImageStack(Data product, int discount, bool isOutOfStock) {
    final image = Image.network(
      product.photo ?? "",
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Colors.white.withValues(alpha: 0.06),
          alignment: Alignment.center,
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primary,
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded /
                  (progress.expectedTotalBytes ?? 1)
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: Colors.white.withValues(alpha: 0.06),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white54,
        ),
      ),
    );

    // Flipkart/Amazon-style treatment: desaturate the image so it visually
    // reads as unavailable, same as how those apps grey out sold-out items.
    const greyscaleMatrix = <double>[
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0.2126,
      0.7152,
      0.0722,
      0,
      0,
      0,
      0,
      0,
      1,
      0,
    ];

    return Stack(
      children: [
        Hero(
          tag: 'flash-sale-product-${product.id}',
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: SizedBox(
              height: 132,
              width: double.infinity,
              child: isOutOfStock
                  ? ColorFiltered(
                colorFilter: const ColorFilter.matrix(greyscaleMatrix),
                child: Opacity(opacity: 0.6, child: image),
              )
                  : image,
            ),
          ),
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 42,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.35),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (discount > 0 && !isOutOfStock)
          Positioned(top: 8, left: 8, child: _discountBadge(discount)),
        if (isOutOfStock)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Container(
                color: Colors.black.withValues(alpha: 0.30),
                alignment: Alignment.center,
                child: Transform.rotate(
                  angle: -0.28,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      "OUT OF STOCK",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _discountBadge(int discount) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [danger, dangerDark]),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: danger.withValues(alpha: 0.5),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        "-$discount% OFF",
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _ratingRow(double rating, int reviews) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.star_rounded, size: 11, color: Colors.white),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            "($reviews)",
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _priceRow(num price, num oldPrice, int discount) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          "₹${formatIndianCurrency(price)}",
          style: const TextStyle(
            color: primary,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 6),
        if (oldPrice > price)
          Flexible(
            child: Text(
              "₹${formatIndianCurrency(oldPrice)}",
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 11,
                decoration: TextDecoration.lineThrough,
              ),
            ),
          ),
      ],
    );
  }

  Widget _freeDeliveryChip() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.local_shipping_outlined,
          size: 13,
          color: primary.withValues(alpha: 0.9),
        ),
        const SizedBox(width: 4),
        Text(
          "Free Delivery",
          style: TextStyle(
            color: primary.withValues(alpha: 0.9),
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _stockProgress(int? stock) {
    final value = stock ?? 0;
    final percent = stockDisplayPercent(stock);
    final isOutOfStock = value <= 0;
    final isLow = !isOutOfStock && value <= 10;

    final barColor = isOutOfStock ? Colors.white24 : (isLow ? danger : gold);

    final label = isOutOfStock
        ? "Out of stock"
        : (isLow ? "Hurry! Only $value left" : "$value in stock");

    final labelColor = isOutOfStock
        ? Colors.white.withValues(alpha: 0.45)
        : (isLow ? danger : Colors.white.withValues(alpha: 0.6));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 6,
            child: LinearProgressIndicator(
              value: isOutOfStock ? 1 : percent / 100,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buyNowButton(Data product, int? stock) {
    final isOutOfStock = (stock ?? 0) <= 0;

    return SizedBox(
      width: double.infinity,
      height: 36,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: isOutOfStock
                ? [Colors.white24, Colors.white10]
                : const [primary, primaryDark],
          ),
          boxShadow: isOutOfStock
              ? []
              : [
            BoxShadow(
              color: primary.withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: isOutOfStock
                ? null
                : () {
              final id = product.id;
              if (id != null) {
                Get.to(() => ProductDetailsScreen(productId: id));
              }
            },
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isOutOfStock ? Icons.block_rounded : Icons.flash_on_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isOutOfStock ? "Unavailable" : "Buy Now",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Empty state
  // ---------------------------------------------------------------------

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
              child: Icon(
                Icons.local_fire_department_outlined,
                size: 44,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              "No Flash Sale Products Found",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Check back soon — new deals drop regularly.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.55),
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () => productController.fetchProducts(),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: const BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: const Text("Refresh"),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Shimmer loading skeleton
  // ---------------------------------------------------------------------

  Widget _buildShimmerGrid(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final maxExtent = _maxCardExtent(width);
    final cardExtent = _cardExtent(width);

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: maxExtent,
        crossAxisSpacing: 16,
        mainAxisSpacing: 20,
        mainAxisExtent: cardExtent,
      ),
      itemBuilder: (context, index) => _shimmerCard(),
    );
  }

  Widget _shimmerCard() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        final t = _shimmerController.value;
        final opacity = 0.05 + (0.06 * (0.5 + 0.5 * math.sin(t * 2 * math.pi)));

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: opacity + 0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 132,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: opacity),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 12,
                      width: double.infinity,
                      color: Colors.white.withValues(alpha: opacity),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 100,
                      color: Colors.white.withValues(alpha: opacity),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 14,
                      width: 70,
                      color: Colors.white.withValues(alpha: opacity),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 30,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class FlashSaleSearchDelegate extends SearchDelegate {
  final ProductController controller;

  static const Color _primary = _FlashSaleProductScreenState.primary;
  static const Color _darkBg = _FlashSaleProductScreenState.darkBg;
  static const Color _secondaryBg = _FlashSaleProductScreenState.secondaryBg;
  static const Color _tertiaryBg = _FlashSaleProductScreenState.tertiaryBg;

  FlashSaleSearchDelegate(this.controller);

  /// Overrides the default (light) search page theme so the app bar,
  /// input text, hint, and icons all match the Flash Sale screen's dark
  /// palette instead of Flutter's stock white search UI.
  @override
  ThemeData appBarTheme(BuildContext context) {
    final base = Theme.of(context);

    return base.copyWith(
      scaffoldBackgroundColor: _darkBg,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: _secondaryBg,
        foregroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: _primary,
        surface: _darkBg,
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear, color: Colors.white),
          onPressed: () {
            query = "";
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildList();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList();
  }

  Widget _buildList() {
    final products = controller.productList.where((item) {
      final name = item.name?.toLowerCase() ?? "";
      return name.contains(query.toLowerCase());
    }).toList();

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_darkBg, _secondaryBg, _tertiaryBg],
        ),
      ),
      child: products.isEmpty
          ? Center(
        child: Text(
          "No Product Found",
          style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
        ),
      )
          : ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        itemCount: products.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final product = products[index];

          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: Material(
                color: Colors.white.withValues(alpha: 0.07),
                child: InkWell(
                  onTap: () {
                    final id = product.id;
                    close(context, null);
                    if (id != null) {
                      Get.to(
                            () => ProductDetailsScreen(productId: id),
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            product.photo ?? "",
                            width: 54,
                            height: 54,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              width: 54,
                              height: 54,
                              color: Colors.white.withValues(alpha: 0.06),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: Colors.white54,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name ?? "",
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "₹${formatIndianCurrency(product.discountPrice ?? 0)}",
                                style: const TextStyle(
                                  color: _primary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}