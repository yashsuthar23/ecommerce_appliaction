import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/cart_controller.dart';
import '../Controller/wishlist_controller.dart';
import '../Model/cart_model.dart';
import '../Model/product_model.dart';
import '../Model/wishlist_model.dart';
import '../controller/product_controller.dart';
import 'cart_screen.dart';
import 'product_details_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
enum _SortOption { popularity, price, newest, discount }

/// Small helper so both the success and the error toast share the same
/// bouncy custom animation instead of the default GetX slide-in.
///
/// FIX: this is a top-level function, so it can never read the screen's
/// `_onBg` (theme) field — that was a compile error. The snackbar always
/// sits on a solid `primaryDark` / red fill regardless of app theme, so
/// its text/icon must be fixed white, not theme-dependent.
void _showAnimatedSnackbar(
  String title,
  String message, {
  bool isError = false,
}) {
  Get.snackbar(
    title,
    message,
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
    borderRadius: 16,
    backgroundColor: isError
        ? Colors.red.shade600
        : CategoryUiScreen.primaryDark,
    colorText: Colors.white,
    icon: Icon(
      isError
          ? Icons.error_outline_rounded
          : Icons.check_circle_outline_rounded,
      color: Colors.white,
    ),
    duration: Duration(seconds: isError ? 2 : 1),
    forwardAnimationCurve: Curves.elasticOut,
    reverseAnimationCurve: Curves.easeInBack,
    animationDuration: const Duration(milliseconds: 550),
  );
}

class CategoryUiScreen extends StatefulWidget {
  final String title;
  final int categoryId;
  final IconData icon;

  const CategoryUiScreen({
    super.key,
    required this.title,
    required this.categoryId,
    required this.icon,
  });

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = Color(0xFF10A296);

  @override
  State<CategoryUiScreen> createState() => _CategoryUiScreenState();
}

