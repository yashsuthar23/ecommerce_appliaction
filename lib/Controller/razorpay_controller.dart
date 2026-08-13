import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Centralized Razorpay integration.
///
/// Register with `Get.put(RazorpayController(), permanent: true)` once
/// (e.g. in your initial bindings) and reuse it everywhere instead of
/// creating a new `Razorpay` instance per screen.

class RazorpayController extends GetxController {

  /// 👇 Put your Razorpay TEST Key ID here (from Dashboard > API Keys)
  static const String _razorpayKeyId = "rzp_test_TGR1cLywHjk9Mf";

  late final Razorpay _razorpay;

  Function(PaymentSuccessResponse)? onSuccess;
  Function(PaymentFailureResponse)? onError;
  Function(ExternalWalletResponse)? onExternalWallet;

  @override
  void onInit() {
    super.onInit();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _handleSuccess(PaymentSuccessResponse response) => onSuccess?.call(response);

  void _handleError(PaymentFailureResponse response) => onError?.call(response);

  void _handleExternalWallet(ExternalWalletResponse response) =>
      onExternalWallet?.call(response);

  /// Opens Razorpay checkout. [amount] is in rupees (converted to paise here).
  void openCheckout({
    required double amount,
    required String name,
    required String description,
    required String contact,
    required String email,
    String? orderId,
  }) {
    if (amount <= 0) {
      debugPrint('Razorpay error: amount must be greater than 0');
      return;
    }

    final options = {
      'key': _razorpayKeyId,
      'amount': (amount * 100).round(),
      'currency': 'INR',
      'name': name,
      'description': description,
      'prefill': {'contact': contact, 'email': email},
      if (orderId != null) 'order_id': orderId,
      'theme': {
        'color': '#18C5B5',           // accent color (buttons/icons/CTA)
        'backdrop_color': '#081B29',  // dark overlay, matches app's dark bg
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay error: $e');
    }
  }

  /// Call when a screen stops caring about callbacks (e.g. its dispose()),
  /// so a stale closure never fires after that screen is gone.
  /// Does NOT call `_razorpay.clear()` — this controller is shared/reused.
  void clearCallbacks() {
    onSuccess = null;
    onError = null;
    onExternalWallet = null;
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }
}