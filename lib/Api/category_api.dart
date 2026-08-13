import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/category_model.dart';

class CategoryApi {
  static const String baseUrl =
      "https://anniecabs.com/emartnew/api/v1/categories";

  static Future<CategoryModel?> getCategories() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        return CategoryModel.fromJson(jsonData);
      }
    } catch (e) {
      print("API Error: $e");
    }

    return null;
  }
}
