import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Model/product_detail_model.dart';

class ProductDetailApi {
  static Future<ProductDetailModel?> getProductDetail(int productId) async {
    try {
      final response = await http.get(
        Uri.parse('https://anniecabs.com/emartnew/api/v1/products/$productId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);


        if (data['status'] == false) {
          print("⚠️ API Warning: ${data['message']}");
          return null;
        }

        return ProductDetailModel.fromJson(data);
      }
    } catch (e) {
      print("Product Detail Error: $e");
    }
    return null;
  }
}
