import 'package:get/get.dart';
import '../Api/product_api.dart';
import '../Model/product_model.dart';

class ProductController extends GetxController {
  var isLoading = false.obs;

  Rx<ProductModel> productModel = ProductModel().obs;
  RxList<Data> productList = <Data>[].obs;

  /// Search Text
  RxString searchText = "".obs;
  RxInt selectedCategory = 0.obs;
  RxList<Data> filteredFlashProducts = <Data>[].obs;

  @override
  void onInit() {
    fetchProducts();
    super.onInit();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading(true);

      ProductModel response = await ProductApiService.fetchProducts();

      productModel.value = response;

      if (response.data != null) {
        productList.assignAll(response.data!);
          filterProducts();
      }
    } catch (e) {
      Get.snackbar('error'.tr, e.toString());
    } finally {
      isLoading(false);
    }
  }
  void filterProducts() {
    List<Data> products = List.from(productList);

    switch (selectedCategory.value) {
      case 0: // Trending
        products.sort((a, b) => (b.stock ?? 0).compareTo(a.stock ?? 0));
        break;

      case 1: // Best Seller
        products.sort((a, b) =>
            (b.discountPrice ?? 0).compareTo(a.discountPrice ?? 0));
        break;

      case 2: // New Arrivals
        products.sort((a, b) =>
            (b.createdAt ?? "").compareTo(a.createdAt ?? ""));
        break;

      case 3: // Top Rated
        products.sort((a, b) =>
            (b.previousPrice ?? 0).compareTo(a.previousPrice ?? 0));
        break;
    }

    if (searchText.value.isNotEmpty) {
      products = products.where((e) {
        return (e.name ?? "")
            .toLowerCase()
            .contains(searchText.value.toLowerCase());
      }).toList();
    }

    filteredFlashProducts.assignAll(products);
  }
  void searchFlashProducts(String value) {
    searchText.value = value;
    filterProducts();
  }
}