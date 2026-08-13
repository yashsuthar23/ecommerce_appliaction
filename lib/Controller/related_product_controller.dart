import 'package:get/get.dart';
import '../api/related_product_api.dart';
import '../model/related_product_model.dart';

class RelatedProductController extends GetxController {
  RxBool isLoading = false.obs;

  RxList<RelatedProduct> relatedProducts = <RelatedProduct>[].obs;

  Future<void> fetchRelatedProducts(int productId) async {
    try {
      isLoading.value = true;

      final data = await RelatedProductApi.getRelatedProducts(productId);

      relatedProducts.assignAll(data);
    } catch (e) {
      print("Controller Error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
