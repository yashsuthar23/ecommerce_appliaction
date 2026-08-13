import 'package:dio/dio.dart';
import '../Controller/login_controller.dart';
import '../Model/order_model.dart' hide CartItem;
import '../Model/cart_model.dart';
import 'package:flutter/foundation.dart';


class OrderApi {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://anniecabs.com/emartnew/api/v1",
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<String> _getToken() async {
    return await LoginController.getToken() ?? "";
  }

  Options _authHeaders(String token) {
    return Options(
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
        "Content-Type": "application/json",
      },
    );
  }

  Future<OrderModel> fetchMyOrders() async {
    try {
      final token = await _getToken();
      final response = await dio.get("/orders", options: _authHeaders(token));
      return OrderModel.fromJson(response.data);
    } on DioException catch (e) {
      print("❌ FETCH ORDERS ERROR: ${e.message}");
      rethrow;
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
    // Total discount (regular + bulk) applied at checkout. Sent through so
    // the order actually persists what the user saw on the Payment Screen —
    // previously this was never included in the request body, so the
    // backend had no way of knowing a discount was applied.
    double discount = 0,
  }) async {
    try {
      final token = await _getToken();

      final cartMap = <String, dynamic>{};

      for (final item in cartItems) {
        final optionsId = <int>[];
        final names = <String>[];
        final optionNames = <String>[];
        final optionPrices = <int>[];

        for (final attr in item.attributes) {
          for (final opt in attr.options) {
            optionsId.add(opt.id);
            names.add(attr.name);
            optionNames.add(opt.name);
            optionPrices.add(opt.price.toInt());
          }
        }

        cartMap[item.itemId.toString()] = {
          "options_id": optionsId,
          "attribute": {
            "names": names,
            "option_name": optionNames,
            "option_price": optionPrices,
          },
          "attribute_price": optionPrices.fold<int>(0, (a, b) => a + b),
          "name": item.name,
          "slug": item.slug,
          "qty": item.qty,
          "price": item.discountPrice,
          "main_price": item.previousPrice,
          "photo": item.photo,
          "item_type": "normal",
          "item_l_n": null,
          "item_l_k": null,
        };
      }

      final body = {
        "cart": cartMap,
        "address": address,
        "billing": address,
        "shipping": address,

        "payment_method": paymentMethod,

        // ADD THIS
        "payment_status": paymentMethod == "cod" ? "Unpaid" : "Paid",

        "payment_reference": paymentReference,

        "total_amount": totalAmount,
        "shipping_id": shippingId,
        "state_id": stateId,
        "discount": discount,
      };

      debugPrint('ORDER CREATE BODY: $body');   // ← આ line ઉમેરો

      final response = await dio.post(
        "/order/create",
        data: body,
        options: _authHeaders(token),
      );

      debugPrint('ORDER CREATE RESPONSE: ${response.data}');   // ← આ line ઉમેરો

      final data = response.data;
      final ok =
          data['status'] == true ||
              data['status'] == 1 ||
              response.statusCode == 200;
      if (!ok) return null;

      return {
        "order_id": data['order_id'] ?? data['id'],
        "payment_status": data['payment_status'] ?? "pending",
      };
    } on DioException catch (e) {
      print("❌ CREATE ORDER ERROR: ${e.message}");
      print("❌ CREATE ORDER RESPONSE BODY: ${e.response?.data}");
      rethrow;
    }
  }

  Future<String> checkPaymentStatus(int orderId) async {
    try {
      final token = await _getToken();
      final response = await dio.get(
        "/order/$orderId/payment-status",
        options: _authHeaders(token),
      );
      return response.data['payment_status'] ?? "pending";
    } on DioException catch (e) {
      print("❌ CHECK PAYMENT STATUS ERROR: ${e.message}");
      rethrow;
    }
  }

  Future<bool> cancelOrder(int orderId) async {
    try {
      final token = await _getToken();

      final response = await dio.post(
        "/order/$orderId/cancel",
        data: {},
        options: _authHeaders(token),
      );

      print("CANCEL STATUS CODE: ${response.statusCode}");
      print("CANCEL RESPONSE DATA: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final status = response.data['status'];
        return status == true || status == 1 || status == 'success';
      }

      return false;
    } on DioException catch (e) {
      print("❌ CANCEL ORDER API ERROR: ${e.message}");
      rethrow;
    }
  }

  Future<bool> reorder({required int orderId}) async {
    try {
      final token = await _getToken();
      final response = await dio.post(
        "/order/$orderId/reorder",
        options: _authHeaders(token),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      print("❌ REORDER ERROR: ${e.message}");
      rethrow;
    }
  }
}