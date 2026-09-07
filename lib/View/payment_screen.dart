import 'dart:math' as math;

import '../Controller/cart_controller.dart';
import '../Controller/razorpay_controller.dart';
import '../Model/cart_model.dart';
import '../View/address_screen.dart';
import '../View/order_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../Controller/address_controller.dart';
import '../Controller/order_controller.dart';
import '../Controller/profile_controller.dart';
import 'category_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
import '../Controller/gst_controller.dart';
import '../Controller/delivery_charge_controller.dart';
import '../Controller/wallet_controller.dart';
import '../Controller/local_order_wallet_store.dart';
/// Stages the "Proceed To Checkout" button morphs through:
/// idle -> processing (address check / prep) -> ready (brief pulse right
/// before Razorpay's native sheet opens) -> back to idle once the user
/// returns from the gateway (failure or external wallet). On success we
/// navigate away entirely (see _PlacingOrderScreen), so "processing" is
/// never shown again on this screen after a successful payment.
enum _CheckoutStage { idle, processing, ready }

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = Color(0xFF0E9C90);
  static const Color darkBg = Color(0xFF081B29);

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.10);
  List<Color> _bgGradient = const [Color(0xFF081B29), Color(0xFF0E3B3B), Color(0xFF14766B)];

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
      _bgGradient = const [Color(0xFF081B29), Color(0xFF0E3B3B), Color(0xFF14766B)];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldBg = const Color(0xFFF1FAF8);
      _bgGradient = const [Color(0xFFEFFBF9), Color(0xFFE3F5F2), Color(0xFFD7EFEA)];
    }
  }

  final CartController cartController = Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController());
  final AddressController addressController =
  Get.isRegistered<AddressController>()
      ? Get.find<AddressController>()
      : Get.put(AddressController());
  final OrderController orderController = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());
  final ProfileController profileController =
  Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(ProfileController());
  final RazorpayController razorpayController =
  Get.isRegistered<RazorpayController>()
      ? Get.find<RazorpayController>()
      : Get.put(RazorpayController(), permanent: true);

  bool _isProcessingPayment = false;
  bool _isCheckingAddress = false;

  // ⭐ Morph state for the checkout button.
  _CheckoutStage _checkoutStage = _CheckoutStage.idle;

  // Set once payment is actually initiated (sent to backend with the order).
  String selectedMethodType = '';

  // ⭐ Payment-failed shake trigger — bumped every time a failure happens so
  // the button/summary area can shake even if the same error repeats.
  int _shakeTick = 0;

  double get subtotal => cartController.subtotal;

  double get shipping {
    final address = Get.isRegistered<AddressController>()
        ? Get.find<AddressController>().address.value
        : null;
    cartController.setDeliveryAddress(address);
    return cartController.shipping;
  }

  double get discount => cartController.discountAmount.value;

  // quantity-based bulk discount (matches Cart screen's "Bulk Savings"
  // row) — surfaced here too so this Price Summary and the amount actually
  // sent to Razorpay (`total`, below) both add up the exact same way.
  double get bulkDiscount => cartController.bulkDiscount;

  double get total => cartController.total;

  // ⭐ Wallet-at-checkout: lets the user cover all or part of the order
  // total from their in-app wallet balance (see wallet_controller.dart).
  final WalletController walletController = Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController(), permanent: true);
  bool _useWallet = false;

  double get walletApplied =>
      _useWallet ? math.min(walletController.balance.value, total) : 0.0;

  double get payableAmount => total - walletApplied;

  bool get _buttonBusy => _isProcessingPayment || _isCheckingAddress;

  @override
  void initState() {
    super.initState();
    // Reset in case this State is being reused / re-entered.
    _isProcessingPayment = false;
    _checkoutStage = _CheckoutStage.idle;
    razorpayController.onSuccess = _handlePaymentSuccess;
    razorpayController.onError = _handlePaymentError;
    razorpayController.onExternalWallet = _handleExternalWallet;

    // Make sure we have the latest address as soon as the screen loads,
    // so `_openPaymentGateway` doesn't wrongly think there's no address.
    if (addressController.address.value == null) {
      addressController.fetchAddress();
    }
  }

  @override
  void dispose() {
    // Stop receiving callbacks meant for this screen; the controller
    // itself stays alive since it's shared/permanent.
    razorpayController.clearCallbacks();
    super.dispose();
  }

  // ⭐ Amazon/Flipkart-style flow: the moment Razorpay's sheet reports
  // success, jump straight to a dedicated full-screen "Placing your
  // order..." page. Since a `_AwaitingPaymentScreen` was already pushed
  // on top of Checkout right before Razorpay opened (see
  // `_openPaymentGateway`), this Get.off just replaces THAT screen —
  // Checkout underneath is never touched, so there's no flash back to it.
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Get.off(
          () => _PlacingOrderScreen(
        razorpayPaymentId: response.paymentId,
        paymentMethod: 'razorpay',
        walletAmountUsed: walletApplied,
      ),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    // Pop the `_AwaitingPaymentScreen` pushed before Razorpay opened —
    // it's always on top at this point — back to Checkout.
    Get.back();
    setState(() {
      _isProcessingPayment = false;
      _checkoutStage = _CheckoutStage.idle;
      _shakeTick++; // ⭐ Payment Failed — Shake + Fade
    });
    Get.snackbar(
      "Payment Failed",
      response.message ?? "Payment was cancelled or failed.",
      backgroundColor: Colors.redAccent,
      colorText: _onBg,
      duration: const Duration(seconds: 5),
      // ⭐ NEW: Retry button — re-runs the same gateway flow immediately
      // instead of making the user hunt for the Pay button again.
      mainButton: TextButton(
        onPressed: () {
          Get.closeCurrentSnackbar();
          _openPaymentGateway();
        },
        child: const Text(
          "RETRY",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    // Pop the `_AwaitingPaymentScreen` pushed before Razorpay opened —
    // it's always on top at this point — back to Checkout.
    Get.back();
    setState(() {
      _isProcessingPayment = false;
      _checkoutStage = _CheckoutStage.idle;
    });
    Get.snackbar(
      "External Wallet Selected",
      response.walletName ?? "",
      backgroundColor: Colors.orangeAccent,
      colorText: _onBg,
    );
  }

  Map<String, dynamic>? _buildAddressJson() {
    if (addressController.address.value == null) {
      Get.snackbar(
        "Address Required",
        "Please add delivery address",
        backgroundColor: Colors.orangeAccent,
        colorText: _onBg,
      );
      return null;
    }

    final user = profileController.user.value;
    final addressJson = addressController.address.value!.toJson();
    addressJson.addAll({
      "ship_first_name": user?.firstName ?? "",
      "ship_last_name": user?.lastName ?? "",
      "ship_phone": user?.phone ?? "",
      "ship_email": user?.email ?? "",
    });
    return addressJson;
  }

  /// Opens Razorpay's own checkout UI directly.
  ///
  /// ⭐ Drives the button morph: idle -> processing (while we check/fetch
  /// the address) -> ready (a brief pulse right before Razorpay's native
  /// sheet takes over the screen). If anything fails along the way we drop
  /// straight back to idle. On success we never come back to idle here —
  /// see `_handlePaymentSuccess`, which navigates away instead.
  Future<void> _openPaymentGateway() async {
    if (_isProcessingPayment) return;

    setState(() => _checkoutStage = _CheckoutStage.processing);

    // If we don't have an address yet, try fetching it once before giving up
    // (it may simply not have loaded yet), then fall back to sending the
    // user to add one.
    if (addressController.address.value == null) {
      if (_isCheckingAddress) return;
      setState(() => _isCheckingAddress = true);
      try {
        await addressController.fetchAddress();
      } catch (e) {
        debugPrint('fetchAddress failed: $e');
      }
      if (mounted) setState(() => _isCheckingAddress = false);

      if (addressController.address.value == null) {
        if (mounted) setState(() => _checkoutStage = _CheckoutStage.idle);
        Get.snackbar(
          "Address Required",
          "Please add delivery address first",
          backgroundColor: Colors.orangeAccent,
          colorText: _onBg,
        );
        await Get.to(() => AddressScreen());
        await addressController.fetchAddress();
        return;
      }
    }

    final addressJson = _buildAddressJson();
    if (addressJson == null) {
      if (mounted) setState(() => _checkoutStage = _CheckoutStage.idle);
      return;
    }

    // ⭐ Wallet-at-checkout: snapshot how much of the order is covered by
    // wallet balance right now, and how much (if any) still needs to go
    // through the payment gateway.
    final walletUsed = walletApplied;
    final payable = total - walletUsed;

    if (payable <= 0.01) {
      // Wallet covers the whole order — skip the gateway entirely.
      setState(() {
        _isProcessingPayment = true;
        _checkoutStage = _CheckoutStage.ready;
      });
      Get.off(
            () => _PlacingOrderScreen(
          paymentMethod: 'wallet',
          walletAmountUsed: walletUsed,
        ),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 300),
      );
      return;
    }

    selectedMethodType = 'razorpay';

    setState(() => _isProcessingPayment = true);

    // Brief "Ready" pulse so the morph reads clearly before the native
    // Razorpay sheet covers the screen.
    setState(() => _checkoutStage = _CheckoutStage.ready);
    await Future.delayed(const Duration(milliseconds: 380));
    if (!mounted) return;

    // ⭐ Push a lightweight waiting screen ON TOP of Checkout *before*
    // opening Razorpay's native UI. Razorpay's own closing/success
    // animation takes a moment to hand control back to Flutter — without
    // this, whatever briefly becomes visible during that handoff is
    // Checkout itself (a visible "flash back"). With this screen already
    // sitting on top, the handoff reveals THIS screen instead, and
    // `_handlePaymentSuccess` / `_handlePaymentError` simply replace or
    // pop it — Checkout is never seen again mid-flow.
    Get.to(
          () => const _AwaitingPaymentScreen(),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 200),
    );

    try {
      razorpayController.openCheckout(
        // Only charge whatever the wallet doesn't already cover.
        amount: payable,
        name: 'eMart',
        description: 'Order Payment',
        contact: profileController.user.value?.phone ?? '7016236558',
        email: profileController.user.value?.email ?? 'test@example.com',
      );
    } catch (e) {
      debugPrint('openCheckout failed: $e');
      // Gateway never actually opened — remove the waiting screen too.
      Get.back();
      if (mounted) {
        setState(() {
          _isProcessingPayment = false;
          _checkoutStage = _CheckoutStage.idle;
          _shakeTick++; // ⭐ Shake + Fade on failure
        });
      }
      Get.snackbar(
        "Payment Error",
        "Could not open payment gateway.",
        backgroundColor: Colors.redAccent,
        colorText: _onBg,
        duration: const Duration(seconds: 5),
        mainButton: TextButton(
          onPressed: () {
            Get.closeCurrentSnackbar();
            _openPaymentGateway();
          },
          child: const Text(
            "RETRY",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      body: Container(
        color: _isDark ? darkBg : const Color(0xFFEFFBF9),
        child: SafeArea(
          child: Column(
            children: [
              // ⭐ Header — Fade + Slide Down (plays once, on screen open).
              _FadeSlideDown(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    children: [
                      // ⭐ Back Button — Scale + Fade In.
                      _ScaleFadeIn(
                        child: _glassButton(
                          Icons.arrow_back_ios_new,
                              () => Get.back(),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        "Checkout",
                        style: TextStyle(
                          color: _onBg,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      // ⭐ Card Icon — Scale In.
                      _ScaleFadeIn(
                        delayMs: 80,
                        child: _glassButton(
                          Icons.credit_card_outlined,
                          _openPaymentGateway,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // ⭐ Fade + Slide Up (plays once, on screen open — sits
                    // outside the Obx so re-fetching/editing the address
                    // doesn't replay it).
                    _FadeSlideIn(child: _addressCard()),

                    const SizedBox(height: 18),

                    /// Cart Items — ⭐ Staggered Fade + Slide, one after
                    /// another. Each card is keyed by cartId so quantity /
                    /// price updates (which rebuild this Obx) don't replay
                    /// the entrance on cards that were already on screen.
                    Obx(() {
                      debugPrint(
                        'CART KEYS: ${cartController.cartItems.map(
                              (e) => 'cartId=${e.cartId}, itemId=${e.itemId}, name=${e.name}',
                        ).toList()}',
                      );

                      return Column(
                        children: List.generate(
                          cartController.cartItems.length,
                              (index) {
                            final item = cartController.cartItems[index];

                            return _FadeSlideIn(
                              key: ValueKey(
                                'checkout_product_${item.cartId}_${item.itemId}',
                              ),
                              delayMs: index.clamp(0, 8) * 90,
                              child: _productCard(index, item),
                            );
                          },
                        ),
                      );
                    }),

                    const SizedBox(height: 18),

                    /// Price Summary — ⭐ Fade + Expand entrance, and a
                    /// Shake + Fade whenever a payment/order attempt fails.
                    _FadeExpandIn(
                      child: _ShakeOnTrigger(
                        trigger: _shakeTick,
                        child: Obx(() {
                          return Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: _cardBorder,
                              border: Border.all(
                                color: _onBg.withOpacity(.1),
                              ),
                            ),
                            child: Column(
                              children: [
                                // ⭐ Amount / Price Section — Fade + Slide Up.
                                _FadeSlideIn(
                                  child: _priceRow("Subtotal", subtotal),
                                ),
                                const SizedBox(height: 10),
                                _FadeSlideIn(
                                  delayMs: 40,
                                  child: _priceRow("Shipping", shipping),
                                ),

                                if (bulkDiscount > 0) ...[
                                  const SizedBox(height: 10),
                                  // ⭐ Coupon / Discount Section — Slide In from Right.
                                  _SlideInFromRight(
                                    child: _priceRow(
                                      "Bulk Discount",
                                      bulkDiscount,
                                      isDiscount: true,
                                    ),
                                  ),
                                ],

                                if (discount > 0) ...[
                                  const SizedBox(height: 10),
                                  // ⭐ Coupon / Discount Section — Slide In from Right.
                                  _SlideInFromRight(
                                    delayMs: 60,
                                    child: _priceRow(
                                      "Discount",
                                      discount,
                                      isDiscount: true,
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 10),
                                if (!cartController.isInterState) ...[
                                  _priceRow(
                                    "CGST${cartController.hasMixedGstRates ? '' : ' (${(cartController.cartItems.first.gstRate / 2).toStringAsFixed(0)}%)'}",
                                    cartController.cgst,
                                  ),
                                  const SizedBox(height: 10),
                                  _priceRow(
                                    "SGST${cartController.hasMixedGstRates ? '' : ' (${(cartController.cartItems.first.gstRate / 2).toStringAsFixed(0)}%)'}",
                                    cartController.sgst,
                                  ),
                                ] else ...[
                                  _priceRow(
                                    "IGST${cartController.hasMixedGstRates ? '' : ' (${cartController.cartItems.first.gstRate.toStringAsFixed(0)}%)'}",
                                    cartController.igst,
                                  ),
                                ],
                                const SizedBox(height: 3),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    "GST is added to the subtotal",
                                    style: TextStyle(color: _onBgFainter, fontSize: 11),
                                  ),
                                ),

                                Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  child: Divider(color: _onBgFainter),
                                ),

                                _FadeSlideIn(
                                  delayMs: 80,
                                  child: _priceRow(
                                    "Total",
                                    total,
                                    big: true,
                                  ),
                                ),

                                // ⭐ Wallet-at-checkout — only shown when
                                // there's actually a balance to use.
                                if (walletController.balance.value > 0) ...[
                                  const SizedBox(height: 16),
                                  _FadeSlideIn(
                                    delayMs: 90,
                                    child: InkWell(
                                      onTap: () => setState(
                                            () => _useWallet = !_useWallet,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                          BorderRadius.circular(14),
                                          color: _fieldBg,
                                          border:
                                          Border.all(color: _cardBorder),
                                        ),
                                        child: Row(
                                          children: [
                                            Checkbox(
                                              value: _useWallet,
                                              activeColor: primary,
                                              onChanged: (v) => setState(
                                                    () => _useWallet =
                                                    v ?? false,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                'Use Wallet Balance (₹${walletController.balance.value.toStringAsFixed(0)} available)',
                                                style: TextStyle(
                                                  color: _onBg,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (walletApplied > 0) ...[
                                    const SizedBox(height: 10),
                                    _priceRow(
                                      "Wallet Applied",
                                      walletApplied,
                                      isDiscount: true,
                                    ),
                                    const SizedBox(height: 10),
                                    _priceRow(
                                      "Amount Payable",
                                      payableAmount,
                                      big: true,
                                    ),
                                  ],
                                ],

                                const SizedBox(height: 22),

                                // ⭐ Pay Now Button — Scale In + Fade, plus the
                                // existing morph: Proceed -> Processing ->
                                // Ready, and a fade/disable while busy so a
                                // double-tap can't fire Razorpay's checkout
                                // twice.
                                _ScaleFadeIn(
                                  delayMs: 120,
                                  child: _AnimatedPaymentButton(
                                    onTap: _buttonBusy
                                        ? null
                                        : _openPaymentGateway,
                                    stage: _checkoutStage,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glassButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        width: 50,
        decoration: BoxDecoration(
          color: _cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _onBg.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(.25),
              blurRadius: 25,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(icon, color: _onBg),
      ),
    );
  }

  Widget _addressCard() {
    return Obx(() {
      final address = addressController.address.value;
      // ⭐ NEW: address card now presses with a subtle scale via _BouncyTap
      // instead of a bare GestureDetector.
      return _BouncyTap(
        onTap: () async {
          await Get.to(() => AddressScreen());
          addressController.fetchAddress();
        },
        pressScale: 0.97,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _cardBorder,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _onBg.withOpacity(.1)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: primary.withOpacity(.15),
                child: Icon(Icons.location_on_outlined, color: primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: address == null
                    ? Text(
                  "Add Address",
                  style: TextStyle(
                    color: _onBg,
                    fontWeight: FontWeight.bold,
                  ),
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Shipping Address",
                      style: TextStyle(
                        color: _onBg,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${address.shipAddress1 ?? ''}, ${address.shipAddress2 ?? ''}\n${address.shipCity ?? ''}, ${address.shipCountry ?? ''} - ${address.shipZip ?? ''}",
                      style: TextStyle(
                        color: _onBgMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: _onBgMuted,
                size: 16,
              ),
            ],
          ),
        ),
      );
    });
  }

  // ⭐ NEW: product card is now wrapped in `_RemovableCard`, which plays a
  // slide + fade-out animation before actually removing the item from the
  // cart (instead of removing instantly on tap).
  Widget _productCard(int index, CartItem item) {
    return _RemovableCard(
      onRemoveConfirmed: () => cartController.removeCartItem(item),
      builder: (removeFn) => Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cardBorder,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: _onBg.withOpacity(.1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 110,
              width: 110,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _cardBorder,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _onBg.withOpacity(0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  item.photo ?? "",
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Center(
                      child: CircularProgressIndicator(color: primary),
                    );
                  },
                  errorBuilder: (_, __, ___) => Center(
                    child: Icon(Icons.image_not_supported, color: _onBgFaint),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.name ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      GestureDetector(
                        // ⭐ Now triggers the slide+fade-out via removeFn
                        // instead of removing from the cart directly.
                        onTap: removeFn,
                        child: Container(
                          height: 34,
                          width: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFBE7E7),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange, size: 18),
                      SizedBox(width: 4),
                      Text(
                        "4.8",
                        style: TextStyle(color: _onBgMuted, fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // ⭐ Animated Number for the per-item price
                  _AnimatedAmountText(
                    value: item.discountPrice ?? 0,
                    style: TextStyle(
                      color: primary,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _qtyButton(
                        Icons.remove,
                        item.qty > 1
                            ? () => cartController.decreaseQty(index)
                            : null,
                        enabled: item.qty > 1,
                      ),
                      // ⭐ Scale + Number Pop
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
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
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            );
                          },
                          child: Text(
                            item.qty.toString(),
                            key: ValueKey<int>(item.qty),
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      _qtyButton(
                        Icons.add,
                        item.qty < 10
                            ? () => cartController.increaseQty(index)
                            : null,
                        enabled: item.qty < 10,
                      ),
                    ],
                  ),
                  if (item.qty >= 10) ...[
                    const SizedBox(height: 6),
                    Text(
                      "Max quantity reached",
                      style: TextStyle(
                        color: _onBg.withOpacity(.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ⭐ NEW: quantity +/- buttons now wrapped in `_BouncyTap` for a quick
  // press-in/press-out bounce; price/total rows stay in sync automatically
  // since they read straight from `cartController` via Obx.
  Widget _qtyButton(IconData icon, VoidCallback? onTap, {bool enabled = true}) {
    return _BouncyTap(
      onTap: enabled ? onTap : null,
      pressScale: 0.85,
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: enabled
              ? _cardBorder
              : _cardBorder,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: enabled
                ? _onBg.withOpacity(.1)
                : _onBg.withOpacity(.05),
          ),
        ),
        child: Icon(icon, color: enabled ? primary : _onBgFainter, size: 24),
      ),
    );
  }

  Widget _priceRow(
      String title,
      double value, {
        bool big = false,
        bool isDiscount = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: big ? _onBg : _onBgMuted,
            fontSize: big ? 18 : 15,
          ),
        ),
        // ⭐ Animated Number — smoothly tweens whenever qty/coupon/removal
        // changes the underlying amount (most visible on "Total").
        _AnimatedAmountText(
          value: value,
          isDiscount: isDiscount,
          style: TextStyle(
            color: isDiscount ? Colors.greenAccent : _onBg,
            fontSize: big ? 24 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

/// ==================== ⭐ Awaiting Payment — full screen ====================
/// Pushed on top of Checkout right *before* Razorpay's native checkout is
/// opened (see `_openPaymentGateway`). Razorpay's own success/closing
/// animation takes a beat to hand control back to Flutter — this screen
/// is what's sitting on top during that handoff, so Checkout itself is
/// never what flashes back into view. Purely a visual placeholder: it
/// does no work itself and is replaced/popped by the payment callbacks.
class _AwaitingPaymentScreen extends StatelessWidget {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = _PaymentScreenState.darkBg;

  const _AwaitingPaymentScreen();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // no manual back-out while payment/order owns the flow
      child: Scaffold(
        backgroundColor: darkBg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 64,
                width: 64,
                child: CircularProgressIndicator(
                  color: primary,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Processing payment...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Please wait a moment",
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ==================== ⭐ Placing Order — full screen ====================
/// Shown the instant payment succeeds — before the order has actually been
/// saved on the backend. This is the Amazon/Flipkart pattern: the checkout
/// screen is popped off the stack entirely (via Get.off in
/// _handlePaymentSuccess), so there's no stale "Processing..." button
/// state left behind. This screen owns the order-create API call.
class _PlacingOrderScreen extends StatefulWidget {
  final String? razorpayPaymentId;
  final String paymentMethod;
  final double walletAmountUsed;

  const _PlacingOrderScreen({
    this.razorpayPaymentId,
    this.paymentMethod = 'razorpay',
    this.walletAmountUsed = 0.0,
  });

  @override
  State<_PlacingOrderScreen> createState() => _PlacingOrderScreenState();
}

class _PlacingOrderScreenState extends State<_PlacingOrderScreen> {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = _PaymentScreenState.darkBg;

  final CartController cartController = Get.find<CartController>();
  final AddressController addressController = Get.find<AddressController>();
  final OrderController orderController = Get.find<OrderController>();
  final ProfileController profileController = Get.find<ProfileController>();
  final WalletController walletController = Get.isRegistered<WalletController>()
      ? Get.find<WalletController>()
      : Get.put(WalletController(), permanent: true);

  @override
  void initState() {
    super.initState();
    // Kick off the order-create call right after the first frame so the
    // loading UI is already on screen before any work starts.
    WidgetsBinding.instance.addPostFrameCallback((_) => _placeOrder());
  }

  Future<void> _placeOrder() async {
    final addressJson = _buildAddressJson();
    if (addressJson == null) {
      _goBackWithError("Address missing. Please try again.");
      return;
    }

    debugPrint(
      'Sending discount: ${cartController.discountAmount.value + cartController.bulkDiscount}',
    );

    final result = await orderController.createOrder(
      cartItems: cartController.cartItems,
      address: addressJson,
      paymentMethod: widget.paymentMethod,
      totalAmount: cartController.total,
      shippingId: 1,
      stateId: 1,
      discount:
      cartController.discountAmount.value + cartController.bulkDiscount,
      // razorpayPaymentId: widget.razorpayPaymentId, // pass through if your API supports it
    );

    if (!mounted) return;

    if (result == null) {
      _goBackWithError(
        orderController.errorMessage.value ??
            "Payment succeeded but order could not be saved. Please contact support.",
      );
      return;
    }

    // ⭐ Try to surface an order id/number for the success screen — fall
    // back gracefully if the controller/order model doesn't expose one.
    String? orderId;
    try {
      final dynamic r = result;
      orderId = (r.orderId ?? r.id)?.toString();
    } catch (_) {
      orderId = null;
    }

    // ⭐ Wallet-at-checkout: order is confirmed, now actually deduct the
    // wallet portion the user chose to apply. Best-effort — the order
    // itself is already placed either way, so a debit failure here (e.g.
    // balance changed on another screen mid-checkout) is logged, not
    // surfaced as an order failure.
    if (widget.walletAmountUsed > 0) {
      try {
        await walletController.debit(
          widget.walletAmountUsed,
          orderId != null
              ? 'Order #$orderId payment (wallet)'
              : 'Order payment (wallet)',
        );
        // The backend never returns a wallet_amount for the order (it has
        // no wallet concept), so record it locally — Order Details, the
        // PDF invoice, and OrderScreen's "Amount Paid" row all already
        // know how to read this (see local_order_wallet_store.dart).
        if (orderId != null) {
          await LocalOrderWalletStore.setWalletUsed(
            orderId,
            widget.walletAmountUsed,
          );
        }
      } catch (e) {
        debugPrint('Wallet debit after order failed: $e');
      }
    }

    if (!mounted) return;

    // No artificial delay — navigate straight to the success screen the
    // moment the order is confirmed.
    Get.off(
          () => _OrderSuccessScreen(orderId: orderId),
      transition: Transition.fadeIn,
      duration: const Duration(milliseconds: 350),
    );
  }

  Map<String, dynamic>? _buildAddressJson() {
    if (addressController.address.value == null) return null;

    final user = profileController.user.value;
    final addressJson = addressController.address.value!.toJson();
    addressJson.addAll({
      "ship_first_name": user?.firstName ?? "",
      "ship_last_name": user?.lastName ?? "",
      "ship_phone": user?.phone ?? "",
      "ship_email": user?.email ?? "",
    });
    return addressJson;
  }

  void _goBackWithError(String message) {
    // Order couldn't be placed — go back to Checkout and surface why.
    Get.back();
    Get.snackbar(
      "Order Failed",
      message,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // don't let the user back out mid-order-placement
      child: Scaffold(
        backgroundColor: darkBg,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 64,
                width: 64,
                child: CircularProgressIndicator(
                  color: primary,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                "Placing your order...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Please don't close the app",
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ==================== ⭐ Order Success — full screen ====================
/// Shown after a successful order/payment instead of a bottom sheet, so it
/// takes over the whole screen rather than just the bottom half.
class _OrderSuccessScreen extends StatelessWidget {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color primaryDark = _PaymentScreenState.primaryDark;
  static const Color darkBg = _PaymentScreenState.darkBg;

  final String? orderId;

  const _OrderSuccessScreen({this.orderId});

  @override
  Widget build(BuildContext context) {
    final cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: darkBg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ⭐ Success Pop — circle + checkmark scale/bounce entrance,
                // now with a soft expanding glow ring behind it (see
                // `_ExpandingRing`).
                 _SuccessPop(primary: primary),
                const SizedBox(height: 26),
                const Text(
                  "Order Successfully 🎉",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 18),
                // ⭐ Order # + Payment Successful grouped into their own
                // subtle chip so they read as a distinct block.
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(.08)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        orderId != null ? "Order #$orderId" : "Order Confirmed",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Payment Successful",
                        style: TextStyle(
                          color: primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  "Your order will be delivered between 3–5 days",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: primaryDark.withOpacity(.6)),
                      ),
                    ),
                    onPressed: () {
                      cartController.clearCart();
                      Get.offAll(() => const OrderScreen());
                    },
                    child: const Text(
                      "Order Tracking",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // ⭐ "Continue Shopping" link.
                GestureDetector(
                  onTap: () {
                    cartController.clearCart();
                    Get.offAll(() => const CategoryScreen());
                  },
                  child: const Text(
                    "Continue Shopping",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ==================== ⭐ Animated Number ====================
/// Smoothly tweens a price display between its OLD and NEW value whenever
/// `value` changes.
///
/// ⭐ FIXED: the previous version used
/// `Tween(begin: value, end: value)`, which never animates because begin
/// and end are always identical on every rebuild. This version is a
/// StatefulWidget that remembers the previous value in `didUpdateWidget`
/// and tweens from that old value to the new one, restarting the tween
/// (via a `ValueKey`) each time the target changes.
class _AnimatedAmountText extends StatefulWidget {
  final double value;
  final TextStyle style;
  final bool isDiscount;

  const _AnimatedAmountText({
    required this.value,
    required this.style,
    this.isDiscount = false,
  });

  @override
  State<_AnimatedAmountText> createState() => _AnimatedAmountTextState();
}

class _AnimatedAmountTextState extends State<_AnimatedAmountText> {
  late double _oldValue = widget.value;

  @override
  void didUpdateWidget(covariant _AnimatedAmountText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _oldValue = oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(widget.value),
      tween: Tween(begin: _oldValue, end: widget.value),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        final prefix = widget.isDiscount ? "-\$" : "\$";
        return Text(
          "$prefix${animatedValue.toStringAsFixed(2)}",
          style: widget.style,
        );
      },
    );
  }
}

/// ==================== ⭐ Fade + Slide Up entrance ====================
/// Generic one-shot entrance wrapper: fades in and slides up from below.
/// Give it a `key` (e.g. per-item cartId) if it sits inside a list that can
/// rebuild for unrelated reasons — that way the entrance only plays once,
/// the first time that particular item mounts, not on every list rebuild.
class _FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _FadeSlideIn({super.key, required this.child, this.delayMs = 0});

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.30),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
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
        return Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: Offset(0, _slide.value.dy * 90),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// ==================== ⭐ Fade + Slide Down entrance ====================
/// Same idea as `_FadeSlideIn` but drops in from above — used for the
/// header, which visually reads better sliding down into place.
class _FadeSlideDown extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _FadeSlideDown({super.key, required this.child, this.delayMs = 0});

  @override
  State<_FadeSlideDown> createState() => _FadeSlideDownState();
}

class _FadeSlideDownState extends State<_FadeSlideDown>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _slide = Tween<double>(
    begin: -24,
    end: 0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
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
        return Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: Offset(0, _slide.value),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// ==================== ⭐ Scale + Fade In entrance ====================
/// Used for the back button, the card icon, and the Pay Now button — a
/// quick pop-in that feels snappier than a plain fade for small controls.
class _ScaleFadeIn extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _ScaleFadeIn({super.key, required this.child, this.delayMs = 0});

  @override
  State<_ScaleFadeIn> createState() => _ScaleFadeInState();
}

class _ScaleFadeInState extends State<_ScaleFadeIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 0.6,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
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
        return Opacity(
          opacity: _fade.value,
          child: Transform.scale(scale: _scale.value, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// ==================== ⭐ Fade + Expand entrance ====================
/// Used for the Order Summary card — fades in while growing from a
/// slightly squashed height, giving it a soft "unfolding" feel.
class _FadeExpandIn extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _FadeExpandIn({super.key, required this.child, this.delayMs = 0});

  @override
  State<_FadeExpandIn> createState() => _FadeExpandInState();
}

class _FadeExpandInState extends State<_FadeExpandIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _scaleY = Tween<double>(
    begin: 0.85,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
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
        return Opacity(
          opacity: _fade.value,
          child: Transform(
            alignment: Alignment.topCenter,
            transform: Matrix4.diagonal3Values(1.0, _scaleY.value, 1.0),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// ==================== ⭐ Slide In from Right ====================
/// Used for coupon/discount rows — slides in from the right edge, marking
/// them as an "extra" adjustment on top of the base price rows.
class _SlideInFromRight extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const _SlideInFromRight({super.key, required this.child, this.delayMs = 0});

  @override
  State<_SlideInFromRight> createState() => _SlideInFromRightState();
}

class _SlideInFromRightState extends State<_SlideInFromRight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );
  late final Animation<double> _slide = Tween<double>(
    begin: 40,
    end: 0,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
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
        return Opacity(
          opacity: _fade.value,
          child: Transform.translate(
            offset: Offset(_slide.value, 0),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// ==================== ⭐ Shake + Fade (Payment Failed) ====================
/// Wrap any widget with this; bump `trigger` (e.g. an incrementing int) to
/// replay a short horizontal shake + brief fade — used to draw the eye
/// back to the order summary/button when a payment or order attempt fails.
class _ShakeOnTrigger extends StatefulWidget {
  final Widget child;
  final int trigger;

  const _ShakeOnTrigger({
    super.key,
    required this.child,
    required this.trigger,
  });

  @override
  State<_ShakeOnTrigger> createState() => _ShakeOnTriggerState();
}

class _ShakeOnTriggerState extends State<_ShakeOnTrigger>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void didUpdateWidget(covariant _ShakeOnTrigger oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && widget.trigger != 0) {
      _controller.forward(from: 0);
    }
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
        final t = _controller.value;
        // Decaying horizontal shake: a handful of quick oscillations (via
        // sine) whose amplitude falls off to zero as t -> 1.
        final amplitude = 10.0 * (1 - t);
        final offsetX = amplitude * math.sin(t * 6 * math.pi);
        // Brief dip in opacity through the middle of the shake, back to
        // fully opaque by the end.
        final opacity = t == 0 || t == 1
            ? 1.0
            : 1.0 - 0.35 * math.sin(t * math.pi);
        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(offsetX, 0), child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// ==================== 🆕 Bouncy Tap ====================
/// Generic press-feedback wrapper: scales the child down slightly on
/// press-down and springs back on release/cancel. Used for the address
/// card (subtle press) and the quantity +/- buttons (a slightly stronger
/// bounce), each via its own `pressScale`.
class _BouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressScale;

  const _BouncyTap({
    required this.child,
    required this.onTap,
    this.pressScale = 0.92,
  });

  @override
  State<_BouncyTap> createState() => _BouncyTapState();
}

class _BouncyTapState extends State<_BouncyTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
  );
  late Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: widget.pressScale,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void didUpdateWidget(covariant _BouncyTap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pressScale != widget.pressScale) {
      _scale = Tween<double>(
        begin: 1.0,
        end: widget.pressScale,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    return GestureDetector(
      onTapDown: disabled ? null : (_) => _controller.forward(),
      onTapUp: disabled
          ? null
          : (_) {
        _controller.reverse();
        widget.onTap!();
      },
      onTapCancel: disabled ? null : () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) {
          return Transform.scale(scale: _scale.value, child: child);
        },
        child: widget.child,
      ),
    );
  }
}

/// ==================== 🆕 Removable Card ====================
/// Wraps a cart-item card. Instead of removing the item from the cart the
/// instant the delete icon is tapped, this plays a short slide + fade-out
/// first, and only then invokes `onRemoveConfirmed` (the actual
/// `cartController.removeCartItem` call). The card content is supplied via
/// `builder`, which is handed a `remove` callback to wire up to the delete
/// icon's `onTap`.
class _RemovableCard extends StatefulWidget {
  final Widget Function(VoidCallback remove) builder;
  final VoidCallback onRemoveConfirmed;

  const _RemovableCard({
    required this.builder,
    required this.onRemoveConfirmed,
  });

  @override
  State<_RemovableCard> createState() => _RemovableCardState();
}

class _RemovableCardState extends State<_RemovableCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeIn,
  );
  late final Animation<double> _slide = Tween<double>(
    begin: 0,
    end: 80,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

  bool _removing = false;

  void _remove() async {
    if (_removing) return; // guard against double-tap mid-animation
    _removing = true;
    await _controller.forward();
    if (mounted) widget.onRemoveConfirmed();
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
        return Opacity(
          opacity: 1 - _fade.value,
          child: Transform.translate(
            offset: Offset(_slide.value, 0),
            child: child,
          ),
        );
      },
      child: widget.builder(_remove),
    );
  }
}

/// ==================== 🆕 Expanding Ring ====================
/// A soft ring that continuously expands and fades out from behind the
/// success checkmark, giving the order-success screen a subtle "pulse of
/// good news" glow instead of a static icon.
class _ExpandingRing extends StatefulWidget {
  final Color color;

  const _ExpandingRing({required this.color});

  @override
  State<_ExpandingRing> createState() => _ExpandingRingState();
}

class _ExpandingRingState extends State<_ExpandingRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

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
        final t = _controller.value;
        return Opacity(
          opacity: (1 - t).clamp(0.0, 1.0) * 0.4,
          child: Transform.scale(
            scale: 1 + t * 0.6,
            child: Container(
              height: 130,
              width: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: widget.color, width: 2),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// ==================== ⭐ Success Pop ====================
/// The concentric-circle + checkmark on the order-success sheet, scaling
/// and fading in with a slight bounce the moment the sheet appears.
/// 🆕 Now sits inside a `Stack` with an `_ExpandingRing` behind it for a
/// subtle continuous glow/pulse.
class _SuccessPop extends StatefulWidget {
  final Color primary;

  const _SuccessPop({required this.primary});

  @override
  State<_SuccessPop> createState() => _SuccessPopState();
}

class _SuccessPopState extends State<_SuccessPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: Curves.elasticOut,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
  );

  // ⭐ The checkmark itself draws in slightly after the circles pop, per the
  // "✓ animated" cue in the mockup.
  late final Animation<double> _checkScale = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.35, 1.0, curve: Curves.elasticOut),
  );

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
        return Opacity(
          opacity: _fade.value,
          child: Transform.scale(scale: _scale.value, child: child),
        );
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 🆕 Continuous expanding glow ring, behind everything else.
          _ExpandingRing(color: widget.primary),
          Container(
            height: 130,
            width: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.primary.withOpacity(.15),
            ),
            child: Center(
              child: Container(
                height: 90,
                width: 90,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.primary.withOpacity(.25),
                ),
                child: Center(
                  child: Container(
                    height: 54,
                    width: 54,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.primary,
                    ),
                    child: Center(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _checkScale.value,
                            child: child,
                          );
                        },
                        child: const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Teal-gradient "Proceed To Checkout" button.
/// ⭐ Morph: idle ("Proceed To Checkout") -> processing ("Processing...",
/// spinner) -> ready ("✓ Ready", green tint) -> back to idle. Also fades +
/// disables itself while busy so a double-tap can't reopen Razorpay's
/// checkout while it's already loading/open.
class _AnimatedPaymentButton extends StatefulWidget {
  final VoidCallback? onTap;
  final _CheckoutStage stage;

  const _AnimatedPaymentButton({
    required this.onTap,
    required this.stage,
  });

  @override
  State<_AnimatedPaymentButton> createState() => _AnimatedPaymentButtonState();
}

class _AnimatedPaymentButtonState extends State<_AnimatedPaymentButton>
    with TickerProviderStateMixin {
  static const Color successGreen = Color(0xFF2ED47A);

  late final AnimationController _pressController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
  );

  late final Animation<double> _pressScale = Tween<double>(
    begin: 1.0,
    end: 0.96,
  ).animate(CurvedAnimation(parent: _pressController, curve: Curves.easeOut));

  // Drives the continuous "->->->" flowing-arrow effect next to the label.
  late final AnimationController _arrowController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  void _onTapDown(TapDownDetails _) {
    if (widget.onTap == null) return;
    _pressController.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    _pressController.reverse();
  }

  void _onTapCancel() {
    _pressController.reverse();
  }

  @override
  void dispose() {
    _pressController.dispose();
    _arrowController.dispose();
    super.dispose();
  }

  /// A single arrow that continuously nudges right and fades, looping —
  /// a subtle "proceed" cue next to the label.
  Widget _flowingArrow() {
    return SizedBox(
      width: 28,
      height: 20,
      child: AnimatedBuilder(
        animation: _arrowController,
        builder: (context, _) {
          final t = _arrowController.value;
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

  Color get _bgStart {
    switch (widget.stage) {
      case _CheckoutStage.ready:
        return successGreen;
      default:
        return _PaymentScreenState.primary;
    }
  }

  Color get _bgEnd {
    switch (widget.stage) {
      case _CheckoutStage.ready:
        return successGreen.withOpacity(.75);
      default:
        return _PaymentScreenState.primaryDark;
    }
  }

  // ⭐ Loading / Processing — a slow pulse behind the spinner while the
  // button sits in the "processing" stage.
  Widget _pulseWrap({required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1.0),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOut,
      builder: (context, scale, c) => Transform.scale(scale: scale, child: c),
      child: child,
    );
  }

  Widget _content() {
    switch (widget.stage) {
      case _CheckoutStage.processing:
        return _pulseWrap(
          child: const Row(
            key: ValueKey('processing'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.black,
                  strokeWidth: 2.5,
                ),
              ),
              SizedBox(width: 12),
              Text(
                "Processing...",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: .2,
                ),
              ),
            ],
          ),
        );
      case _CheckoutStage.ready:
        return const Row(
          key: ValueKey('ready'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.black, size: 22),
            SizedBox(width: 10),
            Text(
              "Ready",
              style: TextStyle(
                color: Colors.black,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: .2,
              ),
            ),
          ],
        );
      case _CheckoutStage.idle:
        return Row(
          key: const ValueKey('idle'),
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Proceed To Checkout",
              style: TextStyle(
                color: Colors.black,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: .2,
              ),
            ),
            const SizedBox(width: 4),
            _flowingArrow(),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.onTap == null;
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _pressScale,
        builder: (context, child) {
          return Transform.scale(scale: _pressScale.value, child: child);
        },
        // ⭐ Fade + disable while busy — guards against double-tapping the
        // gateway open while address-check/prep is already in flight.
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: busy && widget.stage == _CheckoutStage.processing
              ? 0.75
              : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: double.infinity,
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [_bgStart, _bgEnd],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: _bgStart.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: Tween<double>(begin: 0.85, end: 1.0).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutBack,
                      ),
                    ),
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: _content(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}