import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Controller/login_controller.dart';
import '../Model/cart_model.dart';

class CartApi {
  static const String url =
      "https://anniecabs.com/emartnew/api/v1/cart";

  static Future<CartModel?> fetchCart() async {
    try {
      final token = await LoginController.getToken();

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        return CartModel.fromJson(
          jsonDecode(response.body),
        );
      }
    } catch (e) {
      print("Cart API Error: $e");
    }

    return null;
  }
  static Future<bool> addToCart({
    required int itemId,
    required int qty,
    required String size,
    required String color,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("https://anniecabs.com/emartnew/api/v1/cart/add"),
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "item_id": itemId,
          "qty": qty,
          "size": size,
          "color": color,
        }),
      );

      print(response.body);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["status"] == true;
      }
    } catch (e) {
      print("Add Cart Error: $e");
    }

    return false;
  }
}