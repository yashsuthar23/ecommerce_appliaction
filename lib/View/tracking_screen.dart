import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Model/order_model.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class TrackingScreen extends StatelessWidget {
  final Datum order;

  // Customer-facing order number.
  // This is NOT the actual database order.id.
  final int displayOrderNumber;

  TrackingScreen({
    super.key,
    required this.order,
    required this.displayOrderNumber,
  });

  static Color get primaryCyan => ThemeController.to.accentColor.value;

  static const Color darkBgTop = Color(0xff071B34);
  static const Color darkBgMid = Color(0xff0B4F4A);
  static const Color darkBgBottom = Color(0xff169B8F);

  bool _isDark = true;

  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;

  Color _cardBg = darkBgTop;
  Color _cardBorder = Colors.white24;
  Color _fieldBg = Colors.white10;

  List<Color> _bgGradient = const [
    darkBgTop,
    darkBgMid,
    darkBgBottom,
  ];

  // ============================================================
  // THEME
  // ============================================================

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

      _bgGradient = const [
        darkBgTop,
        darkBgMid,
        darkBgBottom,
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

  // ============================================================
  // IMAGE
  // ============================================================

  String imageUrl(String? path) {
    if (path == null || path.isEmpty) return "";

    return path.replaceAll(
      "/storage/images/products/",
      "/storage/images/",
    );
  }

  Widget networkImage(
      String url, {
        double? height,
        double? width,
      }) {
    if (url.isEmpty || !url.startsWith("http")) {
      return Container(
        height: height,
        width: width,
        color: _fieldBg,
        child: Icon(
          Icons.broken_image,
          color: _onBgFaint,
          size: 30,
        ),
      );
    }

    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      loadingBuilder: (
          context,
          child,
          progress,
          ) {
        if (progress == null) return child;

        return Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: primaryCyan,
            ),
          ),
        );
      },
      errorBuilder: (
          _,
          error,
          __,
          ) {
        return Container(
          color: _fieldBg,
          child: Icon(
            Icons.image_not_supported,
            color: _onBgFaint,
            size: 30,
          ),
        );
      },
    );
  }

  // ============================================================
  // ORDER STATUS
  // ============================================================

  int currentStep() {
    switch (order.orderStatus?.toLowerCase()) {
      case "pending":
      case "confirmed":
      case "processing":
        return 0;

      case "shipped":
        return 1;

      case "out_for_delivery":
      case "out for delivery":
        return 2;

      case "delivered":
      case "completed":
        return 3;

      default:
        return 0;
    }
  }

  Color statusColor() {
    switch (order.orderStatus?.toLowerCase()) {
      case "completed":
      case "delivered":
        return Colors.greenAccent;

      case "processing":
      case "confirmed":
        return Colors.blueAccent;

      case "shipped":
      case "out_for_delivery":
        return Colors.purpleAccent;

      case "cancelled":
        return Colors.redAccent;

      default:
        return Colors.orangeAccent;
    }
  }

  // ============================================================
  // DATE
  // ============================================================

  String _month(DateTime d) {
    return const [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ][d.month - 1];
  }

  String _weekday(DateTime d) {
    return const [
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
      "Sun",
    ][d.weekday - 1];
  }

  String _fmtDay(DateTime d) {
    return "${_weekday(d)}, ${d.day} ${_month(d)}";
  }

  String _fmtDateTime(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final ampm = d.hour >= 12 ? "PM" : "AM";
    final min = d.minute.toString().padLeft(2, '0');

    return "${_fmtDay(d)} • $h:$min $ampm";
  }

  DateTime get _orderDate {
    return order.createdAt ?? DateTime.now();
  }

  DateTime get _estimatedDelivery {
    return _orderDate.add(
      const Duration(days: 5),
    );
  }

  DateTime _stepTime(int stepIndex) {
    final totalHours =
        _estimatedDelivery.difference(_orderDate).inHours;

    final perStep = totalHours / 3;

    return _orderDate.add(
      Duration(
        hours: (perStep * stepIndex).round(),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    final productEntries =
        order.cart?.items.entries.toList() ?? [];

    final step = currentStep();

    final cancelled =
        order.orderStatus?.toLowerCase() == "cancelled";

    final delivered =
        step >= 3 && !cancelled;

    return Scaffold(
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        iconTheme: IconThemeData(color: _onBg),

        title: Text(
          "Track Order",
          style: TextStyle(
            color: _onBg,
            fontWeight: FontWeight.bold,
          ),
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),

            child: Column(
              children: [
                // ==================================================
                // ESTIMATED DELIVERY
                // ==================================================

                _deliveryBanner(
                  cancelled,
                  delivered,
                ),

                // ==================================================
                // CUSTOMER ORDER NUMBER
                // ==================================================

                _CopyableOrderIdRow(
                  orderId: "$displayOrderNumber",
                  onCopy: () {
                    _copyOrderNumber(context);
                  },
                  bgColor: _cardBg,
                  borderColor: _cardBorder,
                  textColor: _onBg,
                  mutedColor: _onBgFaint,
                ),

                // ==================================================
                // PRODUCTS
                // ==================================================

                if (productEntries.isNotEmpty)
                  glassCard(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${productEntries.length} item${productEntries.length > 1 ? 's' : ''} in this shipment",
                          style: TextStyle(
                            color: _onBgMuted,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 12),

                        for (
                        int i = 0;
                        i < productEntries.length;
                        i++
                        ) ...[
                          _FadeSlideUp(
                            index: i,
                            child: _productRow(
                              productEntries[i].value,
                            ),
                          ),

                          if (
                          i != productEntries.length - 1
                          )
                            Divider(
                              color: _onBgFainter,
                              height: 22,
                            ),
                        ],
                      ],
                    ),
                  ),

                // ==================================================
                // TRACKING DETAILS
                // ==================================================

                if (!cancelled)
                  glassCard(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tracking Details",
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        // ORDER PLACED

                        _FadeSlideUp(
                          index: 0,
                          baseDelay:
                          const Duration(milliseconds: 100),
                          child: _buildTimeline(
                            "Order Placed",
                            "Your order has been confirmed",
                            _stepTime(0),
                            step >= 0,
                            lineCompleted: step > 0,
                            popDelay: Duration.zero,
                          ),
                        ),

                        // SHIPPED

                        _FadeSlideUp(
                          index: 1,
                          baseDelay:
                          const Duration(milliseconds: 160),
                          child: _buildTimeline(
                            "Shipped",
                            "Your item has left the warehouse",
                            _stepTime(1),
                            step >= 1,
                            lineCompleted: step > 1,
                            popDelay:
                            const Duration(milliseconds: 120),
                          ),
                        ),

                        // OUT FOR DELIVERY

                        _FadeSlideUp(
                          index: 2,
                          baseDelay:
                          const Duration(milliseconds: 220),
                          child: _buildTimeline(
                            "Out for Delivery",
                            "Courier is on the way to you",
                            _stepTime(2),
                            step >= 2,
                            lineCompleted: step > 2,
                            popDelay:
                            const Duration(milliseconds: 240),
                          ),
                        ),

                        // DELIVERED

                        _FadeSlideUp(
                          index: 3,
                          baseDelay:
                          const Duration(milliseconds: 280),
                          child: _buildTimeline(
                            "Delivered",
                            delivered
                                ? "Package delivered successfully"
                                : "Expected by ${_fmtDay(_estimatedDelivery)}",
                            _stepTime(3),
                            step >= 3,
                            lineCompleted: false,
                            isLast: true,
                            popDelay:
                            const Duration(milliseconds: 360),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ==================================================
                // CANCELLED
                // ==================================================

                if (cancelled)
                  glassCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cancel_outlined,
                          color: Colors.redAccent,
                          size: 22,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            "This order was cancelled. If you were charged, refund will be processed as per policy.",
                            style: TextStyle(
                              color: _onBgMuted,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // ==================================================
                // SHIPPING ADDRESS
                // ==================================================

                glassCard(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: primaryCyan,
                            size: 18,
                          ),

                          SizedBox(width: 6),

                          Text(
                            "Shipping Address",
                            style: TextStyle(
                              color: primaryCyan,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "${order.shippingInfo?.shipFirstName ?? ""} "
                            "${order.shippingInfo?.shipLastName ?? ""}"
                            .trim(),
                        style: TextStyle(
                          color: _onBg,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        order.shippingInfo?.shipAddress1 ?? "",
                        style: TextStyle(
                          color: _onBgMuted,
                        ),
                      ),

                      Text(
                        "${order.shippingInfo?.shipCity ?? ""}, "
                            "${order.shippingInfo?.shipCountry ?? ""}",
                        style: TextStyle(
                          color: _onBgMuted,
                        ),
                      ),

                      if (
                      order.shippingInfo?.shipPhone != null
                      ) ...[
                        const SizedBox(height: 4),

                        Text(
                          "Phone: ${order.shippingInfo!.shipPhone!}",
                          style: TextStyle(
                            color: _onBgFaint,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // ==================================================
                // PAYMENT
                // ==================================================

                glassCard(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.payment,
                            color: primaryCyan,
                            size: 18,
                          ),

                          SizedBox(width: 6),

                          Text(
                            "Payment Details",
                            style: TextStyle(
                              color: primaryCyan,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Method :",
                            style: TextStyle(
                              color: _onBgMuted,
                            ),
                          ),

                          Text(
                            (order.paymentMethod ?? "N/A")
                                .toUpperCase(),
                            style: TextStyle(
                              color: _onBg,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Status :",
                            style: TextStyle(
                              color: _onBgMuted,
                            ),
                          ),

                          Text(
                            order.paymentStatus ?? "Pending",
                            style: TextStyle(
                              color:
                              order.paymentStatus
                                  ?.toLowerCase() ==
                                  "paid"
                                  ? Colors.greenAccent
                                  : Colors.orangeAccent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // ==================================================
                // HELP
                // ==================================================

                if (!cancelled)
                  glassCard(
                    child: Row(
                      children: [
                        Icon(
                          Icons.headset_mic_outlined,
                          color: primaryCyan,
                          size: 20,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            "Need help with delivery?",
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 13.5,
                            ),
                          ),
                        ),

                        _GetHelpButton(
                          onGetHelp: () {
                            _showGetHelpSheet(context);
                          },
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

  // ============================================================
  // DELIVERY BANNER
  // ============================================================

  Widget _deliveryBanner(
      bool cancelled,
      bool delivered,
      ) {
    final label = cancelled
        ? "Order Cancelled"
        : delivered
        ? "Delivered"
        : "Arriving ${_fmtDay(_estimatedDelivery)}";

    final shouldPulse =
        !cancelled && !delivered;

    Widget icon = Icon(
      cancelled
          ? Icons.cancel_outlined
          : delivered
          ? Icons.check_circle
          : Icons.local_shipping_outlined,
      color: statusColor(),
      size: 26,
    );

    if (shouldPulse) {
      icon = _PulseIcon(child: icon);
    }

    return _FadeScaleIn(
      child: glassCard(
        child: Row(
          children: [
            Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor().withOpacity(.15),
                border: Border.all(
                  color: statusColor(),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: icon,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: statusColor(),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    order.orderStatus?.toUpperCase() ??
                        "PENDING",
                    style: TextStyle(
                      color: _onBgFaint,
                      fontSize: 11.5,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PRODUCT ROW
  // ============================================================

  Widget _productRow(dynamic item) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius:
          BorderRadius.circular(12),
          child: networkImage(
            imageUrl(item.photo),
            height: 64,
            width: 64,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                item.name ?? "Product",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _onBg,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                "Qty: ${item.qty ?? 1}",
                style: TextStyle(
                  color: _onBgMuted,
                  fontSize: 12.5,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                "₹${item.price ?? 0}",
                style: TextStyle(
                  color: primaryCyan,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TIMELINE
  // ============================================================

  Widget _buildTimeline(
      String title,
      String subtitle,
      DateTime time,
      bool stepCompleted, {
        required bool lineCompleted,
        bool isLast = false,
        Duration popDelay = Duration.zero,
      }) {
    return _AnimatedTimelineItem(
      title: title,
      subtitle: subtitle,
      time: time,
      stepCompleted: stepCompleted,
      lineCompleted: lineCompleted,
      isLast: isLast,
      popDelay: popDelay,
      textColor: _onBg,
      mutedColor: _onBgFaint,
      faintColor: _onBgFainter,
      lineColor: primaryCyan,
      inactiveLineColor: _onBgFainter,
    );
  }

  // ============================================================
  // GLASS CARD
  // ============================================================

  Widget glassCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(
        bottom: 16,
      ),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius:
        BorderRadius.circular(24),
        border: Border.all(
          color: _cardBorder,
        ),
      ),
      child: child,
    );
  }

  // ============================================================
  // COPY CUSTOMER ORDER NUMBER
  // ============================================================

  void _copyOrderNumber(
      BuildContext context,
      ) {
    Clipboard.setData(
      ClipboardData(
        text: displayOrderNumber.toString(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Order #$displayOrderNumber copied!",
        ),
        backgroundColor:
        const Color(0xff0B4F4A),
        duration:
        const Duration(seconds: 2),
      ),
    );
  }

  // ============================================================
  // WHATSAPP
  // ============================================================

  Future<void> _openWhatsApp(
      BuildContext context,
      ) async {
    const String phoneNumber =
        "919876543210";

    final String message =
        "Hi, I need help tracking my order #$displayOrderNumber";

    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$phoneNumber"
          "?text=${Uri.encodeComponent(message)}",
    );

    try {
      if (await canLaunchUrl(
        whatsappUrl,
      )) {
        await launchUrl(
          whatsappUrl,
          mode: LaunchMode.externalApplication,
        );
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            const SnackBar(
              content: Text(
                "WhatsApp is not installed on this device.",
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              "Could not open WhatsApp: $e",
            ),
          ),
        );
      }
    }
  }

  // ============================================================
  // PHONE CALL
  // ============================================================

  Future<void> _makePhoneCall(
      BuildContext context,
      ) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: '+919876543210',
    );

    try {
      if (await canLaunchUrl(
        launchUri,
      )) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            const SnackBar(
              content: Text(
                "Unable to make calls on this device.",
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              "Could not start call: $e",
            ),
          ),
        );
      }
    }
  }

  // ============================================================
  // HELP SHEET
  // ============================================================

  void _showGetHelpSheet(
      BuildContext context,
      ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding:
          const EdgeInsets.fromLTRB(
            20,
            12,
            20,
            28,
          ),
          decoration:
          const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                darkBgMid,
                darkBgTop,
              ],
              begin:
              Alignment.topCenter,
              end:
              Alignment.bottomCenter,
            ),
            borderRadius:
            BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize:
            MainAxisSize.min,
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin:
                  const EdgeInsets.only(
                    bottom: 18,
                  ),
                  decoration:
                  BoxDecoration(
                    color: Colors.white24,
                    borderRadius:
                    BorderRadius.circular(4),
                  ),
                ),
              ),

              Text(
                "Need help with Order #$displayOrderNumber?",
                style:
                const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight:
                  FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                "Choose how you'd like to reach us.",
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 12.5,
                ),
              ),

              const SizedBox(height: 20),

              _helpOptionTile(
                icon:
                Icons.local_shipping_outlined,
                iconColor:
                Colors.orangeAccent,
                title:
                "My package is delayed",
                onTap: () {
                  Navigator.pop(
                    sheetContext,
                  );

                  _openWhatsApp(
                    context,
                  );
                },
              ),

              const SizedBox(height: 10),

              _helpOptionTile(
                icon:
                Icons.location_off_outlined,
                iconColor:
                primaryCyan,
                title:
                "Wrong address / change delivery details",
                onTap: () {
                  Navigator.pop(
                    sheetContext,
                  );

                  _openWhatsApp(
                    context,
                  );
                },
              ),

              const SizedBox(height: 10),

              _helpOptionTile(
                icon:
                Icons.chat_bubble_outline,
                iconColor:
                Colors.greenAccent,
                title:
                "Chat with us on WhatsApp",
                onTap: () {
                  Navigator.pop(
                    sheetContext,
                  );

                  _openWhatsApp(
                    context,
                  );
                },
              ),

              const SizedBox(height: 10),

              _helpOptionTile(
                icon:
                Icons.call_outlined,
                iconColor:
                Colors.blueAccent,
                title:
                "Call customer support",
                onTap: () {
                  Navigator.pop(
                    sheetContext,
                  );

                  _makePhoneCall(
                    context,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _helpOptionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius:
      BorderRadius.circular(14),
      child: Container(
        padding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        decoration:
        BoxDecoration(
          color: Colors.white
              .withOpacity(.06),
          borderRadius:
          BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white
                .withOpacity(.1),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: iconColor,
              size: 20,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                style:
                const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                ),
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: Colors.white38,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// ANIMATED TIMELINE ITEM
// ============================================================================

class _AnimatedTimelineItem
    extends StatefulWidget {
  final String title;
  final String subtitle;
  final DateTime time;

  final bool stepCompleted;
  final bool lineCompleted;
  final bool isLast;

  final Duration popDelay;

  final Color textColor;
  final Color mutedColor;
  final Color faintColor;

  final Color lineColor;
  final Color inactiveLineColor;

  const _AnimatedTimelineItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.stepCompleted,
    required this.lineCompleted,
    required this.isLast,
    required this.popDelay,
    required this.textColor,
    required this.mutedColor,
    required this.faintColor,
    required this.lineColor,
    required this.inactiveLineColor,
  });

  @override
  State<_AnimatedTimelineItem>
  createState() =>
      _AnimatedTimelineItemState();
}

class _AnimatedTimelineItemState
    extends State<_AnimatedTimelineItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController
  _controller;

  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _dotScale;
  late final Animation<double> _lineProgress;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(
          vsync: this,
          duration:
          const Duration(milliseconds: 650),
        );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(
        0.0,
        0.65,
        curve: Curves.easeOut,
      ),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(
          0.0,
          0.65,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _dotScale =
        Tween<double>(
          begin: 0.35,
          end: 1.0,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(
              0.15,
              0.65,
              curve: Curves.easeOutBack,
            ),
          ),
        );

    _lineProgress =
        CurvedAnimation(
          parent: _controller,
          curve: const Interval(
            0.35,
            1.0,
            curve: Curves.easeOutCubic,
          ),
        );

    Future.delayed(
      widget.popDelay,
          () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (
          context,
          child,
          ) {
        return Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            // ==========================================================
            // LEFT TIMELINE
            // ==========================================================

            SizedBox(
              width: 24,
              child: Column(
                children: [
                  Transform.scale(
                    scale:
                    widget.stepCompleted
                        ? _dotScale.value
                        : 1.0,
                    child: _buildDot(),
                  ),

                  if (!widget.isLast)
                    SizedBox(
                      height: 52,
                      child: Align(
                        alignment:
                        Alignment.topCenter,
                        child: Container(
                          width: 2.5,
                          height:
                          widget.lineCompleted
                              ? 52 *
                              _lineProgress
                                  .value
                              : 0,
                          decoration:
                          BoxDecoration(
                            color:
                            widget.lineColor,
                            borderRadius:
                            BorderRadius
                                .circular(
                              10,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(width: 15),

            // ==========================================================
            // TEXT
            // ==========================================================

            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Padding(
                    padding:
                    const EdgeInsets.only(
                      top: 2,
                      bottom: 18,
                    ),
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                      children: [
                        Text(
                          widget.title,
                          style: TextStyle(
                            color:
                            widget.stepCompleted
                                ? widget
                                .textColor
                                : widget
                                .faintColor,
                            fontSize: 15,
                            fontWeight:
                            widget
                                .stepCompleted
                                ? FontWeight
                                .bold
                                : FontWeight
                                .normal,
                          ),
                        ),

                        const SizedBox(
                          height: 3,
                        ),

                        Text(
                          widget.subtitle,
                          style: TextStyle(
                            color:
                            widget.stepCompleted
                                ? widget
                                .mutedColor
                                : widget
                                .faintColor,
                            fontSize: 12,
                          ),
                        ),

                        if (widget
                            .stepCompleted) ...[
                          const SizedBox(
                            height: 3,
                          ),

                          Text(
                            _formatDateTime(
                              widget.time,
                            ),
                            style: TextStyle(
                              color: widget
                                  .faintColor,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DOT
  // ============================================================

  Widget _buildDot() {
    if (!widget.stepCompleted) {
      return Container(
        width: 24,
        height: 24,
        decoration:
        BoxDecoration(
          shape: BoxShape.circle,
          color: TrackingScreen
              .primaryCyan
              .withOpacity(.10),
          border: Border.all(
            color: TrackingScreen
                .primaryCyan
                .withOpacity(.45),
          ),
        ),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration:
       BoxDecoration(
        shape: BoxShape.circle,
        color:
        TrackingScreen.primaryCyan,
      ),
      child: const Center(
        child: Icon(
          Icons.check,
          size: 14,
          color: Color(0xff071B34),
        ),
      ),
    );
  }

  // ============================================================
  // DATE
  // ============================================================

  String _formatDateTime(
      DateTime d,
      ) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];

    const weekdays = [
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
      "Sun",
    ];

    final h =
    d.hour % 12 == 0
        ? 12
        : d.hour % 12;

    final ampm =
    d.hour >= 12 ? "PM" : "AM";

    final min =
    d.minute.toString().padLeft(
      2,
      '0',
    );

    return "${weekdays[d.weekday - 1]}, "
        "${d.day} ${months[d.month - 1]} • "
        "$h:$min $ampm";
  }
}

// ============================================================================
// FADE + SCALE
// ============================================================================

class _FadeScaleIn
    extends StatefulWidget {
  final Widget child;

  final Duration duration;

  const _FadeScaleIn({
    required this.child,
    this.duration =
    const Duration(
      milliseconds: 480,
    ),
  });

  @override
  State<_FadeScaleIn> createState() =>
      _FadeScaleInState();
}

class _FadeScaleInState
    extends State<_FadeScaleIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController
  _controller;

  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(
          vsync: this,
          duration: widget.duration,
        );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _scale =
        Tween<double>(
          begin: .9,
          end: 1.0,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutBack,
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
  Widget build(
      BuildContext context,
      ) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: widget.child,
      ),
    );
  }
}

// ============================================================================
// PULSE
// ============================================================================

class _PulseIcon
    extends StatefulWidget {
  final Widget child;

  const _PulseIcon({
    required this.child,
  });

  @override
  State<_PulseIcon> createState() =>
      _PulseIconState();
}

class _PulseIconState
    extends State<_PulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController
  _controller;

  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();

    _controller =
    AnimationController(
      vsync: this,
      duration:
      const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scale =
        Tween<double>(
          begin: 1.0,
          end: 1.14,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return ScaleTransition(
      scale: _scale,
      child: widget.child,
    );
  }
}

// ============================================================================
// FADE + SLIDE UP
// ============================================================================

class _FadeSlideUp
    extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;

  const _FadeSlideUp({
    required this.child,
    this.index = 0,
    this.baseDelay =
    const Duration(milliseconds: 70),
  });

  @override
  State<_FadeSlideUp> createState() =>
      _FadeSlideUpState();
}

class _FadeSlideUpState
    extends State<_FadeSlideUp>
    with SingleTickerProviderStateMixin {
  late final AnimationController
  _controller;

  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(
          vsync: this,
          duration:
          const Duration(milliseconds: 420),
        );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slide =
        Tween<Offset>(
          begin: const Offset(0, .08),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutCubic,
          ),
        );

    final delayMs =
    (widget.index *
        widget
            .baseDelay
            .inMilliseconds)
        .clamp(0, 900);

    Future.delayed(
      Duration(milliseconds: delayMs),
          () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

// ============================================================================
// GET HELP BUTTON
// ============================================================================

enum _GetHelpState {
  idle,
  connecting,
  opened,
}

class _GetHelpButton
    extends StatefulWidget {
  final VoidCallback onGetHelp;

  const _GetHelpButton({
    required this.onGetHelp,
  });

  @override
  State<_GetHelpButton> createState() =>
      _GetHelpButtonState();
}

class _GetHelpButtonState
    extends State<_GetHelpButton> {
  _GetHelpState _state =
      _GetHelpState.idle;

  Future<void> _handleTap() async {
    if (_state !=
        _GetHelpState.idle) {
      return;
    }

    setState(() {
      _state =
          _GetHelpState.connecting;
    });

    await Future.delayed(
      const Duration(milliseconds: 450),
    );

    if (!mounted) return;

    widget.onGetHelp();

    setState(() {
      _state =
          _GetHelpState.opened;
    });

    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    if (!mounted) return;

    setState(() {
      _state =
          _GetHelpState.idle;
    });
  }

  String get _label {
    switch (_state) {
      case _GetHelpState.connecting:
        return "Connecting...";

      case _GetHelpState.opened:
        return "✓ Support Opened";

      case _GetHelpState.idle:
        return "Get Help";
    }
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    final isBusy =
        _state !=
            _GetHelpState.idle;

    final isOpened =
        _state ==
            _GetHelpState.opened;

    return TextButton(
      onPressed:
      isBusy ? null : _handleTap,

      style:
      TextButton.styleFrom(
        foregroundColor: isOpened
            ? Colors.greenAccent
            : TrackingScreen
            .primaryCyan,
      ),

      child: AnimatedSwitcher(
        duration:
        const Duration(milliseconds: 200),

        transitionBuilder: (
            child,
            animation,
            ) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
              Tween<Offset>(
                begin:
                const Offset(0, .3),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },

        child: Text(
          _label,
          key: ValueKey<String>(
            _label,
          ),
          style:
          const TextStyle(
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// COPYABLE ORDER NUMBER ROW
// ============================================================================

class _CopyableOrderIdRow
    extends StatefulWidget {
  final String orderId;
  final VoidCallback onCopy;

  final Color bgColor;
  final Color borderColor;
  final Color textColor;
  final Color mutedColor;

  const _CopyableOrderIdRow({
    required this.orderId,
    required this.onCopy,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  State<_CopyableOrderIdRow> createState() =>
      _CopyableOrderIdRowState();
}

class _CopyableOrderIdRowState
    extends State<_CopyableOrderIdRow> {
  double _scale = 1.0;

  void _onTapDown(
      TapDownDetails details,
      ) {
    setState(() {
      _scale = .97;
    });
  }

  void _onTapCancel() {
    setState(() {
      _scale = 1.0;
    });
  }

  void _onTapUp(
      TapUpDetails details,
      ) {
    setState(() {
      _scale = 1.0;
    });

    widget.onCopy();
  }

  @override
  Widget build(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,

      margin:
      const EdgeInsets.only(
        bottom: 16,
      ),

      padding:
      const EdgeInsets.all(18),

      decoration:
      BoxDecoration(
        color: widget.bgColor,

        borderRadius:
        BorderRadius.circular(24),

        border: Border.all(
          color: widget.borderColor,
        ),
      ),

      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapCancel: _onTapCancel,
        onTapUp: _onTapUp,

        child: AnimatedScale(
          scale: _scale,

          duration:
          const Duration(
            milliseconds: 100,
          ),

          curve: Curves.easeOut,

          child: Row(
            mainAxisAlignment:
            MainAxisAlignment
                .spaceBetween,

            children: [
              Text(
                "Order #${widget.orderId}",

                style: TextStyle(
                  color:
                  widget.textColor,
                  fontSize: 14,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),

              Row(
                mainAxisSize:
                MainAxisSize.min,

                children: [
                  Icon(
                    Icons.copy,
                    size: 14,
                    color:
                    widget.mutedColor,
                  ),

                  const SizedBox(
                    width: 4,
                  ),

                  Text(
                    "Copy",
                    style: TextStyle(
                      color:
                      widget.mutedColor,
                      fontSize: 12,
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
}