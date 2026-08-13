import 'dart:convert';
import 'package:http/http.dart' as http;

import '../Model/search_model.dart';

class SearchApiService {
  static const String baseUrl =
      "https://anniecabs.com/emartnew/api/v1";

  Future<List<SearchProduct>> searchProducts(String keyword) async {
    final url = Uri.parse(
      "$baseUrl/search?keyword=${Uri.encodeQueryComponent(keyword)}",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);

      final model = ProductSearchModel.fromJson(jsonData);

      return model.data;
    } else {
      throw Exception(
        "Failed to load products (${response.statusCode})",
      );
    }
  }
}