import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/flash_sale_controller.dart';
import '../controller/product_controller.dart';
import '../Model/product_model.dart';
import 'product_details_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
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

List<_ChipConfig> get _kChips => [
  _ChipConfig(
    'trending'.tr,
    Icons.trending_up_rounded,
    FlashSaleCategory.trending,
  ),
  _ChipConfig(
    'best_seller'.tr,
    Icons.workspace_premium_rounded,
    FlashSaleCategory.bestSeller,
  ),
  _ChipConfig(
    'new_arrivals'.tr,
    Icons.fiber_new_rounded,
    FlashSaleCategory.newArrivals,
  ),
  _ChipConfig('top_rated'.tr, Icons.star_rounded, FlashSaleCategory.topRated),
];

/// ---------------------------------------------------------------------
/// Theme-aware colour bundle. Computed once per build from the ambient
/// `Theme.of(context).brightness` so the screen follows light/dark mode
/// instead of always forcing dark like before.
///
/// NOTE: the Flash Sale *banner* and its countdown boxes intentionally
/// keep white text in both modes — that card sits on its own red/teal
/// gradient, not on the page background, so it should stay legible
/// regardless of theme. Only page-level surfaces (app bar, chips,
/// product cards, empty/shimmer states) switch with the theme.
/// ---------------------------------------------------------------------
class _FlashSaleColors {
  final bool isDark;
  final Color text;
  final Color textMuted;
  final Color textFaint;
  final Color textFainter;
  final Color surface;
  final Color surfaceBorder;
  final Color iconButtonBg;
  final Color iconButtonBorder;
  final Color shimmerBase;
  final Color disabledStart;
  final Color disabledEnd;
  final List<Color> bgGradient;

  const _FlashSaleColors({
    required this.isDark,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.textFainter,
    required this.surface,
    required this.surfaceBorder,
    required this.iconButtonBg,
    required this.iconButtonBorder,
    required this.shimmerBase,
    required this.disabledStart,
    required this.disabledEnd,
    required this.bgGradient,
  });

  factory _FlashSaleColors.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return _FlashSaleColors(
        isDark: true,
        text: Colors.white,
        textMuted: Colors.white.withValues(alpha: 0.6),
        textFaint: Colors.white.withValues(alpha: 0.55),
        textFainter: Colors.white.withValues(alpha: 0.4),
        surface: Colors.white.withValues(alpha: 0.07),
        surfaceBorder: Colors.white.withValues(alpha: 0.12),
        iconButtonBg: Colors.white.withValues(alpha: 0.10),
        iconButtonBorder: Colors.white.withValues(alpha: 0.14),
        shimmerBase: Colors.white,
        disabledStart: Colors.white24,
        disabledEnd: Colors.white10,
        bgGradient: const [
          _FlashSaleProductScreenState.darkBg,
          _FlashSaleProductScreenState.secondaryBg,
          _FlashSaleProductScreenState.tertiaryBg,
        ],
      );
    }

    const lightText = Color(0xFF0B2530);
    return _FlashSaleColors(
      isDark: false,
      text: lightText,
      textMuted: lightText.withValues(alpha: 0.62),
      textFaint: lightText.withValues(alpha: 0.5),
      textFainter: lightText.withValues(alpha: 0.35),
      surface: Colors.white.withValues(alpha: 0.75),
      surfaceBorder: lightText.withValues(alpha: 0.10),
      iconButtonBg: Colors.white.withValues(alpha: 0.65),
      iconButtonBorder: lightText.withValues(alpha: 0.08),
      shimmerBase: lightText,
      disabledStart: const Color(0xFFD7E3E1),
      disabledEnd: const Color(0xFFEAF3F1),
      bgGradient: const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ],
    );
  }
}

class FlashSaleProductScreen extends StatefulWidget {
  const FlashSaleProductScreen({super.key});

  @override
  State<FlashSaleProductScreen> createState() => _FlashSaleProductScreenState();
}

