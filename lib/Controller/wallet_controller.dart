import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Model/wallet_model.dart';
import '../Api/wallet_api.dart'; // adjust path to match your project structure

class WalletController extends GetxController {
  final WalletApi _api = WalletApi();

  // 🆕 DEMO-ONLY local reward system (Option 2).
  // ---------------------------------------------------------------------
  // The backend has no order -> wallet-credit feature yet, so there is
  // nothing for `fetchBalance()` to actually fetch that reflects orders.
  // As a stand-in, a small "reward" is credited LOCALLY (SharedPreferences)
  // whenever an order is placed, and is layered on top of whatever the
  // server returns so it isn't wiped out by fetchBalance().
  //
  // IMPORTANT: this is NOT a real wallet. It is per-device, not synced to
  // the backend or other devices, and will reset if the app is
  // reinstalled or storage is cleared. Replace this with a real
  // backend-driven credit once that API exists (see _serverBalance /
  // fetchBalance below — swap creditLocalReward's SharedPreferences write
  // for a real API call there).
  static const String _kLocalBonusKey = "wallet_local_bonus_demo";
  static const double _kDemoRewardPercent = 2; // 2% of order total

  double _serverBalance = 0.0;
  final RxDouble localBonus = 0.0.obs;

  /// Combined balance shown in the UI = real server balance + local demo
  /// bonus. Kept as its own Rx (rather than a getter) so existing Obx
  /// widgets that watch `balance` keep working unchanged.
  final RxDouble balance = 0.0.obs;

  final RxBool isLoading = false.obs;
  final RxBool isRedeeming = false.obs;

  final RxList<WalletTransaction> transactions = <WalletTransaction>[].obs;
  final RxBool isLoadingTransactions = false.obs;
  final RxBool hasMoreTransactions = true.obs;
  int _currentPage = 1;

  int? _userId;

  @override
  void onInit() {
    super.onInit();
    _loadLocalBonus();
    fetchBalance();
  }

  Future<int?> _getUserId() async {
    if (_userId != null) return _userId;
    final prefs = await SharedPreferences.getInstance();
    // NOTE: adjust this key if the rest of the app stores the logged-in
    // user's id under a different SharedPreferences key.
    final id = prefs.getInt("user_id");
    _userId = id;
    return id;
  }

  void _recomputeDisplayBalance() {
    balance.value = _serverBalance + localBonus.value;
  }

  Future<void> _loadLocalBonus() async {
    final prefs = await SharedPreferences.getInstance();
    localBonus.value = prefs.getDouble(_kLocalBonusKey) ?? 0.0;
    _recomputeDisplayBalance();
  }

  Future<void> fetchBalance() async {
    final userId = await _getUserId();
    if (userId == null) return;

    try {
      isLoading.value = true;
      _serverBalance = await _api.fetchBalance(userId);
      _recomputeDisplayBalance();
    } catch (e) {
      // Silently keep the last known balance on failure rather than
      // flashing to 0 — a transient network error shouldn't make the
      // user think they lost their wallet balance.
    } finally {
      isLoading.value = false;
    }
  }

  /// 🆕 DEMO ONLY — credits [_kDemoRewardPercent]% of [orderAmount] to the
  /// LOCAL bonus after an order is placed. Call this from
  /// OrderController.createOrder() on success.
  ///
  /// Not synced to the backend — see the big comment above. Delete this
  /// method (and its call site) once real backend wallet-credit exists,
  /// and just rely on fetchBalance() instead.
  Future<void> creditLocalReward(double orderAmount) async {
    if (orderAmount <= 0) return;

    final reward = (orderAmount * _kDemoRewardPercent) / 100;

    final prefs = await SharedPreferences.getInstance();
    final newBonus = localBonus.value + reward;
    await prefs.setDouble(_kLocalBonusKey, newBonus);

    localBonus.value = newBonus;
    _recomputeDisplayBalance();
  }

  Future<void> fetchTransactions({bool refresh = false}) async {
    final userId = await _getUserId();
    if (userId == null) return;

    if (refresh) {
      _currentPage = 1;
      hasMoreTransactions.value = true;
      transactions.clear();
    }
    if (!hasMoreTransactions.value || isLoadingTransactions.value) return;

    try {
      isLoadingTransactions.value = true;
      final page = await _api.fetchTransactions(userId, page: _currentPage);
      transactions.addAll(page.transactions);
      hasMoreTransactions.value = page.hasMore;
      _currentPage++;
    } catch (e) {
      // leave existing list as-is
    } finally {
      isLoadingTransactions.value = false;
    }
  }

  /// Redeems [amount] toward [orderId] at checkout. Returns the actual
  /// result from the server — always check `.success` and use
  /// `.redeemedAmount` for the discount applied, since the server may
  /// cap the amount lower than what was requested.
  Future<WalletRedeemResult> redeemAtCheckout({
    required int orderId,
    required double amount,
  }) async {
    final userId = await _getUserId();
    if (userId == null) {
      return WalletRedeemResult(success: false, message: "Not logged in");
    }

    isRedeeming.value = true;
    try {
      final result = await _api.redeem(
        userId: userId,
        orderId: orderId,
        amount: amount,
      );
      if (result.success && result.newBalance != null) {
        _serverBalance = result.newBalance!;
        _recomputeDisplayBalance();
      }
      return result;
    } catch (e) {
      return WalletRedeemResult(
        success: false,
        message: "Something went wrong. Try again.",
      );
    } finally {
      isRedeeming.value = false;
    }
  }
}