class _CategoryUiScreenState extends State<CategoryUiScreen>
    with SingleTickerProviderStateMixin {
  final ProductController productController = Get.find<ProductController>();
  final CartController cartController = Get.find<CartController>();

  // FIX: restored the shared WishlistController (same instance used by
  // AllProductsScreen / product_details_screen.dart) — the previous
  // version dropped this and used purely local per-card state instead,
  // so hearting a product here never synced with the rest of the app.
  final WishlistController wishlistController =
      Get.isRegistered<WishlistController>()
      ? Get.find<WishlistController>()
      : Get.put(WishlistController());

  _SortOption? _sortOption; // null = default/relevance, matches Amazon/Flipkart
  bool _priceLowToHigh = true; // toggled each time the Price chip is tapped

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white.withOpacity(.75);
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.10);
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.08);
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
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  // ---- Header → Fade + Slide Down ----
  late final AnimationController _headerController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _headerController,
            curve: Curves.easeOutCubic,
          ),
        );
    _headerController.forward();
  }

  @override
  void dispose() {
    _headerController.dispose();
    super.dispose();
  }

  List<Data> _sorted(List<Data> products) {
    if (_sortOption == null) return products;

    final sorted = List<Data>.from(products);
    switch (_sortOption!) {
      case _SortOption.popularity:
        sorted.sort((a, b) => (b.stock ?? 0).compareTo(a.stock ?? 0));
        break;
      case _SortOption.price:
        if (_priceLowToHigh) {
          sorted.sort(
            (a, b) => (a.discountPrice ?? 0).compareTo(b.discountPrice ?? 0),
          );
        } else {
          sorted.sort(
            (a, b) => (b.discountPrice ?? 0).compareTo(a.discountPrice ?? 0),
          );
        }
        break;
      case _SortOption.newest:
        sorted.sort((a, b) => (b.createdAt ?? "").compareTo(a.createdAt ?? ""));
        break;
      case _SortOption.discount:
        sorted.sort((a, b) {
          final aOff = (a.previousPrice ?? 0) - (a.discountPrice ?? 0);
          final bOff = (b.previousPrice ?? 0) - (b.discountPrice ?? 0);
          return bOff.compareTo(aOff);
        });
        break;
    }
    return sorted;
  }

  void _onChipTap(_SortOption option) {
    setState(() {
      if (option == _SortOption.price && _sortOption == _SortOption.price) {
        // Tapping "Price" again flips direction, Flipkart-style.
        _priceLowToHigh = !_priceLowToHigh;
      } else {
        _sortOption = option;
        if (option == _SortOption.price) _priceLowToHigh = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    final title = widget.title;
    final categoryId = widget.categoryId;
    final icon = widget.icon;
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
          child: Column(
            children: [
              /// Header — Fade + Slide Down
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _cardBorder,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Back button → Press Scale + Rotation
                        _AnimatedBackButton(onTap: () => Get.back()),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: primary.withOpacity(.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: primary, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Obx(() {
                          final totalItems = cartController.totalCount.value;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              // Cart icon → Press Scale + Bounce, and Hero'd
                              // so navigating to CartScreen can morph from
                              // here (give the matching icon in CartScreen
                              // the same `Hero(tag: 'cart-hero-icon')`).
                              Hero(
                                tag: 'cart-hero-icon',
                                child: _AnimatedCartButton(
                                  onTap: () => Get.to(() => const CartScreen()),
                                ),
                              ),
                              // Cart Badge → Scale + Pop (replays whenever the
                              // count changes, thanks to the ValueKey below).
                              if (totalItems > 0)
                                Positioned(
                                  right: -6,
                                  top: -6,
                                  child: TweenAnimationBuilder<double>(
                                    key: ValueKey<int>(totalItems),
                                    tween: Tween(begin: 0.3, end: 1.0),
                                    duration: const Duration(milliseconds: 380),
                                    curve: Curves.elasticOut,
                                    builder: (context, scale, child) =>
                                        Transform.scale(
                                          scale: scale,
                                          child: child,
                                        ),
                                    child: Container(
                                      height: 20,
                                      width: 20,
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFF081C2C),
                                          width: 2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          totalItems > 99
                                              ? "99+"
                                              : "$totalItems",
                                          // FIX: fixed white — this sits on a
                                          // solid red circle regardless of
                                          // theme, so it must not track
                                          // `_onBg` (which turns dark navy
                                          // in light mode and loses contrast
                                          // against the red fill).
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
                        }),
                      ],
                    ),
                  ),
                ),
              ),

              /// Sort bar — Amazon/Flipkart style horizontal chip row
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  children: [
                    _SortChip(
                      label: 'sort_popularity'.tr,
                      selected: _sortOption == _SortOption.popularity,
                      onTap: () => _onChipTap(_SortOption.popularity),
                    ),
                    _SortChip(
                      label: 'sort_price'.tr,
                      selected: _sortOption == _SortOption.price,
                      onTap: () => _onChipTap(_SortOption.price),
                      trailingIcon: _sortOption == _SortOption.price
                          ? (_priceLowToHigh
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded)
                          : Icons.swap_vert_rounded,
                    ),
                    _SortChip(
                      label: 'sort_newest_first'.tr,
                      selected: _sortOption == _SortOption.newest,
                      onTap: () => _onChipTap(_SortOption.newest),
                    ),
                    _SortChip(
                      label: 'sort_discount'.tr,
                      selected: _sortOption == _SortOption.discount,
                      onTap: () => _onChipTap(_SortOption.discount),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              /// Product grid
              Expanded(
                child: Obx(() {
                  if (productController.isLoading.value) {
                    // Loading → Shimmer/Skeleton grid instead of a spinner
                    return const _ShimmerGrid();
                  }

                  // `Data` is non-nullable inside `RxList<Data>`, so no need
                  // for `p?.categoryId` — that null-check was always false.
                  final products = _sorted(
                    productController.productList
                        .where((p) => p.categoryId == categoryId)
                        .toList(),
                  );

                  if (products.isEmpty) {
                    // Empty state → Icon bounce + text fade/slide
                    return _EmptyState(title: title);
                  }

                  return GridView.builder(
                    // Keying the grid by the current sort re-mounts every
                    // item, so the staggered fade/slide-up replays each
                    // time the sort option (or direction) changes.
                    key: ValueKey<String>('${_sortOption}_$_priceLowToHigh'),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          childAspectRatio: .68,
                        ),
                    itemBuilder: (context, index) {
                      // Product Grid → Staggered Fade + Slide Up
                      return _GridItemAnimated(
                        index: index,
                        child: _ProductCard(
                          product: products[index],
                          cartController: cartController,
                          wishlistController: wishlistController,
                        ),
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
}

/// ============================= Back button =====================================

class _AnimatedBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedBackButton({required this.onTap});

  @override
  State<_AnimatedBackButton> createState() => _AnimatedBackButtonState();
}

class _AnimatedBackButtonState extends State<_AnimatedBackButton> {
  bool _pressed = false;
  static Color get primary => ThemeController.to.accentColor.value;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.85 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedRotation(
          turns: _pressed ? -0.06 : 0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: widget.onTap,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primary.withOpacity(.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================= Cart button (header) =====================================

class _AnimatedCartButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedCartButton({required this.onTap});

  @override
  State<_AnimatedCartButton> createState() => _AnimatedCartButtonState();
}

class _AnimatedCartButtonState extends State<_AnimatedCartButton> {
  bool _pressed = false;
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      // Press scale down, then an elastic "bounce" back up on release.
      child: AnimatedScale(
        scale: _pressed ? 0.85 : 1.0,
        duration: Duration(milliseconds: _pressed ? 100 : 380),
        curve: _pressed ? Curves.easeOut : Curves.elasticOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [primary, primaryDark],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================= Shimmer loading grid =====================================

class _ShimmerGrid extends StatefulWidget {
  const _ShimmerGrid();

  @override
  State<_ShimmerGrid> createState() => _ShimmerGridState();
}

class _ShimmerGridState extends State<_ShimmerGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FIX: shimmer used a white-tinted gradient/border which would barely
    // show against a light background — now theme-aware like the rest.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor = isDark
        ? Colors.white.withOpacity(.07)
        : const Color(0xFFD8EDEA);
    final shimmerColors = isDark
        ? [
            Colors.white.withOpacity(.05),
            Colors.white.withOpacity(.15),
            Colors.white.withOpacity(.05),
          ]
        : [
            const Color(0xFFD7EFEA),
            const Color(0xFFB7D3CF),
            const Color(0xFFD7EFEA),
          ];

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: .68,
      ),
      itemBuilder: (context, index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final t = _controller.value;
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
                gradient: LinearGradient(
                  begin: Alignment(-1 + 3 * t, -0.3),
                  end: Alignment(1 + 3 * t, 0.3),
                  colors: shimmerColors,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// ============================= Empty state =====================================

class _EmptyState extends StatefulWidget {
  final String title;

  const _EmptyState({required this.title});

  @override
  State<_EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<_EmptyState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _iconScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _iconScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.65, curve: Curves.elasticOut),
    );
    _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
          ),
        );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // FIX: follow the app theme instead of staying fixed white — on a
    // light background this was nearly invisible.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark
        ? Colors.white.withOpacity(.4)
        : const Color(0xFF8FA8AB);
    final textColor = isDark ? Colors.white : const Color(0xFF0B2530);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _iconScale,
            child: Icon(Icons.inventory_2_outlined, color: iconColor, size: 48),
          ),
          const SizedBox(height: 14),
          FadeTransition(
            opacity: _textFade,
            child: SlideTransition(
              position: _textSlide,
              child: Column(
                children: [
                  Text(
                    'no_x_products_found'.trParams({'title': widget.title}),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'will_add_products_soon'.tr,
                    style: TextStyle(
                      color: textColor.withOpacity(0.6),
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ============================= Staggered grid item wrapper =====================================

class _GridItemAnimated extends StatefulWidget {
  final int index;
  final Widget child;

  const _GridItemAnimated({required this.index, required this.child});

  @override
  State<_GridItemAnimated> createState() => _GridItemAnimatedState();
}

class _GridItemAnimatedState extends State<_GridItemAnimated>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    // Cap the stagger so items far down the grid don't wait too long.
    final delay = Duration(milliseconds: 40 * math.min(widget.index, 12));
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

/// ============================= Sort chip =====================================

class _SortChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? trailingIcon;

  const _SortChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailingIcon,
  });

  @override
  State<_SortChip> createState() => _SortChipState();
}

class _SortChipState extends State<_SortChip> {
  bool _pressed = false;

  static Color get primary => ThemeController.to.accentColor.value;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;

    // FIX: unselected chips used a fixed low-opacity white fill/border and
    // white70 text — invisible against a light background. Now theme-aware;
    // the selected (teal-tinted) style already worked in both themes.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedBg = isDark
        ? Colors.white.withOpacity(.06)
        : const Color(0xFFF1FAF8);
    final unselectedBorder = isDark
        ? Colors.white.withOpacity(.10)
        : const Color(0xFFD8EDEA);
    final unselectedText = isDark ? Colors.white70 : const Color(0xFF4B6B70);

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        // Sort Chip → AnimatedContainer + Scale
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? primary.withOpacity(.18) : unselectedBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? primary : unselectedBorder,
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: TextStyle(
                    color: selected ? primary : unselectedText,
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: Text(widget.label),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 4),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Icon(
                      widget.trailingIcon,
                      key: ValueKey<IconData>(widget.trailingIcon!),
                      size: 15,
                      color: selected ? primary : unselectedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================= Product card =====================================

class _ProductCard extends StatefulWidget {
  final Data product;
  final CartController cartController;
  final WishlistController wishlistController;

  const _ProductCard({
    required this.product,
    required this.cartController,
    required this.wishlistController,
  });

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _pressed = false;

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

  @override
  Widget build(BuildContext context) {
    // FIX: card now follows the app theme instead of staying pinned to a
    // dark translucent fill regardless of light/dark mode.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBackground = isDark
        ? Colors.white.withOpacity(.08)
        : Colors.white;
    final cardBorder = isDark
        ? Colors.white.withOpacity(.07)
        : const Color(0xFFD8EDEA);
    final nameColor = isDark ? Colors.white : const Color(0xFF0B2530);
    final mutedColor = isDark ? Colors.white38 : const Color(0xFF8FA8AB);
    final imagePlaceholderBg = isDark
        ? Colors.white.withOpacity(.04)
        : const Color(0xFFF1FAF8);

    final product = widget.product;
    final bool inStock = (product.stock ?? 1) > 0;
    final double price = (product.discountPrice ?? 0).toDouble();
    final double previousPrice = (product.previousPrice ?? 0).toDouble();
    final bool hasDiscount = previousPrice > price;
    final int discountPercent = hasDiscount
        ? (((previousPrice - price) / previousPrice) * 100).round()
        : 0;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      // Product Card → Tap scale 0.97 → 1.0
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () {
              final id = product.id;
              if (id == null) {
                _showAnimatedSnackbar(
                  'error'.tr,
                  'this_product_unavailable'.tr,
                  isError: true,
                );
                return;
              }
              Get.to(() => ProductDetailsScreen(productId: id));
            },
            child: Container(
              decoration: BoxDecoration(
                color: cardBackground,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? .18 : .06),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Image + badges
                  Expanded(
                    flex: 5,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Decode at the actual render size (x2 for device pixel
                        // ratio headroom) instead of full source resolution —
                        // cuts memory/CPU cost significantly across a 2-col grid.
                        final dpr = MediaQuery.of(context).devicePixelRatio;
                        final int cacheW = (constraints.maxWidth * dpr)
                            .round()
                            .clamp(1, 2000);

                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: Image.network(
                                  product.photo ?? "",
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  cacheWidth: cacheW,
                                  // Product Image → Zoom + Fade In on appear
                                  frameBuilder:
                                      (
                                        context,
                                        child,
                                        frame,
                                        wasSynchronouslyLoaded,
                                      ) {
                                        if (wasSynchronouslyLoaded)
                                          return child;
                                        final loaded = frame != null;
                                        return AnimatedOpacity(
                                          opacity: loaded ? 1 : 0,
                                          duration: const Duration(
                                            milliseconds: 350,
                                          ),
                                          curve: Curves.easeOut,
                                          child: AnimatedScale(
                                            scale: loaded ? 1.0 : 1.08,
                                            duration: const Duration(
                                              milliseconds: 450,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            child: child,
                                          ),
                                        );
                                      },
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return Container(
                                      color: imagePlaceholderBg,
                                      child: Center(
                                        child: SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            color: primary,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  errorBuilder: (_, __, ___) {
                                    return Container(
                                      color: imagePlaceholderBg,
                                      child: const Center(
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          color: Colors.white38,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            /// Discount badge — Pop
                            if (hasDiscount)
                              Positioned(
                                top: 10,
                                left: 10,
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0.0, end: 1.0),
                                  duration: const Duration(milliseconds: 450),
                                  curve: Curves.elasticOut,
                                  builder: (context, scale, child) =>
                                      Transform.scale(
                                        scale: scale,
                                        child: child,
                                      ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      "$discountPercent% OFF",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                            // Favorite → wired to the shared WishlistController
                            // so state persists and syncs across the app.
                            _FavoriteButton(
                              product: product,
                              wishlistController: widget.wishlistController,
                            ),

                            /// Out of stock overlay
                            if (!inStock)
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                  child: Container(
                                    color: Colors.black.withOpacity(.55),
                                    alignment: Alignment.center,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(.6),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: Colors.white24,
                                        ),
                                      ),
                                      child: Text(
                                        'out_of_stock_label'.tr,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),

                  /// Details
                  Expanded(
                    flex: 6,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            product.name ?? "",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: nameColor,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Price → Animated count-up whenever this
                              // card is (re)built, e.g. on sort change.
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: price),
                                duration: const Duration(milliseconds: 600),
                                curve: Curves.easeOutCubic,
                                builder: (context, value, child) => Text(
                                  "\$${value.toStringAsFixed(0)}",
                                  style: TextStyle(
                                    color: primary,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              if (hasDiscount)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    "\$${previousPrice.toStringAsFixed(0)}",
                                    style: TextStyle(
                                      color: mutedColor,
                                      fontSize: 11,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),

                              const SizedBox(height: 8),

                              Align(
                                alignment: Alignment.centerRight,
                                child: _AddToCartButton(
                                  product: product,
                                  cartController: widget.cartController,
                                  inStock: inStock,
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
            ),
          ),
        ),
      ),
    );
  }
}

/// ============================= Favorite button =====================================

/// Wired to the shared [WishlistController] (same instance used across
/// AllProductsScreen / product_details_screen.dart) instead of local
/// widget state, so the heart state stays in sync app-wide.
class _FavoriteButton extends StatelessWidget {
  final Data product;
  final WishlistController wishlistController;

  const _FavoriteButton({
    required this.product,
    required this.wishlistController,
  });

  @override
  Widget build(BuildContext context) {
    final int id = product.id ?? 0;

    return Positioned(
      top: 10,
      right: 10,
      child: Obx(() {
        final isSaved = wishlistController.wishlist.any((e) => e.id == id);

        return GestureDetector(
          onTap: () {
            if (isSaved) {
              wishlistController.wishlist.removeWhere((e) => e.id == id);
              _showAnimatedSnackbar(
                'removed'.tr,
                "${product.name} removed from wishlist",
              );
            } else {
              wishlistController.wishlist.add(
                WishlistItem(
                  wishlistId: 0,
                  id: id,
                  categoryId: product.categoryId ?? 0,
                  name: product.name ?? '',
                  slug: product.slug ?? '',
                  sku: '',
                  tags: null,
                  video: null,
                  sortDetails: '',
                  details: '',
                  photo: product.photo ?? '',
                  discountPrice: (product.discountPrice ?? 0).toDouble(),
                  previousPrice: 0,
                  stock: 1,
                  thumbnail: product.photo ?? '',
                ),
              );
              _showAnimatedSnackbar(
                'added_to_wishlist'.tr,
                "${product.name} added to wishlist",
              );
            }
          },
          // Heart → pop/bounce whenever it's toggled.
          child: TweenAnimationBuilder<double>(
            key: ValueKey<bool>(isSaved),
            tween: Tween(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 380),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(.35),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSaved
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isSaved ? Colors.redAccent : Colors.white,
                size: 16,
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// ============================= Add-to-cart button =====================================

class _AddToCartButton extends StatefulWidget {
  final Data product;
  final CartController cartController;
  final bool inStock;

  const _AddToCartButton({
    required this.product,
    required this.cartController,
    required this.inStock,
  });

  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton> {
  bool _pressed = false;
  bool _justAdded = false;

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cartItem = widget.cartController.cartItems.firstWhereOrNull(
        (e) => e.itemId == widget.product.id,
      );
      final qty = cartItem?.qty ?? 0;

      return GestureDetector(
        onTapDown: widget.inStock
            ? (_) => setState(() => _pressed = true)
            : null,
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        // Add Cart → Scale (+ Ripple via the InkWell below)
        child: AnimatedScale(
          scale: _pressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(19),
              onTap: !widget.inStock
                  ? null
                  : () {
                      widget.cartController.addToCart(
                        CartItem(
                          cartId: 0,
                          itemId: widget.product.id ?? 0,
                          qty: 1,
                          name: widget.product.name ?? "",
                          slug: widget.product.slug ?? "",
                          photo: widget.product.photo ?? "",
                          discountPrice: widget.product.discountPrice ?? 0,
                          previousPrice: widget.product.previousPrice ?? 0,
                          gstRate: widget.product.gstRate ?? 18.0,
                          attributes: [],
                        ),
                      );

                      // Icon → morphs into a checkmark briefly, then reverts.
                      setState(() => _justAdded = true);
                      Future.delayed(const Duration(milliseconds: 900), () {
                        if (mounted) setState(() => _justAdded = false);
                      });

                      _showAnimatedSnackbar('success'.tr, 'added_to_cart'.tr);
                    },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      gradient: widget.inStock
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [primary, primaryDark],
                            )
                          : null,
                      color: widget.inStock
                          ? null
                          : Colors.white.withOpacity(.08),
                      shape: BoxShape.circle,
                      boxShadow: widget.inStock
                          ? [
                              BoxShadow(
                                color: primary.withOpacity(.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : [],
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      transitionBuilder: (child, anim) => ScaleTransition(
                        scale: anim,
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: Icon(
                        _justAdded
                            ? Icons.check_rounded
                            : Icons.shopping_cart_outlined,
                        key: ValueKey<bool>(_justAdded),
                        color: widget.inStock ? Colors.white : Colors.white38,
                        size: 17,
                      ),
                    ),
                  ),
                  if (qty > 0)
                    Positioned(
                      right: -4,
                      top: -4,
                      // Cart Quantity → AnimatedSwitcher
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Container(
                          key: ValueKey<int>(qty),
                          padding: const EdgeInsets.all(3),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF14212B),
                              width: 1.5,
                            ),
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
          ),
        ),
      );
    });
  }
}
