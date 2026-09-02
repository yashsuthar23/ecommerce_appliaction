import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/cart_controller.dart';
import '../Controller/address_controller.dart';
import '../Model/cart_model.dart';
import 'add_new_address.dart';
import 'payment_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
import '../Controller/gst_controller.dart';
import '../Controller/delivery_charge_controller.dart';
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = Color(0xFF13A99A);
  static const Color darkBg = Color(0xFF081B2D);
  static const Color darkBg2 = Color(0xFF146E67);

  // Theme-aware tokens — mirrors the pattern already used in
  // login_screen.dart so Light/Dark/System all render correctly.
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  List<Color> get _bgGradient =>
      _isDark ? const [darkBg, darkBg2] : const [Color(0xFFEFFBF9), Color(0xFFD7EFEA)];
  List<Color> get _appBarGradient => _isDark
      ? const [Color(0xFF081B2D), Color(0xFF146E67)]
      : const [Color(0xFFEFFBF9), Color(0xFFD9F0EA)];
  Color get _onBg => _isDark ? Colors.white : const Color(0xFF0B2530);
  Color get _onBgMuted =>
      _isDark ? Colors.white.withOpacity(.7) : const Color(0xFF33555A);
  Color get _onBgFaint =>
      _isDark ? Colors.white.withOpacity(.5) : const Color(0xFF5E7B7F);
  Color get _tileBg =>
      _isDark ? Colors.white.withOpacity(.08) : Colors.white;
  Color get _tileBorder =>
      _isDark ? Colors.white.withOpacity(.08) : const Color(0xFFD8EDEA);
  Color get _dialogBg => _isDark ? darkBg2 : Colors.white;

  final CartController controller = Get.find<CartController>();
  final AddressController addressController =
  Get.isRegistered<AddressController>()
      ? Get.find<AddressController>()
      : Get.put(AddressController());
  final TextEditingController couponController = TextEditingController();

  // ── Coupon state (split into two stackable slots) ──────────────────────
  Map<String, dynamic>? discountCoupon;
  Map<String, dynamic>? shippingCoupon;
  double discountAmount = 0.0;

  // Tracks cart-item itemIds that are mid "slide out + fade" removal
  // animation, so the underlying data can stay in controller.cartItems
  // just long enough for the exit animation to play before the real
  // removeCartItem() call drops it from the list.
  //
  // NOTE: keyed by itemId, not cartId. Locally-added items (before a
  // server round-trip assigns a real cart_id) all default cartId to 0
  // via CartItem.fromJson's `json["cart_id"] ?? 0`, so multiple items
  // could collide on the same cartId — removing one would flag every
  // item sharing that id as "removing" and fade them all out together.
  // itemId is guaranteed unique per cart line (see CartController's own
  // addToCart/increaseQty/decreaseQty, which all key off itemId).
  final Set _removingItemIds = {};

  bool get isCouponApplied => discountCoupon != null || shippingCoupon != null;

  // ── Address requirement ─────────────────────────────────────────────────
  bool get _hasValidAddress {
    final addr = addressController.address.value;
    return addr != null && (addr.shipAddress1 ?? '').trim().isNotEmpty;
  }

  void _syncDeliveryAddress() {
    controller.setDeliveryAddress(addressController.address.value);
  }

  final List<Map<String, dynamic>> coupons = [
    {
      "code": "WELCOME50",
      "title": "50% OFF",
      "desc": "On your first order (Up to \$500)",
      "color": Colors.green,
      "type": "percentage",
      "value": 0.50,
      "maxDiscount": 500.0,
    },
    {
      "code": "SAVE100",
      "title": "Flat \$100 OFF",
      "desc": "Minimum order \$999",
      "color": Colors.orange,
      "type": "flat",
      "value": 100.0,
      "minOrder": 999.0,
    },
    {
      "code": "FREESHIP",
      "title": "Free Delivery",
      "desc": "On all orders",
      "color": Colors.blue,
      "type": "shipping",
      "value": 0.0,
    },
  ];

  @override
  void dispose() {
    couponController.dispose();
    super.dispose();
  }

  /// ==================== Bulk (quantity-based) discount helpers ====================================
  double _bulkDiscountForItem(CartItem item) {
    if (item.qty >= 3) {
      return item.discountPrice * item.qty * 0.08;
    }
    return 0.0;
  }

  double get _totalBulkDiscount {
    double total = 0.0;
    for (final item in controller.cartItems) {
      total += _bulkDiscountForItem(item);
    }
    return total;
  }

  /// ================== Attribute (variant) display helper ======================

  List<Widget> _attributeSpans(CartItem item) {
    return item.attributes.where((attr) => attr.options.isNotEmpty).map((attr) {
      final values = attr.options.map((o) => o.name).join("/");
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _tileBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _tileBorder),
        ),
        child: RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: "${attr.name}: ",
                style: TextStyle(
                  color: _onBgFaint,
                  fontSize: 12,
                ),
              ),
              TextSpan(
                text: values,
                style: TextStyle(
                  color: _onBg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  /// ========================== Coupon application ===================================
  void _applyCouponCode(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (cleanCode.isEmpty) return;

    final couponIndex = coupons.indexWhere((c) => c["code"] == cleanCode);

    if (couponIndex == -1) {
      Get.snackbar(
        "Invalid Coupon",
        "Please enter a valid coupon code",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    final coupon = coupons[couponIndex];
    final subtotal = controller.subtotal;

    if (coupon.containsKey("minOrder") && subtotal < coupon["minOrder"]) {
      Get.snackbar(
        "Order Amount Low",
        "This coupon is valid on orders above \$${coupon["minOrder"]}",
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }

    final bool isShippingCoupon = coupon["type"] == "shipping";

    if (isShippingCoupon &&
        shippingCoupon != null &&
        shippingCoupon!["code"] == cleanCode) {
      Get.snackbar(
        "Already Applied",
        "'$cleanCode' is already active",
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }
    if (!isShippingCoupon &&
        discountCoupon != null &&
        discountCoupon!["code"] == cleanCode) {
      Get.snackbar(
        "Already Applied",
        "'$cleanCode' is already active",
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }

    setState(() {
      if (isShippingCoupon) {
        shippingCoupon = coupon;
      } else {
        discountCoupon = coupon;

        if (coupon["type"] == "percentage") {
          double calculated = subtotal * coupon["value"];
          discountAmount = calculated > coupon["maxDiscount"]
              ? coupon["maxDiscount"]
              : calculated;
        } else if (coupon["type"] == "flat") {
          discountAmount = coupon["value"];
        }
      }
      couponController.clear();
    });

    if (isShippingCoupon) {
      // Push the free-shipping state into the controller so
      // `CartController.shipping`/`total` (and therefore the amount sent
      // to Razorpay) actually reflect the free-delivery coupon.
      controller.setFreeShipping(true);
    } else {
      controller.applyCoupon(cleanCode, discountAmount);
    }

    final combinedNote = (discountCoupon != null && shippingCoupon != null)
        ? " (combined with ${isShippingCoupon ? discountCoupon!["code"] : shippingCoupon!["code"]})"
        : "";

    Get.snackbar(
      "Success",
      "Coupon '$cleanCode' Applied Successfully!$combinedNote",
      backgroundColor: primary,
      colorText: Colors.white,
    );
  }

  void _removeDiscountCoupon() {
    setState(() {
      discountCoupon = null;
      discountAmount = 0.0;
    });
    controller.resetCoupon();
  }

  void _removeShippingCoupon() {
    setState(() {
      shippingCoupon = null;
    });
    // Keep the controller's free-shipping flag in sync so shipping
    // charges reappear in `total` once FREESHIP is removed.
    controller.setFreeShipping(false);
  }

  void _resetAllCoupons() {
    setState(() {
      discountCoupon = null;
      shippingCoupon = null;
      discountAmount = 0.0;
      couponController.clear();
    });
    controller.resetCoupon();
    // Also clear the free-shipping flag on a full reset (e.g. Clear Cart).
    controller.setFreeShipping(false);
  }

  /// Re-checks the active discount coupon against the current subtotal
  void _revalidateCoupons() {
    if (discountCoupon == null) return;
    final coupon = discountCoupon!;
    final subtotal = controller.subtotal;

    if (coupon.containsKey("minOrder") && subtotal < coupon["minOrder"]) {
      _removeDiscountCoupon();
      Get.snackbar(
        "Coupon Removed",
        "'${coupon["code"]}' no longer applies to this order",
        backgroundColor: Colors.orangeAccent,
        colorText: Colors.white,
      );
      return;
    }

    if (coupon["type"] == "percentage") {
      setState(() {
        double calculated = subtotal * coupon["value"];
        discountAmount = calculated > coupon["maxDiscount"]
            ? coupon["maxDiscount"]
            : calculated;
      });
      controller.applyCoupon(coupon["code"], discountAmount);
    }
  }

  /// Starts the "slide out + fade" exit animation for a cart item, then
  /// performs the real removal once the animation finishes.
  void _requestRemoveItem(CartItem item) {
    setState(() => _removingItemIds.add(item.itemId));
  }

  void _onRemoveAnimationComplete(CartItem item) {
    controller.removeCartItem(item);
    _revalidateCoupons();

    if (mounted) {
      setState(() => _removingItemIds.remove(item.itemId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -100,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: primary.withOpacity(.08),
                ),
              ),
            ),

            Positioned(
              bottom: -80,
              left: -80,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isDark ? Colors.white.withOpacity(.04) : primary.withOpacity(.05),
                ),
              ),
            ),

            SafeArea(
              child: Obx(() {
                final cartEmpty = controller.cartItems.isEmpty;

                if (cartEmpty) {
                  return _emptyCart();
                }

                return CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    SliverAppBar(
                      pinned: true,
                      floating: false,
                      snap: false,
                      elevation: 0,
                      toolbarHeight: 90,
                      automaticallyImplyLeading: false,
                      backgroundColor: Colors.transparent,

                      flexibleSpace: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: _appBarGradient,
                          ),
                        ),
                      ),

                      titleSpacing: 18,

                      title: Row(
                        children: [
                          // Back Button
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: _tileBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _tileBorder),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => Get.back(),
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: _onBg,
                                size: 18,
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Title
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "My Cart",
                                      style: TextStyle(
                                        color: _onBg,
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: .3,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: primary.withOpacity(.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.shopping_cart_outlined,
                                        color: primary,
                                        size: 18,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Review your items",
                                  style: TextStyle(
                                    color: _onBgMuted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      actions: [
                        Padding(
                          padding: const EdgeInsets.only(right: 18),
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(.12),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.redAccent.withOpacity(.15),
                              ),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _showClearCartDialog,
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (!cartEmpty) ...[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                              context,
                              index,
                              ) {
                            return Obx(() {
                              if (index >= controller.cartItems.length) {
                                return const SizedBox.shrink();
                              }
                              final item = controller.cartItems[index];
                              // Fade + Slide Up entrance, Slide Out + Fade exit
                              return _CartItemCard(
                                key: ValueKey(item.itemId),
                                item: item,
                                index: index,
                                attributeSpans: _attributeSpans(item),
                                bulkDiscount: _bulkDiscountForItem(item),
                                isRemoving: _removingItemIds.contains(
                                  item.itemId,
                                ),
                                onIncrease: () {
                                  controller.increaseQty(index);
                                  _revalidateCoupons();
                                },
                                onDecrease: () {
                                  controller.decreaseQty(index);
                                  _revalidateCoupons();
                                },
                                onRemoveRequested: () =>
                                    _requestRemoveItem(item),
                                onRemoveAnimationComplete: () =>
                                    _onRemoveAnimationComplete(item),
                              );
                            });
                          }, childCount: controller.cartItems.length),
                        ),
                      ),
                      //  SliverToBoxAdapter(child: _trustBadgesFooter()),
                    ] else
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 30,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.shopping_cart_outlined,
                                size: 50,
                                color: _onBgFaint,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                "Your cart is empty",
                                style: TextStyle(
                                  color: _onBgMuted,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Price summary + checkout button now scroll together
                    // with the rest of the page, so short screens can
                    // scroll down to reach them instead of them being cut
                    // off by a fixed, non-scrolling bottom section.
                    if (!cartEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          child: _bottomSection(),
                        ),
                      )
                    else
                      const SliverToBoxAdapter(child: SizedBox(height: 20)),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 130,
            width: 130,
            decoration: BoxDecoration(
              color: _tileBg,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: _tileBorder),
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 70,
              color: primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            "Your Cart Is Empty",
            style: TextStyle(
              color: _onBg,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Looks like you haven't added\nanything yet",
            textAlign: TextAlign.center,
            style: TextStyle(color: _onBgMuted),
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog() {
    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xffF5EFF7),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Clear Cart",
                style: TextStyle(
                  fontSize: 24,
                  color: Color(0xff30303A),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Remove all items from cart?",
                style: TextStyle(fontSize: 14, color: Color(0xff55515C)),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text(
                      "No",
                      style: TextStyle(color: Color(0xff66508E), fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 15),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffFF4949),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () {
                      controller.clearCart();
                      _resetAllCoupons();
                      Get.back();
                    },
                    child: const Text(
                      "Yes",
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ==================== Required delivery-address section ====================
  /// Shows the currently saved AddressData (single shipping address, since
  /// AddressController only ever holds one) or, if none is saved yet, a
  /// clearly-flagged "required" prompt. Tapping either state opens
  /// AddNewAddressScreen so the user can add/change it before checkout.
  Widget _addressSection() {
    return Obx(() {
      final addr = addressController.address.value;
      final hasAddress = _hasValidAddress;

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: _tileBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasAddress ? _tileBorder : Colors.redAccent.withOpacity(.4),
          ),
        ),
        child: _PressScaleButton(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            await Get.to(() => const AddNewAddressScreen());
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (hasAddress ? primary : Colors.redAccent)
                        .withOpacity(.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    hasAddress
                        ? Icons.location_on
                        : Icons.location_off_outlined,
                    color: hasAddress ? primary : Colors.redAccent,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasAddress ? "Deliver to" : "Add Delivery Address",
                        style: TextStyle(
                          color: hasAddress ? _onBg : Colors.redAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasAddress
                            ? [
                          addr!.shipAddress1,
                          addr.shipAddress2,
                          addr.shipCity,
                          addr.shipZip,
                        ]
                            .where((e) => (e ?? '').trim().isNotEmpty)
                            .join(", ")
                            : "Required to proceed to checkout",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _onBgMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  hasAddress ? "Change" : "Add",
                  style: TextStyle(
                    color: primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: primary,
                  size: 12,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _bottomSection() {
    return Obx(() {
      _syncDeliveryAddress();
      final subtotal = controller.subtotal;
      final isFreeShip = shippingCoupon != null;
      final shipping = isFreeShip ? 0.0 : controller.shipping;
      final bulkDiscount = _totalBulkDiscount;

      final gstAmount = controller.isInterState
          ? controller.igst
          : controller.cgst + controller.sgst;
      final rawTotal =
          subtotal + shipping - discountAmount - bulkDiscount + gstAmount;
      final finalTotal = rawTotal < 0 ? 0.0 : rawTotal;

      return Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        decoration: BoxDecoration(
          color: _isDark ? Colors.black.withOpacity(.25) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(35)),
          border: Border.all(color: _tileBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_isDark ? .25 : .08),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _addressSection(),
              const SizedBox(height: 16),
              _couponSection(),
              const SizedBox(height: 16),
              _priceRow("Subtotal", subtotal),
              const SizedBox(height: 8),
              _priceRow(
                "Shipping",
                shipping,
                trailingText: isFreeShip
                    ? "FREE"
                    : DeliveryChargeCalculator.label(
                        addressController.address.value,
                      ),
              ),
              if (bulkDiscount > 0) ...[
                const SizedBox(height: 8),
                _priceRow("Bulk Savings", -bulkDiscount, isDiscount: true),
              ],
              if (discountCoupon != null && discountAmount > 0) ...[
                const SizedBox(height: 8),
                _priceRow("Discount", -discountAmount, isDiscount: true),
              ],
              const SizedBox(height: 8),
              if (!controller.isInterState) ...[
                _priceRow(
                  "CGST${controller.hasMixedGstRates ? '' : ' (${(controller.cartItems.first.gstRate / 2).toStringAsFixed(0)}%)'}",
                  controller.cgst,
                ),
                const SizedBox(height: 8),
                _priceRow(
                  "SGST${controller.hasMixedGstRates ? '' : ' (${(controller.cartItems.first.gstRate / 2).toStringAsFixed(0)}%)'}",
                  controller.sgst,
                ),
              ] else ...[
                _priceRow(
                  "IGST${controller.hasMixedGstRates ? '' : ' (${controller.cartItems.first.gstRate.toStringAsFixed(0)}%)'}",
                  controller.igst,
                ),
              ],
              const SizedBox(height: 3),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "GST is added to the subtotal",
                  style: TextStyle(color: _onBgFaint, fontSize: 11),
                ),
              ),
              Divider(color: _tileBorder, height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total",
                    style: TextStyle(
                      color: _onBgMuted,
                      fontSize: 16,
                    ),
                  ),
                  _AnimatedPriceText(
                    value: finalTotal,
                    style: TextStyle(
                      color: _onBg,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              _CheckoutButton(
                enabled: true,
                // Runs synchronously, BEFORE the loading spinner shows, so
                // an invalid address just snackbars without ever flashing
                // "Processing...".
                validate: () {
                  if (!_hasValidAddress) {
                    Get.snackbar(
                      "Address Required",
                      "Please add a delivery address before checkout",
                      backgroundColor: Colors.redAccent,
                      colorText: Colors.white,
                    );
                    return false;
                  }
                  return true;
                },
                onProceed: () async {
                  await Get.to(() => const PaymentScreen());
                },
              ),
            ],
          ),
        ),
      );
    });
  }

  /// Pop + Fade entrance for applied coupon chips.
  Widget _couponChip(String label, VoidCallback onRemove) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(label),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: t.clamp(0.0, 1.0), child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8, top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.greenAccent.withOpacity(.25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.greenAccent,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 6),
            GestureDetector(
              onTap: onRemove,
              child: const Icon(Icons.close, color: Colors.redAccent, size: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _couponSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _tileBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _tileBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: isCouponApplied
                ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  children: [
                    if (discountCoupon != null)
                      _couponChip(
                        "${discountCoupon!["code"]} · -\$${discountAmount.toStringAsFixed(0)}",
                        _removeDiscountCoupon,
                      ),
                    if (shippingCoupon != null)
                      _couponChip(
                        "${shippingCoupon!["code"]} · Free Delivery",
                        _removeShippingCoupon,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                if (discountCoupon != null && shippingCoupon == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      "Tip: FREESHIP can be combined with this coupon",
                      style: TextStyle(
                        color: _onBgFaint,
                        fontSize: 11,
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            )
                : const SizedBox.shrink(),
          ),

          _PressScaleButton(
            onTap: _showCouponBottomSheet,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _isDark ? Colors.white.withOpacity(.04) : const Color(0xFFF2FAF8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _tileBorder),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_offer_outlined, color: primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "View All Coupons",
                      style: TextStyle(
                        color: _onBg,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const _FlowingChevrons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCouponBottomSheet() {
    Get.bottomSheet(
      Container(
        height: Get.height * 0.6,
        decoration: BoxDecoration(
          color: _dialogBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: _onBgFaint,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Available Coupons",
              style: TextStyle(
                color: _onBg,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "One discount coupon + FREESHIP can be combined",
              style: TextStyle(
                color: _onBgFaint,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: coupons.length,
                itemBuilder: (context, index) {
                  final coupon = coupons[index];
                  final bool isShipping = coupon["type"] == "shipping";
                  final bool isThisCouponApplied = isShipping
                      ? shippingCoupon != null &&
                      shippingCoupon!["code"] == coupon["code"]
                      : discountCoupon != null &&
                      discountCoupon!["code"] == coupon["code"];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _tileBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _tileBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (coupon["color"] as Color).withOpacity(.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.local_offer,
                            color: coupon["color"],
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                coupon["code"],
                                style: TextStyle(
                                  color: _onBg,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                coupon["title"],
                                style: TextStyle(
                                  color: coupon["color"],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                coupon["desc"],
                                style: TextStyle(
                                  color: _onBgMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          decoration: BoxDecoration(
                            gradient: isThisCouponApplied
                                ? null
                                : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [primary, primaryDark],
                            ),
                            color: isThisCouponApplied
                                ? const Color(0xFF0F7A72)
                                : null,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: isThisCouponApplied
                                  ? null
                                  : () {
                                Get.back();
                                _applyCouponCode(coupon["code"]);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                child: Text(
                                  isThisCouponApplied ? "APPLIED" : "APPLY",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: isThisCouponApplied
                                        ? Colors.white70
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _priceRow(
      String title,
      double value, {
        bool big = false,
        bool isDiscount = false,
        String? trailingText,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(color: _onBgMuted, fontSize: big ? 16 : 15),
        ),
        trailingText != null
            ? Text(
          trailingText,
          style: TextStyle(
            color: isDiscount ? Colors.greenAccent : _onBg,
            fontSize: big ? 22 : 16,
            fontWeight: FontWeight.bold,
          ),
        )
            : _AnimatedPriceText(
          value: value,
          isDiscount: isDiscount,
          style: TextStyle(
            color: isDiscount ? Colors.greenAccent : _onBg,
            fontSize: big ? 22 : 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// ==================== Animated Number ====================
/// Smoothly tweens a price display between its old and new value whenever
/// `value` changes (qty changes, coupon applied/removed, item removed…).
class _AnimatedPriceText extends StatelessWidget {
  final double value;
  final TextStyle style;
  final bool isDiscount;

  const _AnimatedPriceText({
    required this.value,
    required this.style,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: value, end: value),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        final display = isDiscount ? animatedValue.abs() : animatedValue;
        final prefix = isDiscount ? "-\$" : "\$";
        return Text(
          "$prefix${display.toStringAsFixed(2)}",
          style: style,
        );
      },
    );
  }
}

/// ==================== Cart item card: entrance + exit ====================
/// Wraps a single cart row with:
///  - Fade + Slide Up on first mount (staggered by index)
///  - Scale + Number Pop on the quantity control
///  - Slide Out + Fade before the item is actually removed
class _CartItemCard extends StatefulWidget {
  final CartItem item;
  final int index;
  final List<Widget> attributeSpans;
  final double bulkDiscount;
  final bool isRemoving;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemoveRequested;
  final VoidCallback onRemoveAnimationComplete;

  const _CartItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.attributeSpans,
    required this.bulkDiscount,
    required this.isRemoving,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemoveRequested,
    required this.onRemoveAnimationComplete,
  });

  @override
  State<_CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<_CartItemCard>
    with TickerProviderStateMixin {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = _CartScreenState.primaryDark;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _onBg => _isDark ? Colors.white : const Color(0xFF0B2530);
  Color get _onBgMuted =>
      _isDark ? Colors.white.withOpacity(.7) : const Color(0xFF33555A);
  Color get _onBgFaint =>
      _isDark ? Colors.white.withOpacity(.5) : const Color(0xFF7C9599);
  Color get _tileBg =>
      _isDark ? Colors.white.withOpacity(.08) : Colors.white;
  Color get _tileBorder =>
      _isDark ? Colors.white.withOpacity(.08) : const Color(0xFFD8EDEA);
  Color get _imgPlaceholderBg =>
      _isDark ? Colors.white.withOpacity(.06) : const Color(0xFFF2FAF8);

  late final AnimationController _entryController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );
  late final Animation<double> _entryFade = CurvedAnimation(
    parent: _entryController,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _entrySlide =
  Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(
    CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
  );

  late final AnimationController _exitController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _exitFade = CurvedAnimation(
    parent: _exitController,
    curve: Curves.easeIn,
  );
  late final Animation<Offset> _exitSlide =
  Tween<Offset>(begin: Offset.zero, end: const Offset(1.0, 0)).animate(
    CurvedAnimation(parent: _exitController, curve: Curves.easeInCubic),
  );

  bool _exitStarted = false;

  @override
  void initState() {
    super.initState();
    // Staggered fade + slide-up entrance, capped so long lists don't get a
    // sluggish final delay.
    final delayMs = (widget.index.clamp(0, 8)) * 60;
    Future.delayed(Duration(milliseconds: delayMs), () {
      if (mounted) _entryController.forward();
    });
  }

  @override
  void didUpdateWidget(covariant _CartItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRemoving && !_exitStarted) {
      _exitStarted = true;
      _exitController.forward().whenComplete(() {
        widget.onRemoveAnimationComplete();
      });
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  void _handleRemoveTap() {
    if (_exitStarted) return;
    widget.onRemoveRequested();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final canDecrease = item.qty > 1;
    final canIncrease = item.qty < 10;
    final hasBulkDiscount = widget.bulkDiscount > 0;

    final double originalPrice = item.previousPrice;
    final bool hasOriginalPrice = originalPrice > item.discountPrice;
    final double totalSavings = hasOriginalPrice
        ? (originalPrice - item.discountPrice)
        : 0.0;

    Widget card = Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _tileBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _tileBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDark ? .25 : .06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 480;
          final priceBlock = _priceBlock(
            hasOriginalPrice,
            originalPrice,
            totalSavings,
          );
          final imageBlock = _imageWithBadge(hasBulkDiscount);
          final middleBlock = _middleContent(
            hasBulkDiscount,
            canDecrease,
            canIncrease,
          );

          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                imageBlock,
                const SizedBox(width: 18),
                Expanded(child: middleBlock),
                const SizedBox(width: 16),
                priceBlock,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  imageBlock,
                  const SizedBox(width: 14),
                  Expanded(child: middleBlock),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: _tileBorder, height: 1),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: priceBlock),
            ],
          );
        },
      ),
    );

    return AnimatedBuilder(
      animation: Listenable.merge([_entryController, _exitController]),
      builder: (context, child) {
        return Opacity(
          opacity: _entryFade.value * (1 - _exitFade.value),
          child: Transform.translate(
            offset: Offset(
              _exitSlide.value.dx * 300,
              _entrySlide.value.dy * 110,
            ),
            child: child,
          ),
        );
      },
      child: card,
    );
  }

  Widget _imageWithBadge(bool hasBulkDiscount) {
    final item = widget.item;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(.15)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              item.photo,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.image_not_supported, color: Colors.black38),
            ),
          ),
        ),
        if (hasBulkDiscount)
          Positioned(
            top: -6,
            left: -6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(.3), blurRadius: 6),
                ],
              ),
              child: const Text(
                "8% OFF",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _middleContent(
      bool hasBulkDiscount,
      bool canDecrease,
      bool canIncrease,
      ) {
    final item = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: _onBg,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (widget.attributeSpans.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 8, children: widget.attributeSpans),
        ],
        if (hasBulkDiscount) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_offer,
                  color: Colors.amberAccent,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Text(
                  "Bulk 8% OFF  •  -\$${widget.bulkDiscount.toStringAsFixed(0)}",
                  style: const TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: _tileBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _tileBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _qtyButton(Icons.remove, widget.onDecrease, enabled: canDecrease),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: Tween<double>(begin: 0.3, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: Text(
                    "${item.qty}",
                    key: ValueKey<int>(item.qty),
                    style: TextStyle(
                      color: _onBg,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              _qtyButton(Icons.add, widget.onIncrease, enabled: canIncrease),
            ],
          ),
        ),
        if (item.qty < 3) ...[
          const SizedBox(height: 8),
          Text(
            "Add ${3 - item.qty} more for 8% bulk discount",
            style: TextStyle(color: _onBgFaint, fontSize: 11),
          ),
        ],
      ],
    );
  }

  Widget _priceBlock(
      bool hasOriginalPrice,
      double originalPrice,
      double totalSavings,
      ) {
    final item = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _AnimatedPriceText(
          value: item.discountPrice,
          style: TextStyle(
            color: _onBg,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (hasOriginalPrice) ...[
          const SizedBox(height: 4),
          Text(
            "\$${originalPrice.toStringAsFixed(2)}",
            style: TextStyle(
              color: _onBgFaint,
              fontSize: 14,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
        if (totalSavings > 0) ...[
          const SizedBox(height: 6),
          Text(
            "You save \$${totalSavings.toStringAsFixed(0)}",
            style: TextStyle(
              color: primary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 14),
        _PressScaleButton(
          borderRadius: BorderRadius.circular(12),
          onTap: _handleRemoveTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.redAccent.withOpacity(.3)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.delete_outline, color: Colors.redAccent, size: 16),
                SizedBox(width: 6),
                Text(
                  "Remove",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap, {bool enabled = true}) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          gradient: enabled
              ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [primary, primaryDark],
          )
              : null,
          color: enabled ? null : Colors.grey.withOpacity(.3),
          borderRadius: BorderRadius.circular(10),
          boxShadow: enabled
              ? [
            BoxShadow(
              color: primary.withOpacity(.35),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ]
              : [],
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    );
  }
}

/// Three chevrons (">>>") that each fade in/out and nudge right in a
/// staggered loop — reads as a continuous "flow" pointing forward, used as
/// the trailing icon on "View All Coupons".
class _FlowingChevrons extends StatefulWidget {
  const _FlowingChevrons();

  @override
  State<_FlowingChevrons> createState() => _FlowingChevronsState();
}

class _FlowingChevronsState extends State<_FlowingChevrons>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  static final Color _primary = _CartScreenState.primary;

  double _chevronOpacity(double t, double delay) {
    final local = (t + delay) % 1.0;
    final rise = (local * 2).clamp(0.0, 1.0);
    final fall = ((local - 0.5) * 2).clamp(0.0, 1.0);
    final value = local < 0.5 ? rise : (1 - fall);
    return value.clamp(0.15, 1.0);
  }

  double _chevronOffset(double t, double delay) {
    final local = (t + delay) % 1.0;
    return local * 4;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _chevron(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Transform.translate(
          offset: Offset(_chevronOffset(t, delay), 0),
          child: Opacity(
            opacity: _chevronOpacity(t, delay),
            child:  Icon(
              Icons.chevron_right_rounded,
              color: _primary,
              size: 16,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 28,
      height: 16,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(left: 0, child: _chevron(0.0)),
          Positioned(left: 6, child: _chevron(0.15)),
          Positioned(left: 12, child: _chevron(0.3)),
        ],
      ),
    );
  }
}

/// A lightweight tap-scale wrapper — shrinks slightly on press-down and
/// springs back on release, giving flat list-style buttons (like "View All
/// Coupons", the address card, and per-item "Remove") the same tactile,
/// pressable feel as the gradient CTA buttons elsewhere on this screen.
/// Keeps the existing ripple via InkWell, just adds a scale animation
/// around it.
class _PressScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final BorderRadius borderRadius;

  const _PressScaleButton({
    required this.child,
    required this.onTap,
    required this.borderRadius,
  });

  @override
  State<_PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<_PressScaleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    lowerBound: 0.0,
    upperBound: 1.0,
    value: 0.0,
  );

  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: 0.96,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) => _controller.forward();

  void _onTapUp(TapUpDetails _) => _controller.reverse();

  void _onTapCancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) {
          return Transform.scale(scale: _scale.value, child: child);
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: widget.borderRadius,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// A single black arrow that continuously nudges right and fades, looping —
/// a subtle "proceed" cue placed next to the checkout label. Self-contained
/// (owns its own AnimationController) so it can drop into any button.
class _FlowingArrow extends StatefulWidget {
  const _FlowingArrow();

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
      width: 28,
      height: 20,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final opacity = t < 0.5 ? (t * 2) : (2 - t * 2);
          return Transform.translate(
            offset: Offset(t * 10, 0),
            child: Opacity(
              opacity: opacity.clamp(0.15, 1.0),
              child: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.black,
                size: 20,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// ==================== Checkout: Loading → Navigation ====================
/// Proceed To Checkout → ⏳ Processing... → ✓ Ready → navigates.
/// Three-stage AnimatedSwitcher morph. `onPrepare` (optional) can run real
/// pre-checkout work; if omitted a short delay stands in so the morph still
/// reads clearly. `onProceed` fires only after the "Ready" beat, and is
/// awaited so the button resets to idle once the user returns from payment.
enum _CheckoutStage { idle, loading, success }

class _CheckoutButton extends StatefulWidget {
  final Future<void> Function() onProceed;
  final Future<void> Function()? onPrepare;
  final bool Function()? validate;
  final bool enabled;

  const _CheckoutButton({
    required this.onProceed,
    this.onPrepare,
    this.validate,
    this.enabled = true,
  });

  @override
  State<_CheckoutButton> createState() => _CheckoutButtonState();
}

class _CheckoutButtonState extends State<_CheckoutButton> {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = _CartScreenState.primaryDark;
  static const Color successGreen = Color(0xFF2ED47A);

  _CheckoutStage _stage = _CheckoutStage.idle;

  Future<void> _handleTap() async {
    if (_stage != _CheckoutStage.idle || !widget.enabled) return;

    if (widget.validate != null && !widget.validate!()) return;

    setState(() => _stage = _CheckoutStage.loading);
    await (widget.onPrepare?.call() ??
        Future.delayed(const Duration(milliseconds: 700)));
    if (!mounted) return;

    setState(() => _stage = _CheckoutStage.success);
    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    await widget.onProceed();
    if (mounted) setState(() => _stage = _CheckoutStage.idle);
  }

  Color get _bgTint {
    switch (_stage) {
      case _CheckoutStage.success:
        return successGreen;
      default:
        return primary;
    }
  }

  Widget _content() {
    switch (_stage) {
      case _CheckoutStage.loading:
        return const Row(
          key: ValueKey('loading'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation(Colors.black),
              ),
            ),
            SizedBox(width: 12),
            Text(
              "Processing...",
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
          ],
        );
      case _CheckoutStage.success:
        return const Row(
          key: ValueKey('success'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.black, size: 22),
            SizedBox(width: 10),
            Text(
              "Ready",
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
          ],
        );
      case _CheckoutStage.idle:
        return Row(
          key: const ValueKey('idle'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              "Proceed To Checkout",
              style: TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(width: 4),
            _FlowingArrow(),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [_bgTint, _stage == _CheckoutStage.success
                ? successGreen.withOpacity(.75)
                : primaryDark],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _bgTint.withOpacity(_stage == _CheckoutStage.loading ? .15 : .35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _handleTap,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                  ),
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: _content(),
            ),
          ),
        ),
      ),
    );
  }
}