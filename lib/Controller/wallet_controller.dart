import 'package:get/get.dart';
import 'local_wallet_store.dart';

class WalletController extends GetxController {
  final RxDouble balance = 0.0.obs;
  final RxList<WalletTransaction> transactions = <WalletTransaction>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadWallet();
  }

  Future<void> loadWallet() async {
    isLoading.value = true;
    balance.value = await LocalWalletStore.getBalance();
    transactions.assignAll(await LocalWalletStore.getTransactions());
    isLoading.value = false;
  }

  /// Adds money to the wallet (e.g. signup bonus, referral reward, refund).
  Future<void> credit(double amount, String reason) async {
    if (amount <= 0) return;
    balance.value = await LocalWalletStore.addTransaction(amount, reason);
    transactions.assignAll(await LocalWalletStore.getTransactions());
  }

  /// Deducts money (e.g. used at checkout). Returns false if balance is
  /// insufficient — caller should show a snackbar / disable the option.
  Future<bool> debit(double amount, String reason) async {
    if (amount <= 0) return false;
    try {
      balance.value = await LocalWalletStore.addTransaction(-amount, reason);
      transactions.assignAll(await LocalWalletStore.getTransactions());
      return true;
    } on InsufficientBalanceException {
      return false;
    }
  }
}
