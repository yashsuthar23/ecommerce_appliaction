import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Controller/login_controller.dart';
import '../Model/wishlist_model.dart';

class WishlistApi {
  static const String url =
      "https://anniecabs.com/emartnew/api/v1/wishlist";

  static Future<List<WishlistItem>> fetchWishlist() async {
    try {
      final token = await LoginController.getToken();

      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("Wishlist Status Code: ${response.statusCode}");
      print("Wishlist Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        final wishlistModel =
        WishlistModel.fromJson(jsonData);

        print(
          "Wishlist Loaded: ${wishlistModel.data.length} items",
        );

        return wishlistModel.data;
      }

      return [];
    } catch (e) {
      print("Wishlist API Error: $e");
      return [];
    }
  }
}