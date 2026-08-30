import 'package:emart/View/product_details_screen.dart';
import 'package:emart/View/tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Model/order_model.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
import '../Controller/order_controller.dart';
class OrderProductScreen extends StatefulWidget {
  final Datum order;
  final CartItem cartItem;
  final int orderIndex;

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color bgColor = Color(0xffE6D9C3);
  static const Color accent = Color(0xFFFF9800);

  const OrderProductScreen({
    super.key,
    required this.order,
    required this.cartItem,
    required this.orderIndex,
  });

  @override
  State<OrderProductScreen> createState() => _OrderProductScreenState();
}

class _OrderProductScreenState extends State<OrderProductScreen>
    with TickerProviderStateMixin {
  // ⭐ NEW: Cancel Order — permanent controller registered in main.dart.
  final OrderController orderController = Get.find<OrderController>();

  // ⭐ NEW: only pending/processing orders can be cancelled.
  bool get _isCancellable {
    final status = widget.order.orderStatus?.toLowerCase();
    return status == "pending" || status == "processing";
  }

  late AnimationController _contentController;
  late AnimationController _buttonController;
  late AnimationController _statusController;

  late Animation<double> _productCardFade;
  late Animation<Offset> _productCardSlide;

  late Animation<double> _orderInfoFade;
  late Animation<Offset> _orderInfoSlide;

  late Animation<double> _addressFade;
  late Animation<Offset> _addressSlide;

  late Animation<double> _descriptionFade;
  late Animation<Offset> _descriptionSlide;

  late Animation<double> _buttonFade;
  late Animation<Offset> _buttonSlide;

  late Animation<double> _statusScale;

  @override
  void initState() {
    super.initState();

    // Main content animation controller
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    // Bottom buttons animation
    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Status chip pop animation
    _statusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Product Card
    _productCardFade = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.00, 0.35, curve: Curves.easeOut),
    );

    _productCardSlide =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: const Interval(0.00, 0.35, curve: Curves.easeOutCubic),
          ),
        );

    // Order Information
    _orderInfoFade = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.20, 0.55, curve: Curves.easeOut),
    );

    _orderInfoSlide =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: const Interval(0.20, 0.55, curve: Curves.easeOutCubic),
          ),
        );

    // Delivery Address
    _addressFade = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.40, 0.75, curve: Curves.easeOut),
    );

    _addressSlide =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: const Interval(0.40, 0.75, curve: Curves.easeOutCubic),
          ),
        );

    // Description
    _descriptionFade = CurvedAnimation(
      parent: _contentController,
      curve: const Interval(0.60, 1.00, curve: Curves.easeOut),
    );

    _descriptionSlide =
        Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _contentController,
            curve: const Interval(0.60, 1.00, curve: Curves.easeOutCubic),
          ),
        );

    // Bottom Buttons
    _buttonFade = CurvedAnimation(
      parent: _buttonController,
      curve: Curves.easeOut,
    );

    _buttonSlide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _buttonController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Status Chip
    _statusScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _statusController, curve: Curves.elasticOut),
    );

    // Start animations
    _contentController.forward();

    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        _statusController.forward();
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _buttonController.forward();
      }
    });
  }

  @override
  void dispose() {
    _contentController.dispose();
    _buttonController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OrderProductScreen.bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // =========================================================
          // APP BAR + HERO IMAGE
          // =========================================================
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            elevation: 0,
            backgroundColor: OrderProductScreen.primary,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              'order_product'.tr,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: OrderProductScreen.primary,
                child: Center(
                  child: Hero(
                    tag:
                        "product_${widget.cartItem.itemLN ?? widget.cartItem.name ?? 'default'}",
                    child: Image.network(
                      widget.cartItem.photo ?? "",
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) {
                        return const Icon(
                          Icons.image_not_supported,
                          size: 100,
                          color: Colors.white70,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          // =========================================================
          // PAGE CONTENT
          // =========================================================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===================================================
                  // PRODUCT CARD - FADE + SLIDE UP
                  // ===================================================
                  FadeTransition(
                    opacity: _productCardFade,
                    child: SlideTransition(
                      position: _productCardSlide,
                      child: _buildProductCard(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ===================================================
                  // ORDER INFORMATION - FADE + SLIDE
                  // ===================================================
                  FadeTransition(
                    opacity: _orderInfoFade,
                    child: SlideTransition(
                      position: _orderInfoSlide,
                      child: _section(
                        title: 'order_information'.tr,
                        child: Column(
                          children: [
                            _row('order_id'.tr, "${widget.order.id}"),
                            _row(
                              'status'.tr,
                              widget.order.orderStatus ?? 'pending'.tr,
                            ),
                            _row('quantity'.tr, "${widget.cartItem.qty ?? 1}"),
                            _row(
                              'price'.tr,
                              "\$${widget.cartItem.price?.toStringAsFixed(0) ?? '0'}",
                            ),
                            _row(
                              'payment'.tr,
                              widget.order.paymentMethod ?? "N/A",
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ===================================================
                  // DELIVERY ADDRESS - FADE + SLIDE
                  // ===================================================
                  FadeTransition(
                    opacity: _addressFade,
                    child: SlideTransition(
                      position: _addressSlide,
                      child: _section(
                        title: 'delivery_address'.tr,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${widget.order.shippingInfo?.shipFirstName ?? ''} "
                                      "${widget.order.shippingInfo?.shipLastName ?? ''}"
                                  .trim(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.order.shippingInfo?.shipAddress1 ??
                                  'no_address_available'.tr,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "${widget.order.shippingInfo?.shipCity ?? ''}, "
                                      "${widget.order.shippingInfo?.shipCountry ?? ''}"
                                  .trim(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ===================================================
                  // DESCRIPTION - FADE + SLIDE
                  // ===================================================
                  FadeTransition(
                    opacity: _descriptionFade,
                    child: SlideTransition(
                      position: _descriptionSlide,
                      child: _section(
                        title: 'product_description'.tr,
                        child: Text(
                          widget.cartItem.name ?? 'no_description_available'.tr,
                          style: const TextStyle(
                            height: 1.6,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 120),
                ],
              ),
            ),
          ),
        ],
      ),

      // =============================================================
      // BOTTOM BUTTONS - SLIDE UP + FADE
      // =============================================================
      bottomNavigationBar: SafeArea(
        child: SlideTransition(
          position: _buttonSlide,
          child: FadeTransition(
            opacity: _buttonFade,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      // BUY AGAIN
                      Expanded(
                        child: _animatedButton(
                          text: 'buy_again'.tr,
                          outlined: true,
                          onPressed: _buyAgain,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // TRACK ORDER
                      Expanded(
                        child: _animatedButton(
                          text: 'track_order'.tr,
                          outlined: false,
                          onPressed: () {
                            Get.to(
                              () => TrackingScreen(
                                order: widget.order,
                                displayOrderNumber: widget.orderIndex + 1,
                              ),
                              transition: Transition.rightToLeft,
                              duration: const Duration(milliseconds: 400),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  // ⭐ NEW: CANCEL ORDER — only while pending/processing.
                  if (_isCancellable) ...[
                    const SizedBox(height: 10),
                    Obx(
                      () => TextButton(
                        onPressed: orderController.isCancelling.value
                            ? null
                            : _confirmCancelOrder,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                        ),
                        child: orderController.isCancelling.value
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.redAccent,
                                ),
                              )
                            : Text(
                                'cancel_order'.tr,
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =================================================================
  // PRODUCT CARD
  // =================================================================

  Widget _buildProductCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: OrderProductScreen.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.cartItem.name ?? 'product'.tr,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Text(
                "\$${(widget.cartItem.price ?? 0).toStringAsFixed(0)}",
                style:  TextStyle(
                  color: OrderProductScreen.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 28,
                ),
              ),

              const Spacer(),

              // STATUS CHIP - SCALE / POP
              ScaleTransition(
                scale: _statusScale,
                child: _statusChip(widget.order.orderStatus),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              _miniCard(
                Icons.inventory_2_outlined,
                'quantity'.tr,
                "${widget.cartItem.qty ?? 1}",
              ),
              const SizedBox(width: 12),
              _miniCard(
                Icons.confirmation_number_outlined,
                'order_id'.tr,
                "${widget.order.id}",
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =================================================================
  // ANIMATED BUTTON
  // =================================================================

  Widget _animatedButton({
    required String text,
    required VoidCallback onPressed,
    required bool outlined,
  }) {
    return _PressScaleButton(
      onPressed: onPressed,
      child: OutlinedButton(
        onPressed: onPressed,
        style: outlined
            ? OutlinedButton.styleFrom(
                foregroundColor: OrderProductScreen.primary,
                side:  BorderSide(color: OrderProductScreen.primary),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              )
            : ElevatedButton.styleFrom(
                backgroundColor: OrderProductScreen.primary,
                foregroundColor: Colors.white,
                elevation: 3,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  // =================================================================
  // BUY AGAIN
  // =================================================================

  void _buyAgain() {
    int productId = 0;

    if (widget.cartItem.itemLN != null && widget.cartItem.itemLN! > 0) {
      productId = widget.cartItem.itemLN!;
    } else if (widget.cartItem.optionsId.isNotEmpty) {
      productId = widget.cartItem.optionsId.first;
    }

    if (productId == 0) {
      Get.snackbar(
        'error'.tr,
        'product_info_not_available'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    Get.to(
      () => ProductDetailsScreen(productId: productId),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 400),
    );
  }

  // =================================================================
  // CANCEL ORDER   ⭐ NEW
  // =================================================================

  void _confirmCancelOrder() {
    Get.defaultDialog(
      title: 'cancel_order_q'.tr,
      middleText:
          'cancel_order_confirm_text'.trParams({'id': '${widget.order.id}'}),
      textCancel: 'no'.tr,
      textConfirm: 'yes_cancel'.tr,
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () async {
        Get.back(); // close dialog
        final orderId = widget.order.id;
        if (orderId == null) return;

        final success = await orderController.cancelOrder(orderId);

        if (!mounted) return;

        if (success) {
          setState(() {}); // refresh status chip/buttons
          Get.snackbar(
            'order_cancelled'.tr,
            'order_cancelled_success'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: const Color(0xff0B4F4A),
            colorText: Colors.white,
          );
        } else {
          Get.snackbar(
            'cancel_failed'.tr,
            orderController.errorMessage.value ??
                'could_not_cancel_order'.tr,
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.redAccent,
            colorText: Colors.white,
          );
        }
      },
    );
  }

  // =================================================================
  // SECTION
  // =================================================================

  Widget _section({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: OrderProductScreen.primary.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style:  TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
              color: OrderProductScreen.primary,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  // =================================================================
  // ROW
  // =================================================================

  Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: OrderProductScreen.primary.withOpacity(0.7),
              ),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // =================================================================
  // MINI CARD
  // =================================================================

  Widget _miniCard(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: OrderProductScreen.bgColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: OrderProductScreen.primary),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  // =================================================================
  // STATUS CHIP
  // =================================================================

  Widget _statusChip(String? status) {
    final color = _getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        (status ?? 'pending'.tr).toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }

  // =================================================================
  // STATUS COLOR
  // =================================================================

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case "completed":
      case "delivered":
        return Colors.green;

      case "pending":
        return Colors.orange;

      case "processing":
        return Colors.blue;

      case "cancelled":
        return Colors.red;

      default:
        return OrderProductScreen.accent;
    }
  }
}

// =====================================================================
// BUTTON PRESS SCALE ANIMATION
// =====================================================================

class _PressScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;

  const _PressScaleButton({required this.child, required this.onPressed});

  @override
  State<_PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<_PressScaleButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final scale = 1 - _controller.value;

          return Transform.scale(scale: scale, child: child);
        },
        child: widget.child,
      ),
    );
  }
}
