import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/cart_controller.dart';
import '../Model/cart_model.dart';
import '../Model/product_model.dart';
import '../controller/product_controller.dart';
import 'cart_screen.dart';
import 'product_details_screen.dart';

enum _SortOption { popularity, price, newest, discount }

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

  static const Color primary = Color(0xFF18C5B5);
  static const Color primaryDark = Color(0xFF10A296);

  @override
  State<CategoryUiScreen> createState() => _CategoryUiScreenState();
}

class _CategoryUiScreenState extends State<CategoryUiScreen>
    with SingleTickerProviderStateMixin {
  final ProductController productController = Get.find<ProductController>();
  final CartController cartController = Get.find<CartController>();

  _SortOption? _sortOption; // null = default/relevance, matches Amazon/Flipkart
  bool _priceLowToHigh = true; // toggled each time the Price chip is tapped

  static const Color primary = CategoryUiScreen.primary;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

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
    _headerFade = CurvedAnimation(parent: _headerController, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic));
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
                (a, b) =>
                (a.discountPrice ?? 0).compareTo(b.discountPrice ?? 0),
          );
        } else {
          sorted.sort(
                (a, b) =>
                (b.discountPrice ?? 0).compareTo(a.discountPrice ?? 0),
          );
        }
        break;
      case _SortOption.newest:
        sorted.sort(
              (a, b) => (b.createdAt ?? "").compareTo(a.createdAt ?? ""),
        );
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
    final title = widget.title;
    final categoryId = widget.categoryId;
    final icon = widget.icon;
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
              /// Header — Fade + Slide Down
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.08),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(.08)),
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
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => Get.back(),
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
                            style: const TextStyle(
                              color: Colors.white,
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
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () => Get.to(() => const CartScreen()),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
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
                                        Transform.scale(scale: scale, child: child),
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
                                          totalItems > 99 ? "99+" : "$totalItems",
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
                      label: "Popularity",
                      selected: _sortOption == _SortOption.popularity,
                      onTap: () => _onChipTap(_SortOption.popularity),
                    ),
                    _SortChip(
                      label: "Price",
                      selected: _sortOption == _SortOption.price,
                      onTap: () => _onChipTap(_SortOption.price),
                      trailingIcon: _sortOption == _SortOption.price
                          ? (_priceLowToHigh
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded)
                          : Icons.swap_vert_rounded,
                    ),
                    _SortChip(
                      label: "Newest First",
                      selected: _sortOption == _SortOption.newest,
                      onTap: () => _onChipTap(_SortOption.newest),
                    ),
                    _SortChip(
                      label: "Discount",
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
                    return const Center(
                      child: CircularProgressIndicator(color: primary),
                    );
                  }

                  // `Data` is non-nullable inside `RxList<Data>`, so no need
                  // for `p?.categoryId` — that null-check was always false.
                  final products = _sorted(
                    productController.productList
                        .where((p) => p.categoryId == categoryId)
                        .toList(),
                  );

                  if (products.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            color: Colors.white.withOpacity(.4),
                            size: 48,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            "No $title Products Found",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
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

  static const Color primary = CategoryUiScreen.primary;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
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
              color: selected ? primary.withOpacity(.18) : Colors.white.withOpacity(.06),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? primary : Colors.white.withOpacity(.10),
                width: selected ? 1.4 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 220),
                  style: TextStyle(
                    color: selected ? primary : Colors.white70,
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
                      color: selected ? primary : Colors.white70,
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

class _ProductCard extends StatelessWidget {
  final Data product;
  final CartController cartController;

  const _ProductCard({required this.product, required this.cartController});

  static const Color primary = CategoryUiScreen.primary;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

  @override
  Widget build(BuildContext context) {
    final bool inStock = (product.stock ?? 1) > 0;
    final double price = (product.discountPrice ?? 0).toDouble();
    final double previousPrice = (product.previousPrice ?? 0).toDouble();
    final bool hasDiscount = previousPrice > price;
    final int discountPercent = hasDiscount
        ? (((previousPrice - price) / previousPrice) * 100).round()
        : 0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          final id = product.id;
          if (id == null) {
            Get.snackbar(
              "Error",
              "This product is unavailable right now",
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            return;
          }
          Get.to(() => ProductDetailsScreen(productId: id));
        },
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(.07)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.18),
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
                    final int cacheW =
                    (constraints.maxWidth * dpr).round().clamp(1, 2000);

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
                              // Product Image → Fade In
                              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                                if (wasSynchronouslyLoaded) return child;
                                return AnimatedOpacity(
                                  opacity: frame == null ? 0 : 1,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.easeOut,
                                  child: child,
                                );
                              },
                              loadingBuilder: (context, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  color: Colors.white.withOpacity(.04),
                                  child: const Center(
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
                                  color: Colors.white.withOpacity(.04),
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
                                  Transform.scale(scale: scale, child: child),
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
                                    border: Border.all(color: Colors.white24),
                                  ),
                                  child: const Text(
                                    "Out of Stock",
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
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "₹${price.toStringAsFixed(0)}",
                            style: const TextStyle(
                              color: primary,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          if (hasDiscount)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                "₹${previousPrice.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  color: Colors.white38,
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
                              cartController: cartController,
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

  static const Color primary = CategoryUiScreen.primary;
  static const Color primaryDark = CategoryUiScreen.primaryDark;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final cartItem = widget.cartController.cartItems
          .firstWhereOrNull((e) => e.itemId == widget.product.id);
      final qty = cartItem?.qty ?? 0;

      return GestureDetector(
        onTapDown: widget.inStock ? (_) => setState(() => _pressed = true) : null,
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
                    attributes: [],
                  ),
                );

                Get.snackbar(
                  "Success",
                  "Added to cart",
                  backgroundColor: primaryDark,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 1),
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      gradient: widget.inStock
                          ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [primary, primaryDark],
                      )
                          : null,
                      color: widget.inStock ? null : Colors.white.withOpacity(.08),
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
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      color: widget.inStock ? Colors.white : Colors.white38,
                      size: 17,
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