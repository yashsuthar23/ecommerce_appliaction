import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../Model/product_model.dart';

class FeaturedController extends GetxController {
  var productList = <Data>[].obs;
  var isLoading = true.obs;

  final String url = "https://anniecabs.com/emartnew/api/v1/home/featured";

  @override
  void onInit() {
    super.onInit();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      isLoading.value = true;
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == true) {
          final List<dynamic> data = jsonResponse['data'];
          productList.value = data.map((e) => Data.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'could_not_load_products'.trParams({'error': '$e'}));
    } finally {
      isLoading.value = false;
    }
  }
}