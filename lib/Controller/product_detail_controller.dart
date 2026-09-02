import 'package:get/get.dart';
import '../Api/product_detail_api.dart';
import '../Model/product_detail_model.dart';
import 'local_review_store.dart';
import 'profile_controller.dart';
import '../View/emi_options_sheet.dart'; // adjust path if EmiOptionsSheet lives elsewhere

class ReviewSubmitResult {
  final bool success;
  final String message;

  ReviewSubmitResult({required this.success, required this.message});
}

class ProductDetailController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isSubmittingReview = false.obs;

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
        await _mergeLocalReviews(productId);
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

  /// Inserts any on-device-only reviews (see [LocalReviewStore]) at the
  /// front of the freshly-fetched review list so they appear alongside
  /// the server's reviews without needing a backend endpoint.
  Future<void> _mergeLocalReviews(int productId) async {
    final local = await LocalReviewStore.getReviews(productId);
    if (local.isEmpty || productDetail.value == null) return;

    productDetail.value!.data.reviews.insertAll(0, local);
    productDetail.refresh();
  }

  int _currentUserId() {
    if (Get.isRegistered<ProfileController>()) {
      return Get.find<ProfileController>().user.value?.id ?? 0;
    }
    return 0;
  }

  /// Saves a review locally (no backend endpoint exists for this yet — see
  /// [LocalReviewStore]) and merges it into the currently displayed list
  /// so it shows up immediately. Only visible on this device.
  Future<ReviewSubmitResult> submitReview({
    required int productId,
    required int rating,
    required String subject,
    required String review,
  }) async {
    isSubmittingReview.value = true;
    try {
      final newReview = await LocalReviewStore.addReview(
        productId,
        userId: _currentUserId(),
        rating: rating,
        subject: subject,
        review: review,
      );

      if (productDetail.value != null) {
        productDetail.value!.data.reviews.insert(0, newReview);
        productDetail.refresh();
      }

      return ReviewSubmitResult(success: true, message: "Review saved on this device");
    } catch (e) {
      print("❌ Local Review Save Error: $e");
      return ReviewSubmitResult(success: false, message: "Could not save your review");
    } finally {
      isSubmittingReview.value = false;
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
