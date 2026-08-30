import 'package:get/get.dart';

import '../Api/search_api.dart';
import '../Model/search_model.dart';

class SearchController extends GetxController {
  final SearchApiService apiService = SearchApiService();

  RxList<SearchProduct> searchList = <SearchProduct>[].obs;
  RxBool isLoading = false.obs;

  /// Search products by text keyword
  Future<void> searchProduct(String keyword) async {
    if (keyword.trim().length < 2) {
      searchList.clear();
      return;
    }

    try {
      isLoading.value = true;

      final products = await apiService.searchProducts(keyword);

      searchList.assignAll(products);
    } catch (e) {
      Get.snackbar('error'.tr, e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}