import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/related_product_model.dart';

class RelatedProductApi {
  static Future<List<RelatedProduct>> getRelatedProducts(int productId) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://anniecabs.com/emartnew/api/v1/products/$productId/related',
        ),
      );

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        RelatedProductModel model = RelatedProductModel.fromJson(jsonData);

        return model.data;
      } else {
        return [];
      }
    } catch (e) {
      print("Related Product Error: $e");
      return [];
    }
  }
}
