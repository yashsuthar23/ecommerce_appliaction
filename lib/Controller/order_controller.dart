import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../Api/order_api.dart';
import '../Model/order_model.dart' hide CartItem;
import '../Model/cart_model.dart';
import 'wallet_controller.dart';

class OrderController extends GetxController {
  final OrderApi api = OrderApi();

  final Rxn<OrderModel> myOrders = Rxn<OrderModel>();
  final isLoadingOrders = false.obs;
  final isCancelling = false.obs;
  final RxnString errorMessage = RxnString();

  List<Datum> get myOrderList => myOrders.value?.data ?? [];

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

  /// Creates the order. Returns a map like {"order_id": ..., "payment_status": ...}
  /// on success, or null on failure. Callers must check "payment_status" rather
  /// than assuming a non-null result means payment was verified.
  Future<Map<String, dynamic>?> createOrder({
    required List<CartItem> cartItems,
    required dynamic address,
    required String paymentMethod,
    required double totalAmount,
    required int shippingId,
    required int stateId,
    String? paymentReference,
    // Total discount (regular + bulk) applied at checkout, passed through
    // to OrderApi so the placed order actually reflects what the user
    // saw on the Payment Screen.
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

        // 🆕 DEMO ONLY — credit a local wallet reward for this order.
        // The backend has no order -> wallet-credit feature yet, so this
        // is a per-device stand-in (see WalletController.creditLocalReward
        // for details and how to remove this once a real backend credit
        // exists).
        if (Get.isRegistered<WalletController>()) {
          await Get.find<WalletController>().creditLocalReward(totalAmount);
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

  /// Asks the backend for the true payment status of an order.
  /// Delegates entirely to OrderApi — no networking logic here.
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