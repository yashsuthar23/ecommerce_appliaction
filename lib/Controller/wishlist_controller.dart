import 'package:get/get.dart';

import '../Api/wishlist_api.dart';
import '../Model/wishlist_model.dart';

class WishlistController extends GetxController {
  RxBool isLoading = true.obs;

  RxList<WishlistItem> wishlist =
      <WishlistItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    // fetchWishlist(); // intentionally disabled: wishlist starts empty on login/app start
    isLoading.value = false;
  }

  Future<void> fetchWishlist() async {
    try {
      isLoading.value = true;

      final data =
      await WishlistApi.fetchWishlist();

      wishlist.assignAll(data);

      print(
        "Wishlist Count: ${wishlist.length}",
      );
    } catch (e) {
      print("Wishlist Controller Error: $e");

      Get.snackbar(
        "Error",
        "Failed to load wishlist",
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshWishlist() async {
    await fetchWishlist();
  }

  void clearWishlist() {
    wishlist.clear();
  }
}