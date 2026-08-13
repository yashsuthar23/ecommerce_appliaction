import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Model/product_model.dart';

class ProductApiService {
  static const String baseUrl =
      'https://anniecabs.com/emartnew/api/v1/products';

  static Future<ProductModel> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        return ProductModel.fromJson(jsonData);
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
