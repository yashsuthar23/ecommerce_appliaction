import 'package:get/get.dart';
import 'local_referral_store.dart';
import 'referral_remote_store.dart';
import 'wallet_controller.dart';

class ReferralController extends GetxController {
  static const double redeemBonus = 50.0;
  static const double referrerBonus = 50.0;

  final RxString myCode = ''.obs;
  final RxBool hasRedeemed = false.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    isLoading.value = true;
    myCode.value = await LocalReferralStore.getMyCode();
    hasRedeemed.value = await LocalReferralStore.hasRedeemedACode();

    final userId = await LocalReferralStore.getUserId();
    if (userId != null) {
      // Make sure this code is discoverable by anyone redeeming it.
      await ReferralRemoteStore.registerCodeIfNeeded(myCode.value, userId);
      // Pick up any bonus earned because a friend redeemed OUR code,
      // possibly on a different device than the one they redeemed on.
      await _claimPendingCredits(userId);
    }

    isLoading.value = false;
  }

  Future<void> _claimPendingCredits(int userId) async {
    final pending = await ReferralRemoteStore.fetchAndClaimPendingCredits(userId);
    for (final credit in pending) {
      await _creditWallet(credit.amount, credit.reason);
    }
  }

  Future<void> _creditWallet(double amount, String reason) async {
    if (Get.isRegistered<WalletController>()) {
      await Get.find<WalletController>().credit(amount, reason);
    } else {
      final wallet = Get.put(WalletController(), permanent: true);
      await wallet.credit(amount, reason);
    }
  }

  /// Redeems a friend's code: credits this wallet with [redeemBonus] right
  /// away, and queues [referrerBonus] for the friend's wallet — claimed
  /// automatically next time their app runs (see [_claimPendingCredits]).
  /// Returns a message to show the user (success or error).
  Future<String> redeemCode(String code) async {
    final cleanCode = code.trim().toUpperCase();

    if (cleanCode.isEmpty) return 'Please enter a referral code';
    if (cleanCode == myCode.value) return "You can't redeem your own code";
    if (hasRedeemed.value) return "You've already redeemed a referral code";

    final myUserId = await LocalReferralStore.getUserId();
    if (myUserId == null) {
      return 'Please log in to redeem a referral code';
    }

    // Cross-device check: covers the case where this is a fresh install
    // but the account already redeemed a code elsewhere.
    if (await ReferralRemoteStore.hasUserRedeemed(myUserId)) {
      await LocalReferralStore.markRedeemed(cleanCode);
      hasRedeemed.value = true;
      return "You've already redeemed a referral code";
    }

    final ownerUserId = await ReferralRemoteStore.getOwnerOfCode(cleanCode);
    if (ownerUserId == null) return 'Invalid referral code';
    if (ownerUserId == myUserId) return "You can't redeem your own code";

    final marked = await LocalReferralStore.markRedeemed(cleanCode);
    if (!marked) return "You've already redeemed a referral code";

    await _creditWallet(redeemBonus, 'Referral bonus ($cleanCode)');

    await ReferralRemoteStore.recordRedemption(
      refereeUserId: myUserId,
      referrerUserId: ownerUserId,
      code: cleanCode,
      referrerBonus: referrerBonus,
    );

    hasRedeemed.value = true;
    return 'Referral bonus of ₹${redeemBonus.toStringAsFixed(0)} added to your wallet!';
  }
}