class _FlashSaleProductScreenState extends State<FlashSaleProductScreen>
    with TickerProviderStateMixin {
  // ---------------------------------------------------------------------
  // Palette (theme-independent accent colours — same in light & dark)
  // ---------------------------------------------------------------------

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = Color(0xFF0E8F86);
  static const Color darkBg = Color(0xFF081C2C);
  static const Color secondaryBg = Color(0xFF0D3B3B);
  static const Color tertiaryBg = Color(0xFF16786E);
  static const Color gold = Color(0xFFFFC94D);
  static const Color danger = Color(0xFFFF4D5E);
  static const Color dangerDark = Color(0xFFC7233A);

  /// Theme-aware colours for the current build. Set at the top of
  /// `build()` and read by all the `_build*` helpers below.
  late _FlashSaleColors _c;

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

  double _maxCardExtent(double width) {
    if (width >= 1000) return 230;
    if (width >= 680) return 210;
    return width / 2;
  }

  double _cardExtent(double width) {
    if (width >= 1000) return 330;
    if (width >= 680) return 340;
    return 350;
  }

  // ---------------------------------------------------------------------
  // Category sorting/filtering
  // ---------------------------------------------------------------------

  List<Data> _applyCategorySort(
      List<Data> products,
      FlashSaleCategory category,
      ) {
    final list = List<Data>.from(products);

    switch (category) {
      case FlashSaleCategory.trending:
        list.sort(
              (a, b) => pseudoReviewCount(b.id).compareTo(pseudoReviewCount(a.id)),
        );
        break;

      case FlashSaleCategory.bestSeller:
        list.sort((a, b) {
          final scoreA = pseudoRating(a.id) * pseudoReviewCount(a.id);
          final scoreB = pseudoRating(b.id) * pseudoReviewCount(b.id);
          return scoreB.compareTo(scoreA);
        });
        break;

      case FlashSaleCategory.newArrivals:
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
    _c = _FlashSaleColors.of(context);

    return Scaffold(
      backgroundColor: _c.bgGradient.first,
      body: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: _c.bgGradient,
              ),
            ),
            child: const SizedBox.expand(),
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
    );
  }

  // ---------------------------------------------------------------------
  // Decorative background orbs
  // ---------------------------------------------------------------------

  Widget _buildBackgroundOrbs() {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -40,
            child: _blurOrb(180, primary.withValues(alpha: _c.isDark ? 0.25 : 0.16)),
          ),
          Positioned(
            top: 220,
            left: -70,
            child: _blurOrb(160, dangerDark.withValues(alpha: _c.isDark ? 0.18 : 0.10)),
          ),
          Positioned(
            bottom: -80,
            right: -60,
            child: _blurOrb(220, tertiaryBg.withValues(alpha: _c.isDark ? 0.35 : 0.14)),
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
                    Text(
                      'flash_sale'.tr,
                      style: TextStyle(
                        color: _c.text,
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
                    color: _c.textMuted,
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
                delegate: FlashSaleSearchDelegate(productController, _c.isDark),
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
              color: _c.iconButtonBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _c.iconButtonBorder),
            ),
            child: Icon(icon, color: _c.text, size: 18),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Content (banner + chips + grid)
  // ---------------------------------------------------------------------

  Widget _buildContent(BuildContext context, List<Data> products) {
    final width = MediaQuery.of(context).size.width;
    final maxExtent = _maxCardExtent(width);
    final cardExtent = _cardExtent(width);

    return RefreshIndicator(
      color: primary,
      backgroundColor: _c.isDark ? secondaryBg : Colors.white,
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
  // Flash Sale banner with live countdown.
  // Always white-on-gradient — independent of page theme.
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
                    Expanded(
                      child: Text(
                        'flash_sale_is_live'.tr,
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
                      child: Text(
                        'up_to_70_off'.tr,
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
                      'deal_ends_in'.tr,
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
  // Category chips row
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
                      : _c.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : _c.surfaceBorder,
                  ),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      chip.icon,
                      size: 15,
                      color: isSelected ? Colors.white : _c.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      chip.label,
                      style: TextStyle(
                        color: isSelected ? Colors.white : _c.textMuted,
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
              color: _c.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _c.surfaceBorder),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: _c.isDark ? 0.35 : 0.08),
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
                          style: TextStyle(
                            color: _c.text,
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
          color: _c.surface,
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
        color: _c.surface,
        alignment: Alignment.center,
        child: Icon(
          Icons.image_not_supported_outlined,
          color: _c.textFainter,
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
                    // Sits on a dark stamp background regardless of
                    // page theme, so this text stays white.
                    child: Text(
                      'out_of_stock_tag'.tr,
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
      // On its own red badge — stays white in both themes.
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
          // On its own green badge — stays white in both themes.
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
              color: _c.textFaint,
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
          "\$${formatIndianCurrency(price)}",
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 6),
        if (oldPrice > price)
          Flexible(
            child: Text(
              "\$${formatIndianCurrency(oldPrice)}",
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _c.textFainter,
                fontSize: 11,
                decoration: TextDecoration.lineThrough,
              ),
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
                ? [_c.disabledStart, _c.disabledEnd]
                : [primary, primaryDark],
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
                    color: isOutOfStock ? _c.textFaint : Colors.white,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isOutOfStock ? 'unavailable'.tr : 'buy_now'.tr,
                    style: TextStyle(
                      color: isOutOfStock ? _c.textFaint : Colors.white,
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
                color: _c.surface,
              ),
              child: Icon(
                Icons.local_fire_department_outlined,
                size: 44,
                color: _c.textFaint,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'no_flash_sale_products_found'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _c.text,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Check back soon — new deals drop regularly.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _c.textFaint,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () => productController.fetchProducts(),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
              ),
              child: Text('refresh'.tr),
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
            color: _c.shimmerBase.withValues(alpha: opacity + 0.04),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _c.surfaceBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 132,
                decoration: BoxDecoration(
                  color: _c.shimmerBase.withValues(alpha: opacity),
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
                      color: _c.shimmerBase.withValues(alpha: opacity),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 100,
                      color: _c.shimmerBase.withValues(alpha: opacity),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 14,
                      width: 70,
                      color: _c.shimmerBase.withValues(alpha: opacity),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 30,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _c.shimmerBase.withValues(alpha: opacity),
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
  final bool isDark;

  static  Color _primary = _FlashSaleProductScreenState.primary;
  static const Color _darkBg = _FlashSaleProductScreenState.darkBg;
  static const Color _secondaryBg = _FlashSaleProductScreenState.secondaryBg;
  static const Color _tertiaryBg = _FlashSaleProductScreenState.tertiaryBg;

  static const Color _lightBg = Color(0xFFEFFBF9);
  static const Color _lightSecondaryBg = Color(0xFFE3F5F2);
  static const Color _lightTertiaryBg = Color(0xFFD7EFEA);
  static const Color _lightText = Color(0xFF0B2530);

  FlashSaleSearchDelegate(this.controller, this.isDark);

  /// Overrides the default search page theme so the app bar, input text,
  /// hint, and icons match whichever mode the Flash Sale screen was in
  /// (`isDark`) instead of Flutter's stock white search UI or a
  /// hardcoded dark palette.
  ///
  /// NOTE: `appBarTheme(BuildContext)` is the OLD SearchDelegate hook and
  /// is ignored by current Flutter SDKs. `theme(BuildContext)` is the one
  /// that actually drives the page now, so the override lives there.
  ThemeData _searchTheme(BuildContext context) {
    final base = Theme.of(context);
    final bg = isDark ? _darkBg : _lightBg;
    final barBg = isDark ? _secondaryBg : Colors.white;
    final fg = isDark ? Colors.white : _lightText;

    return base.copyWith(
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      cardColor: bg,
      dialogBackgroundColor: bg,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: barBg,
        foregroundColor: fg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: fg),
        actionsIconTheme: IconThemeData(color: fg),
        titleTextStyle: TextStyle(color: fg, fontSize: 17),
      ),
      iconTheme: IconThemeData(color: fg),
      primaryIconTheme: IconThemeData(color: fg),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: fg,
        selectionHandleColor: _primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: InputBorder.none,
        filled: false,
        hintStyle: TextStyle(color: fg.withValues(alpha: 0.5)),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: fg,
        displayColor: fg,
      ),
      colorScheme: base.colorScheme.copyWith(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: _primary,
        surface: bg,
        surfaceTint: Colors.transparent,
        onSurface: fg,
      ),
    );
  }

  // Newer Flutter SDKs call `theme()`; older ones call `appBarTheme()`.
  // Overriding both keeps the theming working either way.
  @override
  ThemeData theme(BuildContext context) => _searchTheme(context);

  @override
  ThemeData appBarTheme(BuildContext context) => _searchTheme(context);

  @override
  List<Widget>? buildActions(BuildContext context) {
    final fg = isDark ? Colors.white : _lightText;
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: Icon(Icons.clear, color: fg),
          onPressed: () {
            query = "";
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    final fg = isDark ? Colors.white : _lightText;
    return IconButton(
      icon: Icon(Icons.arrow_back, color: fg),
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
    final trimmedQuery = query.trim();

    final products = trimmedQuery.isEmpty
        ? <Data>[]
        : controller.productList.where((item) {
      final name = item.name?.toLowerCase() ?? "";
      return name.contains(trimmedQuery.toLowerCase());
    }).toList();

    final fg = isDark ? Colors.white : _lightText;
    final gradient = isDark
        ? const [_darkBg, _secondaryBg, _tertiaryBg]
        : const [_lightBg, _lightSecondaryBg, _lightTertiaryBg];
    final cardSurface = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.white.withValues(alpha: 0.85);
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : _lightText.withValues(alpha: 0.10);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradient,
        ),
      ),
      child: trimmedQuery.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_rounded,
              size: 40,
              color: fg.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 10),
            Text(
              'search_for_products'.tr,
              style: TextStyle(color: fg.withValues(alpha: 0.6)),
            ),
          ],
        ),
      )
          : products.isEmpty
          ? Center(
        child: Text(
          'no_product_found'.tr,
          style: TextStyle(color: fg.withValues(alpha: 0.6)),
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
                color: cardSurface,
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
                      border: Border.all(color: cardBorder),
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
                              color: cardSurface,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: fg.withValues(alpha: 0.4),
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
                                style: TextStyle(
                                  color: fg,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  height: 1.25,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                "\$${formatIndianCurrency(product.discountPrice ?? 0)}",
                                style:  TextStyle(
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
                          color: fg.withValues(alpha: 0.4),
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