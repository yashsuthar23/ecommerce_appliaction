import 'package:get/get.dart';
import '../Api/cart_api.dart';
import '../Model/cart_model.dart';

class CartController extends GetxController {
  RxBool isLoading = false.obs;
  RxList<CartItem> cartItems = <CartItem>[].obs;
  RxInt totalCount = 0.obs;

  RxDouble discountAmount = 0.0.obs;
  RxString appliedCouponCode = "".obs;

  // Whether a "free shipping" coupon (e.g. FREESHIP) is currently active.
  // Cart screen used to track this only in local widget state, so
  // `shipping`/`total` below never reflected it — meaning Razorpay was
  // charged the full ₹5 shipping even when free shipping was applied.
  RxBool freeShippingApplied = false.obs;

  @override
  void onInit() {
    super.onInit();
    // fetchCart(); // intentionally disabled: cart starts empty on login/app start
  }

  Future<void> fetchCart() async {
    try {
      isLoading.value = true;
      final CartModel? response = await CartApi.fetchCart();

      if (response != null) {
        cartItems.assignAll(response.data);
        totalCount.value = response.count;
        resetCoupon();
      }
    } catch (e) {
      print("Cart Error: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void applyCoupon(String code, double discountValue) {
    appliedCouponCode.value = code;
    discountAmount.value = discountValue;
    cartItems.refresh();
  }

  void resetCoupon() {
    appliedCouponCode.value = "";
    discountAmount.value = 0.0;
    cartItems.refresh();
  }

  // Called by the Cart screen when a shipping-type coupon
  // (e.g. FREESHIP) is applied or removed.
  void setFreeShipping(bool value) {
    freeShippingApplied.value = value;
  }

  void addToCart(CartItem item) {
    final index = cartItems.indexWhere((e) => e.itemId == item.itemId);

    if (index != -1) {
      final old = cartItems[index];
      cartItems[index] = CartItem(
        cartId: old.cartId,
        qty: old.qty + 1,
        itemId: old.itemId,
        name: old.name,
        slug: old.slug,
        photo: old.photo,
        discountPrice: old.discountPrice,
        previousPrice: old.previousPrice,
        attributes: old.attributes,
      );
    } else {
      cartItems.add(item);
    }

    totalCount.value = cartItems.fold(0, (sum, item) => sum + item.qty);
    resetCoupon();
    cartItems.refresh();
  }

  Future<bool> addProduct({
    required int itemId,
    required int qty,
    required String size,
    required String color,
  }) async {
    try {
      isLoading.value = true;

      bool success = await CartApi.addToCart(
        itemId: itemId,
        qty: qty,
        size: size,
        color: color,
      );

      // fetchCart() intentionally removed here — we don't want a server
      // round-trip to overwrite/repopulate the local cart after adding.
      return success;
    } finally {
      isLoading.value = false;
    }
  }

  void increaseQty(int index) {
    final item = cartItems[index];
    cartItems[index] = CartItem(
      cartId: item.cartId,
      qty: item.qty + 1,
      itemId: item.itemId,
      name: item.name,
      slug: item.slug,
      photo: item.photo,
      discountPrice: item.discountPrice,
      previousPrice: item.previousPrice,
      attributes: item.attributes,
    );

    totalCount.value = cartItems.fold(0, (sum, item) => sum + item.qty);
    cartItems.refresh();
  }

  void decreaseQty(int index) {
    final item = cartItems[index];
    if (item.qty <= 1) return;

    cartItems[index] = CartItem(
      cartId: item.cartId,
      qty: item.qty - 1,
      itemId: item.itemId,
      name: item.name,
      slug: item.slug,
      photo: item.photo,
      discountPrice: item.discountPrice,
      previousPrice: item.previousPrice,
      attributes: item.attributes,
    );
    totalCount.value = cartItems.fold(0, (sum, item) => sum + item.qty);
    cartItems.refresh();
  }

  // Matches by itemId instead of object identity — increaseQty/decreaseQty/
  // addToCart all replace the CartItem instance at an index, so a stale
  // object reference (e.g. captured before a qty change happened mid
  // remove-animation) would silently fail to find the item and remove
  // nothing. itemId is stable across those replacements.
  void removeCartItem(CartItem itemToRemove) {
    final index = cartItems.indexWhere(
          (item) => item.itemId == itemToRemove.itemId,
    );

    if (index != -1) {
      cartItems.removeAt(index);
    }

    totalCount.value = cartItems.fold(
      0,
          (sum, item) => sum + item.qty,
    );

    if (cartItems.isEmpty) {
      resetCoupon();
    }

    cartItems.refresh();
  }

  void clearCart() {
    cartItems.clear();
    totalCount.value = 0;
    resetCoupon();
  }

  double get subtotal {
    double total = 0;
    for (final item in cartItems) {
      total += item.discountPrice * item.qty;
    }
    return total;
  }

  double get shipping {
    if (cartItems.isEmpty) return 0;
    return freeShippingApplied.value ? 0 : 5;
  }

  // Same "8% off when qty >= 3" rule the Cart screen shows per item —
  // pulled into the controller so the amount charged via Razorpay actually
  // matches what the user saw on the Cart screen.
  double get bulkDiscount {
    double total = 0;
    for (final item in cartItems) {
      if (item.qty >= 3) {
        total += item.discountPrice * item.qty * 0.08;
      }
    }
    return total;
  }

  double get total {
    double finalTotal =
        (subtotal + shipping) - discountAmount.value - bulkDiscount;
    return finalTotal < 0 ? 0 : finalTotal;
  }
}