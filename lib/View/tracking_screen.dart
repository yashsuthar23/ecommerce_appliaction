import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Model/order_model.dart';

class TrackingScreen extends StatelessWidget {
  final Datum order;

  const TrackingScreen({super.key, required this.order});

  static const Color primaryCyan = Color(0xff00E0C7);
  static const Color darkBgTop = Color(0xff071B34);
  static const Color darkBgMid = Color(0xff0B4F4A);
  static const Color darkBgBottom = Color(0xff169B8F);

  /// ================= IMAGE URL =================
  String imageUrl(String? path) {
    if (path == null || path.isEmpty) return "";
    return path.replaceAll("/storage/images/products/", "/storage/images/");
  }

  Widget networkImage(String url, {double? height, double? width}) {
    if (url.isEmpty || !url.startsWith("http")) {
      return Container(
        height: height,
        width: width,
        color: Colors.white10,
        child: const Icon(Icons.broken_image, color: Colors.white54, size: 30),
      );
    }

    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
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
      errorBuilder: (_, error, __) {
        return Container(
          color: Colors.white10,
          child: const Icon(
            Icons.image_not_supported,
            color: Colors.white54,
            size: 30,
          ),
        );
      },
    );
  }

  /// ================= STATUS =================
  /// 0 = Ordered, 1 = Shipped, 2 = Out for Delivery, 3 = Delivered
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

  String _month(DateTime d) => const [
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

  String _weekday(DateTime d) =>
      const ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"][d.weekday - 1];

  String _fmtDay(DateTime d) => "${_weekday(d)}, ${d.day} ${_month(d)}";

  String _fmtDateTime(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final ampm = d.hour >= 12 ? "PM" : "AM";
    final min = d.minute.toString().padLeft(2, '0');
    return "${_fmtDay(d)} • $h:$min $ampm";
  }

  DateTime get _orderDate => order.createdAt ?? DateTime.now();

  DateTime get _estimatedDelivery => _orderDate.add(const Duration(days: 5));

  /// Rough timestamps for each step so the timeline feels real,
  /// spread out between order date and estimated delivery date.
  DateTime _stepTime(int stepIndex) {
    final totalDays = _estimatedDelivery.difference(_orderDate).inHours;
    final perStep = totalDays / 3; // 3 gaps across 4 steps
    return _orderDate.add(Duration(hours: (perStep * stepIndex).round()));
  }

  @override
  Widget build(BuildContext context) {
    final productEntries = order.cart?.items.entries.toList() ?? [];
    final step = currentStep();
    final cancelled = order.orderStatus?.toLowerCase() == "cancelled";
    final delivered = step >= 3 && !cancelled;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Track Order",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: "Copy Order ID",
            icon: const Icon(
              Icons.copy_outlined,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => _copyOrderId(context),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [darkBgTop, darkBgMid, darkBgBottom],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                /// ================= 1. ESTIMATED DELIVERY BANNER (Fade + Scale) =================
                _deliveryBanner(cancelled, delivered),

                /// ================= 3/4/5. HORIZONTAL PROGRESS TRACKER =================
                /// Cyan line fills left → right, each circle pops in as it's
                /// reached, and the current (latest-reached) step pulses.
                if (!cancelled) _horizontalTracker(step),

                /// ================= 9. ORDER ID ROW (scale feedback on tap) =================
                _CopyableOrderIdRow(
                  orderId: "${order.id}",
                  onCopy: () => _copyOrderId(context),
                ),

                /// ================= 8. PRODUCTS (fade + slide, staggered) =================
                if (productEntries.isNotEmpty)
                  glassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${productEntries.length} item${productEntries.length > 1 ? 's' : ''} in this shipment",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (int i = 0; i < productEntries.length; i++) ...[
                          _FadeSlideUp(
                            index: i,
                            child: _productRow(productEntries[i].value),
                          ),
                          if (i != productEntries.length - 1)
                            const Divider(color: Colors.white12, height: 22),
                        ],
                      ],
                    ),
                  ),

                /// ================= 6/7. TRACKING TIMELINE (sequential + check pop) =================
                if (!cancelled)
                  glassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Tracking Details",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        _FadeSlideUp(
                          index: 0,
                          baseDelay: const Duration(milliseconds: 140),
                          child: _buildTimeline(
                            "Order Placed",
                            "Your order has been confirmed",
                            _stepTime(0),
                            step >= 0,
                            lineCompleted: step > 0,
                            popDelay: const Duration(milliseconds: 0),
                          ),
                        ),
                        _FadeSlideUp(
                          index: 1,
                          baseDelay: const Duration(milliseconds: 140),
                          child: _buildTimeline(
                            "Shipped",
                            "Your item has left the warehouse",
                            _stepTime(1),
                            step >= 1,
                            lineCompleted: step > 1,
                            popDelay: const Duration(milliseconds: 140),
                          ),
                        ),
                        _FadeSlideUp(
                          index: 2,
                          baseDelay: const Duration(milliseconds: 140),
                          child: _buildTimeline(
                            "Out for Delivery",
                            "Courier is on the way to you",
                            _stepTime(2),
                            step >= 2,
                            lineCompleted: step > 2,
                            popDelay: const Duration(milliseconds: 280),
                          ),
                        ),
                        _FadeSlideUp(
                          index: 3,
                          baseDelay: const Duration(milliseconds: 140),
                          child: _buildTimeline(
                            "Delivered",
                            delivered
                                ? "Package delivered successfully"
                                : "Expected by ${_fmtDay(_estimatedDelivery)}",
                            _stepTime(3),
                            step >= 3,
                            lineCompleted: false,
                            isLast: true,
                            popDelay: const Duration(milliseconds: 420),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (cancelled)
                  glassCard(
                    child: Row(
                      children: const [
                        Icon(
                          Icons.cancel_outlined,
                          color: Colors.redAccent,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "This order was cancelled. If you were charged, refund will be processed as per policy.",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                /// ================= ADDRESS =================
                glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.location_on, color: primaryCyan, size: 18),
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
                        "${order.shippingInfo?.shipFirstName ?? ""} ${order.shippingInfo?.shipLastName ?? ""}"
                            .trim(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.shippingInfo?.shipAddress1 ?? "",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        "${order.shippingInfo?.shipCity ?? ""}, ${order.shippingInfo?.shipCountry ?? ""}",
                        style: const TextStyle(color: Colors.white70),
                      ),
                      if (order.shippingInfo?.shipPhone != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          "Phone: ${order.shippingInfo!.shipPhone!}",
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                /// ================= PAYMENT =================
                glassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.payment, color: primaryCyan, size: 18),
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Method :",
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            (order.paymentMethod ?? "N/A").toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Status :",
                            style: TextStyle(color: Colors.white70),
                          ),
                          Text(
                            order.paymentStatus ?? "Pending",
                            style: TextStyle(
                              color:
                              order.paymentStatus?.toLowerCase() == "paid"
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

                /// ================= HELP / SUPPORT STRIP =================
                if (!cancelled)
                  glassCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.headset_mic_outlined,
                          color: primaryCyan,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            "Need help with delivery?",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                        _GetHelpButton(
                          onGetHelp: () => _showGetHelpSheet(context),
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

  /// ================= WHATSAPP =================
  Future<void> _openWhatsApp(BuildContext context) async {
    final String phoneNumber = "919876543210";
    final String message = "Hi, I need help tracking my order #${order.id}";
    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}",
    );
    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("WhatsApp is not installed on this device."),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Could not open WhatsApp: $e")));
      }
    }
  }

  /// ================= CALL =================
  Future<void> _makePhoneCall(BuildContext context) async {
    final Uri launchUri = Uri(scheme: 'tel', path: '+919876543210');
    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Unable to make calls on this device."),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Could not start call: $e")));
      }
    }
  }

  /// ================= 10. GET HELP BOTTOM SHEET (fade + staggered slide) =================
  void _showGetHelpSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [darkBgMid, darkBgTop],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Text(
                "Need help with Order #${order.id}?",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Choose how you'd like to reach us.",
                style: TextStyle(color: Colors.white60, fontSize: 12.5),
              ),
              const SizedBox(height: 20),
              _FadeSlideUp(
                index: 0,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.local_shipping_outlined,
                  iconColor: Colors.orangeAccent,
                  title: "My package is delayed",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openWhatsApp(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _FadeSlideUp(
                index: 1,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.location_off_outlined,
                  iconColor: primaryCyan,
                  title: "Wrong address / change delivery details",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openWhatsApp(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _FadeSlideUp(
                index: 2,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.chat_bubble_outline,
                  iconColor: Colors.greenAccent,
                  title: "Chat with us on WhatsApp",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openWhatsApp(context);
                  },
                ),
              ),
              const SizedBox(height: 10),
              _FadeSlideUp(
                index: 3,
                baseDelay: const Duration(milliseconds: 80),
                child: _helpOptionTile(
                  icon: Icons.call_outlined,
                  iconColor: Colors.blueAccent,
                  title: "Call customer support",
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _makePhoneCall(context);
                  },
                ),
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
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white38, size: 18),
          ],
        ),
      ),
    );
  }

  void _copyOrderId(BuildContext context) {
    if (order.id == null) return;
    Clipboard.setData(ClipboardData(text: order.id.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Order ID #${order.id} copied!"),
        backgroundColor: const Color(0xff0B4F4A),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// ================= 1/2. ESTIMATED DELIVERY BANNER (Fade+Scale, pulsing truck) =================
  Widget _deliveryBanner(bool cancelled, bool delivered) {
    final label = cancelled
        ? "Order Cancelled"
        : delivered
        ? "Delivered"
        : "Arriving ${_fmtDay(_estimatedDelivery)}";

    // Only pulse the icon while the order is actively in transit —
    // a delivered or cancelled order should sit still.
    final bool shouldPulse = !cancelled && !delivered;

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
                color: statusColor().withOpacity(0.15),
                border: Border.all(color: statusColor(), width: 1.5),
              ),
              child: Center(child: icon),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                    order.orderStatus?.toUpperCase() ?? "PENDING",
                    style: const TextStyle(
                      color: Colors.white54,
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

  /// ================= 3/4/5. HORIZONTAL TRACKER (Amazon-style with truck) =================
  Widget _horizontalTracker(int step) {
    final steps = [
      {"label": "Ordered", "icon": Icons.receipt_long},
      {"label": "Shipped", "icon": Icons.inventory_2_outlined},
      {"label": "Out for\nDelivery", "icon": Icons.local_shipping},
      {"label": "Delivered", "icon": Icons.home_outlined},
    ];

    return glassCard(
      child: _AnimatedHorizontalTracker(steps: steps, activeIndex: step),
    );
  }

  /// ================= PRODUCT ROW =================
  Widget _productRow(dynamic item) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: networkImage(imageUrl(item.photo), height: 64, width: 64),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name ?? "Product",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Qty: ${item.qty ?? 1}",
                style: const TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
              const SizedBox(height: 4),
              Text(
                "₹${item.price ?? 0}",
                style: const TextStyle(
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

  Widget glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.07),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(.12)),
      ),
      child: child,
    );
  }

  /// ================= 6/7. TIMELINE ROW (with delayed check pop) =================
  Widget _buildTimeline(
      String title,
      String subtitle,
      DateTime time,
      bool stepCompleted, {
        required bool lineCompleted,
        bool isLast = false,
        Duration popDelay = Duration.zero,
      }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _TimelineDot(
              completed: stepCompleted,
              popDelay: popDelay,
            ),
            if (!isLast)
              Container(
                height: 52,
                width: 2.5,
                color: lineCompleted ? primaryCyan : Colors.white24,
              ),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2.0, bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: stepCompleted ? Colors.white : Colors.white54,
                    fontSize: 15,
                    fontWeight: stepCompleted
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: stepCompleted ? Colors.white60 : Colors.white38,
                    fontSize: 12,
                  ),
                ),
                if (stepCompleted) ...[
                  const SizedBox(height: 3),
                  Text(
                    _fmtDateTime(time),
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// ================= 1. FADE + SCALE ENTRANCE =================
/// Used for the estimated delivery banner — plays once on mount.
class _FadeScaleIn extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const _FadeScaleIn({
    required this.child,
    this.duration = const Duration(milliseconds: 480),
  });

  @override
  State<_FadeScaleIn> createState() => _FadeScaleInState();
}

class _FadeScaleInState extends State<_FadeScaleIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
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
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// ================= 2/5. PULSE WRAPPER =================
/// Continuously, gently scales its child up and down — used on the
/// truck icon while in transit and on the current tracker step.
class _PulseIcon extends StatefulWidget {
  final Widget child;
  const _PulseIcon({required this.child});

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 1.0, end: 1.14).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// ================= 8/10. FADE + SLIDE UP ENTRANCE (staggered) =================
/// Used for product rows, timeline rows, and the "Get help" sheet options —
/// each item fades and slides up into place with a delay based on index.
class _FadeSlideUp extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration baseDelay;

  const _FadeSlideUp({
    required this.child,
    this.index = 0,
    this.baseDelay = const Duration(milliseconds: 70),
  });

  @override
  State<_FadeSlideUp> createState() => _FadeSlideUpState();
}

