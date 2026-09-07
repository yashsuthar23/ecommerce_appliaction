import 'package:emart/View/tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/cart_controller.dart';
import '../Controller/order_controller.dart';
import '../Model/cart_model.dart' as cart;
import '../Model/order_model.dart';
import 'cart_screen.dart';
import 'category_screen.dart';
import 'order_details_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
import '../Controller/gst_controller.dart';
import '../Controller/local_order_wallet_store.dart';
class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  static Color get primaryCyan => ThemeController.to.accentColor.value;
  static const Color darkBgTop = Color(0xff071B34);
  static const Color darkBgMid = Color(0xff0B4F4A);
  static const Color darkBgBottom = Color(0xff169B8F);

  // ---- Theme-aware colors (recomputed in _refreshTheme every build) ----
  // Same pattern as TrackingScreen, so the two screens stay visually
  // consistent in both light and dark mode.
  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.07);
  Color _cardBorder = Colors.white.withOpacity(.12);
  Color _fieldBg = Colors.white.withOpacity(.06);
  List<Color> _bgGradient = const [darkBgTop, darkBgMid, darkBgBottom];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.07);
      _cardBorder = Colors.white.withOpacity(.12);
      _fieldBg = Colors.white.withOpacity(.06);
      _bgGradient = const [darkBgTop, darkBgMid, darkBgBottom];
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

  // Amazon/Flipkart-style "info strip" background above each card,
  // slightly darker/flatter than the glass card body so it reads as a
  // distinct header block (like Amazon's grey bar). This is a relative
  // black overlay, so it works unchanged on both a translucent dark card
  // and a solid white light-theme card — no theme branching needed.
  static const Color infoStripColor = Color(0x14000000);

  final TextEditingController _searchController = TextEditingController();
  final OrderController controller = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());

  final RxBool isHistory = false.obs;
  final RxString searchQuery = ''.obs;
  final RxnString selectedStatusFilter = RxnString();
  final RxString dateFilter = 'All Time'.obs;

  @override
  void initState() {
    super.initState();
    // 🆕 FIX: OrderController is a GetX singleton whose onInit() only runs
    // once for its whole lifetime. If it got created before login (e.g. an
    // earlier navigation to this screen, or an app-level binding) its first
    // fetch may have run without a valid auth token, leaving myOrderList
    // empty forever until the app is fully restarted (which creates a fresh
    // controller). Force a refetch every time this screen opens so it's
    // never stuck showing a stale/empty state right after login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadMyOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String imageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    return path.replaceAll("/storage/images/products/", "/storage/images/");
  }

  double getOrderTotal(Datum order) {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      total += (item.price ?? 0) * (item.qty ?? 1);
    });
    return total;
  }

  double getOrderShipping(Datum order) {
    return (order.shipping?.price ?? 0).toDouble();
  }

  double getOrderDiscount(Datum order) {
    return double.tryParse(order.discount ?? '') ?? 0.0;
  }

  double getOrderCgst(Datum order) {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      final amount = (item.price ?? 0) * (item.qty ?? 1);
      total += GstCalculator.cgst(amount: amount, gstRate: item.gstRate);
    });
    return total;
  }

  double getOrderSgst(Datum order) {
    double total = 0;
    order.cart?.items.forEach((key, item) {
      final amount = (item.price ?? 0) * (item.qty ?? 1);
      total += GstCalculator.sgst(amount: amount, gstRate: item.gstRate);
    });
    return total;
  }

  double getOrderGrandTotal(Datum order) {
    final subtotal = getOrderTotal(order);
    final shippingAmount = getOrderShipping(order);
    final discountAmount = getOrderDiscount(order);
    final gstAmount = getOrderCgst(order) + getOrderSgst(order);
    final grandTotal =
        subtotal + shippingAmount - discountAmount + gstAmount;
    return grandTotal < 0 ? 0.0 : grandTotal;
  }

  // 🆕 Wallet-aware helpers — `getOrderGrandTotal` keeps meaning "value of
  // the order" (unchanged, so nothing else that depends on it breaks).
  // These derive the wallet-adjusted "amount actually paid" on top of it.
  //
  // `order.walletAmount` is always null in practice (parsed from a
  // `wallet_amount` field the backend never sends) — the real amount, for
  // orders paid via local wallet-at-checkout, lives in
  // local_order_wallet_store.dart instead.
  double getOrderWalletUsed(Datum order) {
    final local = LocalOrderWalletStore.walletUsedFor(order.id?.toString());
    if (local > 0) return local;
    return order.walletAmount ?? 0;
  }

  double getOrderAmountPaid(Datum order) {
    final paid = getOrderGrandTotal(order) - getOrderWalletUsed(order);
    return paid < 0 ? 0 : paid;
  }

  List<Datum> getFilteredOrders() {
    List<Datum> orders = controller.myOrderList.where((order) {
      final status = order.orderStatus?.toLowerCase() ?? "";
      final isActive =
          status != "completed" &&
              status != "delivered" &&
              status != "cancelled";
      return isHistory.value ? !isActive : isActive;
    }).toList();

    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.trim().replaceAll('#', '').toLowerCase();

      orders = orders.where((order) {
        // Order ID
        final orderId = order.id?.toString().toLowerCase() ?? '';

        // Order Status
        final status = order.orderStatus?.toLowerCase() ?? '';

        // Product Name
        final productNames =
            order.cart?.items.values
                .map((item) => item.name?.toLowerCase() ?? '')
                .join(' ') ??
                '';

        // Search in Order ID + Status + Product Name
        return orderId.contains(query) ||
            status.contains(query) ||
            productNames.contains(query);
      }).toList();
    }

    if (selectedStatusFilter.value != null) {
      orders = orders.where((order) {
        return order.orderStatus?.toLowerCase() ==
            selectedStatusFilter.value!.toLowerCase();
      }).toList();
    }

    if (dateFilter.value != 'All Time') {
      final now = DateTime.now();
      orders = orders.where((order) {
        final orderDate = order.createdAt;
        if (orderDate == null) return false;
        final difference = now.difference(orderDate).inDays;
        if (difference < 0) return false;
        if (dateFilter.value == 'Last 7 Days') return difference <= 7;
        if (dateFilter.value == 'Last 30 Days') return difference <= 30;
        return true;
      }).toList();
    }

    return orders;
  }

  /// Per-user sequential order numbers (#1, #2, #3...) based on the
  /// order's creation date — oldest = #1 — instead of the raw backend
  /// `order.id`, which is a global id shared across every user's orders.
  /// Only used for what's shown on screen; every action (track / cancel /
  /// details / API calls) still uses the real `order.id`.
  Map<int, int> _buildOrderNumberMap() {
    final sorted = List<Datum>.from(controller.myOrderList)
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime(2000);
        final bDate = b.createdAt ?? DateTime(2000);
        return aDate.compareTo(bDate);
      });

    final Map<int, int> numberMap = {};
    for (int i = 0; i < sorted.length; i++) {
      final id = sorted[i].id;
      if (id != null) numberMap[id] = i + 1;
    }
    return numberMap;
  }

  Color statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case "completed":
      case "delivered":
        return Colors.greenAccent;
      case "pending":
        return Colors.orangeAccent;
      case "processing":
        return Colors.blueAccent;
      case "shipped":
      case "out_for_delivery":
        return Colors.purpleAccent;
      case "cancelled":
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  Widget statusBadge(String? status) {
    // Uses the semantic status color at fixed opacities (not white/dark
    // theme text colors), so this already reads correctly in both themes.
    final color = statusColor(status);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 420),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: Container(
        key: ValueKey<String>(status ?? 'unknown'),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.14),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Text(
          (status ?? "").toUpperCase(),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 11,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  Widget networkImage(String url, {double? height, double? width}) {
    Widget placeholder() => Container(
      height: height,
      width: width,
      color: _fieldBg,
      child: Icon(Icons.broken_image, color: _onBgFaint, size: 26),
    );

    if (url.isEmpty || !url.startsWith('http')) return placeholder();

    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          height: height,
          width: width,
          child: Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: primaryCyan,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => placeholder(),
    );
  }

  Widget glassCard({required Widget child, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: padding ?? EdgeInsets.zero,
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(18), child: child),
    );
  }

  /// Amazon/Flipkart-style label+value pair used in the grey info strip
  /// above each order ("ORDER PLACED", "TOTAL", "ORDER #").
  Widget _infoCell(String label, String value, {bool alignEnd = false}) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: _onBgFainter,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: _onBg,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Filter Orders bottom sheet. Kept as a fixed dark gradient regardless
  /// of app theme — same intentional choice as TrackingScreen's "Get Help"
  /// sheet — so it's NOT wired to _onBg/etc.
  void showFilterBottomSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final sheetBg = isDark
        ? const Color(0xFF071B34)
        : const Color(0xFFF8FFFD);

    final sheetSecondaryBg = isDark
        ? const Color(0xFF0B4F4A)
        : const Color(0xFFE3F5F2);

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF0B2530);

    final mutedTextColor = isDark
        ? Colors.white70
        : const Color(0xFF4B6B70);

    final faintTextColor = isDark
        ? Colors.white54
        : const Color(0xFF6B8A8E);

    final fieldBg = isDark
        ? Colors.white.withOpacity(.08)
        : const Color(0xFFF1FAF8);

    final borderColor = isDark
        ? Colors.white.withOpacity(.15)
        : const Color(0xFFD8EDEA);

    final dropdownBg = isDark
        ? const Color(0xFF11324A)
        : const Color(0xFFFFFFFF);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              sheetSecondaryBg,
              sheetBg,
            ],
          ),
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(28),
          ),
          border: Border(
            top: BorderSide(
              color: borderColor,
              width: 1,
            ),
          ),
        ),
        child: Obx(
              () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// ================= HANDLE =================
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white24
                        : const Color(0xFFB7D4D0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              /// ================= HEADER =================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Filter Orders",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  InkWell(
                    onTap: Get.back,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: fieldBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: borderColor,
                        ),
                      ),
                      child: Icon(
                        Icons.close,
                        color: mutedTextColor,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              /// ================= STATUS =================
              Text(
                "Status",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 10),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  "Pending",
                  "Processing",
                  "Completed",
                  "Delivered",
                  "Cancelled",
                ].map((status) {
                  final isSelected =
                      selectedStatusFilter.value == status;

                  final statusClr = statusColor(status);

                  return GestureDetector(
                    onTap: () {
                      selectedStatusFilter.value =
                      isSelected ? null : status;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? primaryCyan
                            : fieldBg,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: isSelected
                              ? primaryCyan
                              : borderColor,
                        ),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: isSelected
                              ? const Color(0xff071B34)
                              : mutedTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              /// ================= DATE RANGE =================
              Text(
                "Date Range",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 10),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                ),
                decoration: BoxDecoration(
                  color: fieldBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: borderColor,
                  ),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButtonFormField<String>(
                    value: dateFilter.value,

                    dropdownColor: dropdownBg,

                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: mutedTextColor,
                    ),

                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),

                    style: TextStyle(
                      color: textColor,
                      fontSize: 14,
                    ),

                    items: [
                      'All Time',
                      'Last 7 Days',
                      'Last 30 Days',
                    ].map(
                          (e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          e,
                          style: TextStyle(
                            color: textColor,
                          ),
                        ),
                      ),
                    ).toList(),

                    onChanged: (val) {
                      if (val != null) {
                        dateFilter.value = val;
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 28),

              /// ================= BUTTONS =================
              Row(
                children: [

                  /// RESET
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        selectedStatusFilter.value = null;
                        dateFilter.value = 'All Time';
                        Get.back();
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        side: BorderSide(
                          color: borderColor,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        "Reset",
                        style: TextStyle(
                          color: mutedTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// APPLY
                  Expanded(
                    child: ElevatedButton(
                      onPressed: Get.back,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryCyan,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Apply",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  /// Cancel-order confirmation dialog. Also kept as a fixed dark gradient
  /// by design, same reasoning as the filter sheet above.
  Future<void> showCancelDialog(int orderId) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final dialogBgTop = isDark
        ? const Color(0xFF0B4F4A)
        : const Color(0xFFE3F5F2);

    final dialogBgBottom = isDark
        ? const Color(0xFF071B34)
        : const Color(0xFFF8FFFD);

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF0B2530);

    final mutedTextColor = isDark
        ? Colors.white70
        : const Color(0xFF4B6B70);

    final borderColor = isDark
        ? Colors.white.withOpacity(.12)
        : const Color(0xFFD8EDEA);

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                dialogBgTop,
                dialogBgBottom,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  isDark ? .25 : .10,
                ),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// ================= TITLE =================
              Row(
                children: [
                  Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.redAccent,
                      size: 21,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Text(
                    "Cancel Order",
                    style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              /// ================= MESSAGE =================
              Text(
                "Are you sure you want to cancel this order?",
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 13.5,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 22),

              /// ================= BUTTONS =================
              Row(
                children: [

                  /// NO
                  Expanded(
                    child: OutlinedButton(
                      onPressed: Get.back,
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: borderColor,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "No",
                        style: TextStyle(
                          color: mutedTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  /// YES
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        Get.back();

                        final success =
                        await controller.cancelOrder(orderId);

                        if (success) {
                          Get.snackbar(
                            "Order Cancelled",
                            "Your order has been cancelled successfully.",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor:
                            const Color(0xff0B4F4A),
                            colorText: Colors.white,
                          );
                        } else {
                          Get.snackbar(
                            "Cancel Failed",
                            controller.errorMessage.value ??
                                "Could not cancel this order. Please try again.",
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.redAccent,
                            colorText: Colors.white,
                          );
                        }
                      },
                      child: const Text(
                        "Yes",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  void _openTracking(Datum order, int displayOrderNumber) {
    Get.to(
          () =>
          TrackingScreen(order: order, displayOrderNumber: displayOrderNumber),
      transition: Transition.cupertino,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _buyAgain(Datum order, List<dynamic> itemsList) {
    final cartController = Get.find<CartController>();
    for (final product in itemsList) {
      List<cart.Attribute> activeCartAttributes = [];
      if (product.attribute != null) {
        final histAttr = product.attribute!;
        final fallbackAttrId = product.optionsId.isNotEmpty
            ? product.optionsId.first
            : 0;

        List<cart.Option> parsedOptions = [];
        for (int i = 0; i < histAttr.optionName.length; i++) {
          final name = histAttr.optionName[i];
          final price = i < histAttr.optionPrice.length
              ? histAttr.optionPrice[i]
              : 0;

          parsedOptions.add(
            cart.Option(
              id: i + 1,
              attributeId: fallbackAttrId,
              name: name,
              keyword: name.toLowerCase(),
              price: price.toDouble(),
              stock: "unlimited",
            ),
          );
        }

        activeCartAttributes.add(
          cart.Attribute(
            id: fallbackAttrId,
            itemId: fallbackAttrId,
            name: histAttr.names.isNotEmpty ? histAttr.names.first : "Variant",
            keyword: histAttr.names.isNotEmpty
                ? histAttr.names.first.toLowerCase()
                : "variant",
            options: parsedOptions,
          ),
        );
      }

      final uniqueItemId = product.slug != null && product.slug!.isNotEmpty
          ? product.slug.hashCode
          : (product.optionsId.isNotEmpty
          ? product.optionsId.first
          : (product.name ?? '').hashCode);

      cartController.addToCart(
        cart.CartItem(
          cartId: 0,
          qty: product.qty ?? 1,
          itemId: uniqueItemId,
          name: product.name ?? "",
          slug: product.slug ?? "",
          photo: imageUrl(product.photo),
          discountPrice: product.price ?? 0.0,
          previousPrice: product.price ?? 0.0,
          gstRate: product.gstRate,
          attributes: activeCartAttributes,
        ),
      );
    }
    Get.to(() => const CartScreen());
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: _onBg),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: _onBg,
            size: 18,
          ),
          onPressed: () => Navigator.of(context).canPop()
              ? Navigator.pop(context)
              : Get.offAll(() => const CategoryScreen()),
        ),
        title: Column(
          children: [
            Text(
              "My Orders",
              style: TextStyle(
                color: _onBg,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              "Track and manage your purchases",
              style: TextStyle(color: _onBgFaint, fontSize: 11.5),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _bgGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            if (controller.isLoadingOrders.value) {
              return Center(
                child: CircularProgressIndicator(color: primaryCyan),
              );
            }

            final filteredList = getFilteredOrders();
            final orderNumberMap = _buildOrderNumberMap();

            return Column(
              children: [
                const SizedBox(height: 12),

                /// ================= PILL TABS =================
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: _fieldBg,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: _cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => isHistory.value = false,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: !isHistory.value
                                  ? primaryCyan
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(35),
                            ),
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                color: !isHistory.value
                                    ? const Color(0xff071B34)
                                    : _onBgMuted,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                              child:  Center(child: Text('active_orders'.tr)),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            isHistory.value = true;
                            selectedStatusFilter.value = null;
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: isHistory.value
                                  ? primaryCyan
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(35),
                            ),
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: TextStyle(
                                color: isHistory.value
                                    ? const Color(0xff071B34)
                                    : _onBgMuted,
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                              child:  Center(child: Text('order_history'.tr)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                /// ================= SEARCH + FILTER =================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: _fieldBg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _cardBorder),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => searchQuery.value = value,
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              hintText: 'search_orders_hint'.tr,
                              hintStyle: TextStyle(
                                color: _onBgFainter,
                                fontSize: 14,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: _onBgFaint,
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Obx(() {
                        final active =
                            selectedStatusFilter.value != null ||
                                dateFilter.value != 'All Time';
                        return InkWell(
                          onTap: showFilterBottomSheet,
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            height: 50,
                            width: 50,
                            decoration: BoxDecoration(
                              color: active
                                  ? primaryCyan.withOpacity(.18)
                                  : _fieldBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: active ? primaryCyan : _cardBorder,
                              ),
                            ),
                            child: AnimatedRotation(
                              turns: active ? 0.02 : 0,
                              duration: const Duration(milliseconds: 220),
                              child: Icon(
                                Icons.tune_rounded,
                                color: active ? primaryCyan : _onBgMuted,
                                size: 20,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.03),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: filteredList.isEmpty
                        ? Center(
                      key: ValueKey('empty_${isHistory.value}'),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 90,
                            width: 90,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _fieldBg,
                            ),
                            child: Icon(
                              isHistory.value
                                  ? Icons.history
                                  : Icons.local_shipping_outlined,
                              size: 40,
                              color: _onBgFainter,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            isHistory.value
                                ? "No order history found"
                                : "No active orders found",
                            style: TextStyle(
                              color: _onBgFaint,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    )
                        : ListView.builder(
                      key: ValueKey(
                        'list_${isHistory.value}_${filteredList.length}',
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final order = filteredList[index];
                        final grandTotal = getOrderGrandTotal(order);
                        final walletUsed = getOrderWalletUsed(
                          order,
                        ); // 🆕
                        final amountPaid = getOrderAmountPaid(
                          order,
                        ); // 🆕
                        final itemsList =
                            order.cart?.items.values.toList() ?? [];
                        final currency = order.currencySign ?? '\$';
                        final displayNumber =
                            orderNumberMap[order.id] ?? order.id ?? 0;
                        final dateStr = order.createdAt != null
                            ? "${order.createdAt!.day.toString().padLeft(2, '0')}/${order.createdAt!.month.toString().padLeft(2, '0')}/${order.createdAt!.year}"
                            : "-";

                        return _FadeSlideIn(
                          index: index,
                          child: glassCard(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.stretch,
                              children: [
                                /// ============ AMAZON-STYLE INFO STRIP ============
                                InkWell(
                                  onTap: () => Get.to(
                                        () => OrderDetailScreen(
                                      order: order,
                                      displayOrderNumber: displayNumber,
                                    ),
                                  ),
                                  child: Container(
                                    color: infoStripColor,
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      12,
                                      16,
                                      12,
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        _infoCell(
                                          "Order Placed",
                                          dateStr,
                                        ),

                                        const SizedBox(width: 18),

                                        _infoCell(
                                          "Total",
                                          "$currency${(walletUsed > 0 ? amountPaid : grandTotal).toStringAsFixed(2)}",
                                        ),

                                        const Spacer(),

                                        _infoCell(
                                          "Order ",
                                          "$displayNumber",
                                          alignEnd: true,
                                        ),

                                        const SizedBox(width: 10),

                                        Icon(
                                          Icons.chevron_right_rounded,
                                          color: _onBgFainter,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                  color: _cardBorder,
                                  height: 1,
                                ),

                                /// ============ STATUS ROW ============
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    4,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                    children: [
                                      statusBadge(order.orderStatus),
                                      Text(
                                        itemsList.length == 1
                                            ? "1 item"
                                            : "${itemsList.length} items",
                                        style: TextStyle(
                                          color: _onBgFainter,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                /// ============ WALLET INDICATOR (🆕) ============
                                if (walletUsed > 0)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      0,
                                      16,
                                      8,
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons
                                              .account_balance_wallet_rounded,
                                          color: Colors.tealAccent,
                                          size: 13,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          "$currency${walletUsed.toStringAsFixed(2)} paid via Wallet",
                                          style: const TextStyle(
                                            color: Colors.tealAccent,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                /// ============ PRODUCT LIST (all items, Amazon-style) ============
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    6,
                                    16,
                                    14,
                                  ),
                                  child: Column(
                                    children: itemsList.map((item) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                              BorderRadius.circular(
                                                10,
                                              ),
                                              child: networkImage(
                                                imageUrl(item.photo),
                                                height: 54,
                                                width: 54,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,
                                                children: [
                                                  Text(
                                                    item.name ?? "",
                                                    maxLines: 2,
                                                    overflow: TextOverflow
                                                        .ellipsis,
                                                    style:
                                                    TextStyle(
                                                      color: _onBg,
                                                      fontWeight:
                                                      FontWeight
                                                          .w600,
                                                      fontSize: 13,
                                                      height: 1.25,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 4,
                                                  ),
                                                  Text(
                                                    "Qty: ${item.qty}  •  $currency${item.price?.toStringAsFixed(2)}",
                                                    style:
                                                    TextStyle(
                                                      color:
                                                      _onBgFaint,
                                                      fontSize: 11.5,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),

                                Divider(
                                  color: _cardBorder,
                                  height: 1,
                                ),

                                /// ============ ACTION ROW (Amazon style buttons) ============
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    12,
                                    16,
                                    14,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () => Get.to(
                                                () => OrderDetailScreen(
                                              order: order,
                                              displayOrderNumber:
                                              orderNumberMap[order.id] ??
                                                  order.id ??
                                                  0,
                                            ),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            foregroundColor: _onBgMuted,
                                            side: BorderSide(
                                              color: _cardBorder,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 11,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          child: const Text(
                                            "View Details",
                                            style: TextStyle(
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 10),

                                      if (!isHistory.value) ...[
                                        Expanded(
                                          child: _AnimatedTrackButton(
                                            onTap: () => _openTracking(
                                              order,
                                              orderNumberMap[order.id] ??
                                                  order.id ??
                                                  0,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 10),

                                        _AnimatedCancelButton(
                                          onTap: () => showCancelDialog(
                                            order.id ?? 0,
                                          ),
                                        ),
                                      ] else
                                        Expanded(
                                          child: _AnimatedBuyAgainButton(
                                            onBuyAgain: () => _buyAgain(
                                              order,
                                              itemsList,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// ================= STAGGERED FADE + SLIDE ENTRANCE ANIMATION =================
class _FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;

  const _FadeSlideIn({required this.child, required this.index});

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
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
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    final delayMs = (widget.index * 55).clamp(0, 400);
    Future.delayed(Duration(milliseconds: delayMs), () {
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

/// ================= ANIMATED TRACK BUTTON =================
class _AnimatedTrackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedTrackButton({required this.onTap});

  @override
  State<_AnimatedTrackButton> createState() => _AnimatedTrackButtonState();
}

class _AnimatedTrackButtonState extends State<_AnimatedTrackButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _iconSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.88), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.88, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _iconSlide = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 6.0), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  Future<void> _handleTap() async {
    if (_controller.isAnimating) return;
    await _controller.forward(from: 0);
    widget.onTap();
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
      builder: (context, child) =>
          Transform.scale(scale: _scale.value, child: child),
      child: ElevatedButton(
        onPressed: _handleTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _OrderScreenState.primaryCyan,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _iconSlide,
              builder: (context, _) => Transform.translate(
                offset: Offset(_iconSlide.value, 0),
                child: const Icon(Icons.local_shipping_outlined, size: 15),
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              "Track",
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= ANIMATED CANCEL BUTTON =================
class _AnimatedCancelButton extends StatefulWidget {
  final VoidCallback onTap;

  const _AnimatedCancelButton({required this.onTap});

  @override
  State<_AnimatedCancelButton> createState() => _AnimatedCancelButtonState();
}

class _AnimatedCancelButtonState extends State<_AnimatedCancelButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shake;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: -3.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -3.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  Future<void> _handleTap() async {
    if (_controller.isAnimating) return;
    await _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) =>
          Transform.translate(offset: Offset(_shake.value, 0), child: child),
      child: OutlinedButton(
        onPressed: _handleTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: const BorderSide(color: Colors.redAccent),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Icon(Icons.close_rounded, size: 17),
      ),
    );
  }
}

/// ================= ANIMATED BUY AGAIN BUTTON =================
enum _BuyAgainState { idle, adding, added }

class _AnimatedBuyAgainButton extends StatefulWidget {
  final VoidCallback onBuyAgain;

  const _AnimatedBuyAgainButton({required this.onBuyAgain});

  @override
  State<_AnimatedBuyAgainButton> createState() =>
      _AnimatedBuyAgainButtonState();
}

class _AnimatedBuyAgainButtonState extends State<_AnimatedBuyAgainButton>
    with SingleTickerProviderStateMixin {
  _BuyAgainState _state = _BuyAgainState.idle;
  late final AnimationController _bounceController;
  late final Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _bounce =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 25),
          TweenSequenceItem(tween: Tween(begin: -10.0, end: 2.0), weight: 25),
          TweenSequenceItem(tween: Tween(begin: 2.0, end: -4.0), weight: 25),
          TweenSequenceItem(tween: Tween(begin: -4.0, end: 0.0), weight: 25),
        ]).animate(
          CurvedAnimation(parent: _bounceController, curve: Curves.easeOut),
        );
  }

  Future<void> _handleTap() async {
    if (_state != _BuyAgainState.idle) return;

    setState(() => _state = _BuyAgainState.adding);
    _bounceController.forward(from: 0);

    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    setState(() => _state = _BuyAgainState.added);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    widget.onBuyAgain();

    setState(() => _state = _BuyAgainState.idle);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  IconData get _icon {
    switch (_state) {
      case _BuyAgainState.adding:
        return Icons.shopping_cart_outlined;
      case _BuyAgainState.added:
        return Icons.check_circle_rounded;
      case _BuyAgainState.idle:
        return Icons.refresh_rounded;
    }
  }

  String get _label {
    switch (_state) {
      case _BuyAgainState.adding:
        return "Adding...";
      case _BuyAgainState.added:
        return "Added";
      case _BuyAgainState.idle:
        return "Buy Again";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _state != _BuyAgainState.idle;

    return ElevatedButton(
      onPressed: isBusy ? null : _handleTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: _OrderScreenState.primaryCyan,
        foregroundColor: Colors.black,
        disabledBackgroundColor: _OrderScreenState.primaryCyan.withOpacity(.5),
        disabledForegroundColor: Colors.black,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _bounce,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, _bounce.value),
              child: child,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(_icon, key: ValueKey<IconData>(_icon), size: 16),
            ),
          ),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              _label,
              key: ValueKey<String>(_label),
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}