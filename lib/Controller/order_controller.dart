import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../Api/order_api.dart';
import '../Model/order_model.dart' hide CartItem;
import '../Model/cart_model.dart';
import 'notification_controller.dart';

class OrderController extends GetxController {
  final OrderApi api = OrderApi();

  final Rxn<OrderModel> myOrders = Rxn<OrderModel>();
  final isLoadingOrders = false.obs;
  final isCancelling = false.obs;
  final RxnString errorMessage = RxnString();

  List<Datum> get myOrderList => myOrders.value?.data ?? [];

  /// Same per-user sequential order-number mapping as OrderScreen's
  /// `_buildOrderNumberMap()` (oldest = #1), keyed by real `order.id`.
  /// Kept here too so every notification references the same "#N" the
  /// user sees on screen instead of the raw backend id.
  Map<int, int> _buildOrderNumberMap() {
    final sorted = List<Datum>.from(myOrderList)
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

  int _displayNumberFor(int orderId) {
    return _buildOrderNumberMap()[orderId] ?? orderId;
  }

  @override
  void onInit() {
    super.onInit();
    loadMyOrders();
  }

  Future<void> loadMyOrders() async {
    try {
      isLoadingOrders.value = true;
      errorMessage.value = null;
      final result = await api.fetchMyOrders();
      myOrders.value = result;
    } catch (e) {
      _handleError("Failed to load orders", e);
    } finally {
      isLoadingOrders.value = false;
    }
  }

  Future<Map<String, dynamic>?> createOrder({
    required List<CartItem> cartItems,
    required dynamic address,
    required String paymentMethod,
    required double totalAmount,
    required int shippingId,
    required int stateId,
    String? paymentReference,
    double discount = 0,
  }) async {
    try {
      isLoadingOrders.value = true;
      errorMessage.value = null;

      final result = await api.createOrder(
        cartItems: cartItems,
        address: address,
        paymentMethod: paymentMethod,
        totalAmount: totalAmount,
        shippingId: shippingId,
        stateId: stateId,
        paymentReference: paymentReference,
        discount: discount,
      );

      if (result != null) {
        await loadMyOrders();

        final rawOrderId = result["order_id"];
        final orderId = rawOrderId is int
            ? rawOrderId
            : int.tryParse(rawOrderId.toString()) ?? 0;
        final displayNumber = _displayNumberFor(orderId); // 🆕

        final paymentStatus = (result["payment_status"] ?? "pending")
            .toString()
            .toLowerCase();

        if (paymentStatus == "paid" || paymentStatus == "success") {
          Get.find<NotificationController>().addNotification(
            title: "Payment Successful",
            subtitle: "Payment received for order #$displayNumber. "
                "Your order has been placed.",
            iconKey: "payment",
            orderNumber: displayNumber, // 🆕
          );
        } else {
          Get.find<NotificationController>().addNotification(
            title: "Order Placed",
            subtitle: "Your order #$displayNumber has been placed successfully.",
            iconKey: "order_confirmed",
            orderNumber: displayNumber, // 🆕
          );
        }

        return result;
      }
      errorMessage.value = "Order could not be placed. Please try again.";
      return null;
    } catch (e) {
      _handleError("Create order failed", e);
      return null;
    } finally {
      isLoadingOrders.value = false;
    }
  }

  Future<String> checkPaymentStatus(int orderId) async {
    try {
      return await api.checkPaymentStatus(orderId);
    } catch (e) {
      _handleError("Could not check payment status", e);
      return "unknown";
    }
  }

  Future<bool> cancelOrder(int orderId) async {
    try {
      isCancelling.value = true;
      errorMessage.value = null;

      final success = await api.cancelOrder(orderId);
      if (success) {
        await loadMyOrders();

        final displayNumber = _displayNumberFor(orderId); // 🆕

        Get.find<NotificationController>().addNotification(
          title: "Order Cancelled",
          subtitle: "Your order #$displayNumber has been cancelled.",
          iconKey: "order_cancelled",
          orderNumber: displayNumber, // 🆕
        );

        return true;
      }
      errorMessage.value = "Could not cancel order. Check order status.";
      return false;
    } catch (e) {
      _handleError("Cancel failed", e);
      return false;
    } finally {
      isCancelling.value = false;
    }
  }

  Future<bool> reorder({required int orderId}) async {
    try {
      isLoadingOrders.value = true;
      errorMessage.value = null;

      final success = await api.reorder(orderId: orderId);
      if (success) {
        await loadMyOrders();

        final displayNumber = _displayNumberFor(orderId); // 🆕

        Get.find<NotificationController>().addNotification(
          title: "Order Placed",
          subtitle: "Order #$displayNumber has been placed again successfully.",
          iconKey: "order_confirmed",
          orderNumber: displayNumber, // 🆕
        );

        return true;
      }
      errorMessage.value = "Reorder failed. Please try again.";
      return false;
    } catch (e) {
      _handleError("Reorder failed", e);
      return false;
    } finally {
      isLoadingOrders.value = false;
    }
  }

  void _handleError(String prefix, dynamic error) {
    if (error is DioException && error.response?.data != null) {
      final serverMessage =
          error.response?.data['message'] ?? error.response?.data['error'];
      errorMessage.value = serverMessage != null
          ? "$serverMessage"
          : "$prefix: ${error.message}";
    } else {
      errorMessage.value = "$prefix: ${error.toString()}";
    }
  }

  void clearError() => errorMessage.value = null;
}