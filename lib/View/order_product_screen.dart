
import 'package:emart/View/product_details_screen.dart';
import 'package:emart/View/tracking_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Model/order_model.dart';

class OrderProductScreen extends StatelessWidget {
  final Datum order;
  final CartItem cartItem;

  static const Color primary = Color(0xFF004B40);
  static const Color bgColor = Color(0xffE6D9C3);
  static const Color accent = Color(0xFFFF9800);

  const OrderProductScreen({
    super.key,
    required this.order,
    required this.cartItem,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            elevation: 0,
            backgroundColor: primary,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              "Order Product",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: primary,
                child: Center(
                  child: Hero(
                    tag: "product_${cartItem.itemLN ?? cartItem.name ?? 'default'}",
                    child: Image.network(
                      cartItem.photo ?? "",
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_not_supported,
                        size: 100,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cartItem.name ?? "Product",
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              "₹${(cartItem.price ?? 0).toStringAsFixed(0)}",
                              style: const TextStyle(
                                color: primary,
                                fontWeight: FontWeight.bold,
                                fontSize: 28,
                              ),
                            ),
                            const Spacer(),
                            _statusChip(order.orderStatus),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _miniCard(Icons.inventory_2_outlined, "Quantity", "${cartItem.qty ?? 1}"),
                            const SizedBox(width: 12),
                            _miniCard(Icons.confirmation_number_outlined, "Order ID", "#${order.id}"),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// Order Information
                  _section(
                    title: "Order Information",
                    child: Column(
                      children: [
                        _row("Order ID", "#${order.id}"),
                        _row("Status", order.orderStatus ?? "Pending"),
                        _row("Quantity", "${cartItem.qty ?? 1}"),
                        _row("Price", "₹${cartItem.price?.toStringAsFixed(0) ?? '0'}"),
                        _row("Payment", order.paymentMethod ?? "N/A"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// Delivery Address
                  _section(
                    title: "Delivery Address",
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${order.shippingInfo?.shipFirstName ?? ''} ${order.shippingInfo?.shipLastName ?? ''}"
                              .trim(),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        Text(order.shippingInfo?.shipAddress1 ?? "No address available"),
                        const SizedBox(height: 4),
                        Text(
                          "${order.shippingInfo?.shipCity ?? ''}, ${order.shippingInfo?.shipCountry ?? ''}"
                              .trim(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  ///Product Description
                  _section(
                    title: "Product Description",
                    child: Text(
                      cartItem.name ?? "No description available.",
                      style: const TextStyle(height: 1.6, color: Colors.black87),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primary,
                    side: const BorderSide(color: primary),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _buyAgain(),
                  child: const Text("Buy Again", style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => Get.to(() => TrackingScreen(order: order)),
                  child: const Text("Track Order", style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

///Buy Again
  void _buyAgain() {
    int productId = 0;
    if (cartItem.itemLN != null && cartItem.itemLN! > 0) {
      productId = cartItem.itemLN!;
    } else if (cartItem.optionsId.isNotEmpty) {
      productId = cartItem.optionsId.first;
    }

    if (productId == 0) {
      Get.snackbar("Error", "Product information not available", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    Get.to(() => ProductDetailsScreen(productId: productId));
  }

  /// Helper Widgets
  static Widget _section({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: primary)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  static Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(title, style: TextStyle(color: primary.withOpacity(0.7)))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  static Widget _miniCard(IconData icon, String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Icon(icon, color: primary),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }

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
        (status ?? "Pending").toUpperCase(),
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }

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
        return accent;
    }
  }
}