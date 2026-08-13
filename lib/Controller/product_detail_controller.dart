import 'package:get/get.dart';
import '../Api/product_detail_api.dart';
import '../Model/product_detail_model.dart';
import '../View/emi_options_sheet.dart'; // adjust path if EmiOptionsSheet lives elsewhere

class ProductDetailController extends GetxController {
  final RxBool isLoading = false.obs;

  final Rx<ProductDetailModel?> productDetail = Rx<ProductDetailModel?>(null);

  /// Stores the EMI plan the user confirmed in EmiOptionsSheet, so the
  /// payment/checkout screen can read it and actually apply it. Null
  /// means no EMI plan is currently selected (e.g. paying full amount).
  final Rx<EmiSelection?> selectedEmi = Rx<EmiSelection?>(null);

  Future<void> fetchProductDetail(int productId) async {
    print("🔍 Fetching product detail for ID: $productId");

    try {
      isLoading.value = true;
      productDetail.value = null;

      final response = await ProductDetailApi.getProductDetail(productId);

      print("📡 API Response: ${response != null ? 'SUCCESS' : 'NULL'}");

      if (response != null) {
        productDetail.value = response;
        print("✅ Product loaded successfully: ${response.data.product.name}");
      } else {
        Get.snackbar(
          "Error",
          "Failed to load product details",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e, stack) {
      print("❌ Product Detail Error: $e");
      print("Stack: $stack");
      Get.snackbar(
        "Error",
        "Something went wrong: $e",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void setEmiSelection(EmiSelection? selection) {
    selectedEmi.value = selection;
  }

  void reset() {
    productDetail.value = null;
    isLoading.value = false;
    selectedEmi.value = null;
  }
}