class _FadeSlideUpState extends State<_FadeSlideUp>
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
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    final delayMs =
    (widget.index * widget.baseDelay.inMilliseconds).clamp(0, 900);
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

/// ================= 3/4/5. ANIMATED HORIZONTAL TRACKER =================
/// Fills the connecting line left → right and pops each circle in as the
/// progress reaches it, one step after another. The latest-reached step
/// pulses to draw the eye to "where things are right now".
class _AnimatedHorizontalTracker extends StatefulWidget {
  final List<Map<String, dynamic>> steps;
  final int activeIndex;

  const _AnimatedHorizontalTracker({
    required this.steps,
    required this.activeIndex,
  });

  @override
  State<_AnimatedHorizontalTracker> createState() =>
      _AnimatedHorizontalTrackerState();
}

class _AnimatedHorizontalTrackerState
    extends State<_AnimatedHorizontalTracker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500 + widget.activeIndex * 300),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.steps.length;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_controller.value);
        // Progress in "step units" — 1.6 means step 1 is fully reached and
        // step 2 is 60% of the way to being reached.
        final filled = t * widget.activeIndex;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(total, (i) {
            final isLast = i == total - 1;
            final canReach = i <= widget.activeIndex;
            final circleT = canReach ? (filled - i + 1).clamp(0.0, 1.0) : 0.0;
            final barT =
            (i < widget.activeIndex) ? (filled - i).clamp(0.0, 1.0) : 0.0;
            final reached = canReach && circleT > 0.55;

            Widget circle = Transform.scale(
              // easeOutBack-ish pop by overshooting slightly past 1.0
              scale: canReach ? (0.5 + 0.5 * Curves.easeOutBack.transform(circleT)) : 1.0,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: reached
                      ? TrackingScreen.primaryCyan
                      : Colors.white12,
                  border: reached ? null : Border.all(color: Colors.white24),
                ),
                child: Icon(
                  widget.steps[i]["icon"] as IconData,
                  size: 15,
                  color: reached
                      ? const Color(0xff071B34)
                      : Colors.white38,
                ),
              ),
            );

            // Pulse only the current (latest reached) step.
            if (i == widget.activeIndex && reached) {
              circle = _PulseIcon(child: circle);
            }

            return Expanded(
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      circle,
                      if (!isLast)
                        Expanded(
                          child: Container(
                            height: 3,
                            color: Color.lerp(
                              Colors.white12,
                              TrackingScreen.primaryCyan,
                              barT,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 28,
                    child: Text(
                      widget.steps[i]["label"] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.2,
                        fontWeight:
                        reached ? FontWeight.w700 : FontWeight.w400,
                        color: reached ? Colors.white : Colors.white38,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

/// ================= 7. TIMELINE CHECK DOT (scale + check pop) =================
/// The small circle to the left of each timeline row. When the step is
/// completed, it pops in with a scale+check animation after `popDelay` so
/// the whole timeline reveals sequentially (Order Placed → ... → Delivered).
class _TimelineDot extends StatefulWidget {
  final bool completed;
  final Duration popDelay;

  const _TimelineDot({required this.completed, required this.popDelay});

  @override
  State<_TimelineDot> createState() => _TimelineDotState();
}

class _TimelineDotState extends State<_TimelineDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);

    if (widget.completed) {
      Future.delayed(widget.popDelay, () {
        if (mounted) _controller.forward();
      });
    } else {
      _controller.value = 1.0; // static, no pop needed for pending steps
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.completed) {
      return const CircleAvatar(
        radius: 12,
        backgroundColor: Colors.white24,
      );
    }

    return ScaleTransition(
      scale: Tween<double>(begin: 0.4, end: 1.0).animate(_scale),
      child: const CircleAvatar(
        radius: 12,
        backgroundColor: TrackingScreen.primaryCyan,
        child: Icon(Icons.check, size: 14, color: Color(0xff071B34)),
      ),
    );
  }
}

/// ================= GET HELP BUTTON =================
/// "Get Help" -> "Connecting..." -> "✓ Support Opened" -> back to idle,
/// invoking `onGetHelp` (opens the help bottom sheet) partway through the
/// cycle. Disabled mid-cycle so it can't be double-tapped.
enum _GetHelpState { idle, connecting, opened }

class _GetHelpButton extends StatefulWidget {
  final VoidCallback onGetHelp;
  const _GetHelpButton({required this.onGetHelp});

  @override
  State<_GetHelpButton> createState() => _GetHelpButtonState();
}

class _GetHelpButtonState extends State<_GetHelpButton> {
  _GetHelpState _state = _GetHelpState.idle;

  Future<void> _handleTap() async {
    if (_state != _GetHelpState.idle) return;

    setState(() => _state = _GetHelpState.connecting);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    widget.onGetHelp();

    setState(() => _state = _GetHelpState.opened);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    setState(() => _state = _GetHelpState.idle);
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
  Widget build(BuildContext context) {
    final isBusy = _state != _GetHelpState.idle;
    final isOpened = _state == _GetHelpState.opened;

    return TextButton(
      onPressed: isBusy ? null : _handleTap,
      style: TextButton.styleFrom(
        foregroundColor:
        isOpened ? Colors.greenAccent : TrackingScreen.primaryCyan,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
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
          style: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }
}

/// ================= 9. COPYABLE ORDER ID ROW (scale feedback + snackbar) =================
/// Briefly scales down on tap for tactile feedback, then triggers `onCopy`
/// (which copies the ID and shows the snackbar).
class _CopyableOrderIdRow extends StatefulWidget {
  final String orderId;
  final VoidCallback onCopy;

  const _CopyableOrderIdRow({required this.orderId, required this.onCopy});

  @override
  State<_CopyableOrderIdRow> createState() => _CopyableOrderIdRowState();
}

class _CopyableOrderIdRowState extends State<_CopyableOrderIdRow> {
  double _scale = 1.0;

  void _onTapDown(TapDownDetails _) => setState(() => _scale = 0.97);

  void _onTapCancel() => setState(() => _scale = 1.0);

  void _onTapUp(TapUpDetails _) {
    setState(() => _scale = 1.0);
    widget.onCopy();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.07),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(.12)),
      ),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapCancel: _onTapCancel,
        onTapUp: _onTapUp,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Order ID: ${widget.orderId}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.copy, size: 14, color: Colors.white60),
                  SizedBox(width: 4),
                  Text(
                    "Copy",
                    style: TextStyle(color: Colors.white60, fontSize: 12),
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