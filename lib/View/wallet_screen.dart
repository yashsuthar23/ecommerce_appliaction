import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../Controller/app_colors.dart';
import '../Controller/wallet_controller.dart';
import '../Controller/referral_controller.dart';
import '../Controller/local_wallet_store.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final WalletController wallet = Get.isRegistered<WalletController>()
        ? Get.find<WalletController>()
        : Get.put(WalletController(), permanent: true);
    final ReferralController referral = Get.isRegistered<ReferralController>()
        ? Get.find<ReferralController>()
        : Get.put(ReferralController(), permanent: true);

    final redeemController = TextEditingController();

    // ---- Theme-aware colors, matching the rest of the app (settings_screen etc.) ----
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF0B2530);
    final Color mutedColor = isDark ? Colors.white70 : const Color(0xFF4B6B70);
    final Color cardColor = isDark ? Colors.white.withOpacity(.08) : Colors.white;
    final Color borderColor = isDark ? Colors.white.withOpacity(.15) : const Color(0xFFD8EDEA);
    final Color screenBg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: screenBg,
      appBar: AppBar(
        title: const Text('My Wallet'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await wallet.loadWallet();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Balance card
            Obx(
              () => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Wallet Balance',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${wallet.balance.value.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Refer & earn card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
                boxShadow: isDark
                    ? []
                    : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Refer & Earn',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Share your code — when a friend redeems it they get ₹${ReferralController.redeemBonus.toStringAsFixed(0)} in their wallet.',
                    style: TextStyle(fontSize: 12, color: mutedColor),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              referral.myCode.value,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                color: textColor,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy, color: AppColors.primary),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: referral.myCode.value));
                              Get.snackbar(
                                'Copied',
                                'Referral code copied to clipboard',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Obx(
                    () => referral.hasRedeemed.value
                        ? const Text(
                            "You've already redeemed a referral code ✅",
                            style: TextStyle(color: Colors.green, fontSize: 13),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: redeemController,
                                  textCapitalization: TextCapitalization.characters,
                                  style: TextStyle(color: textColor),
                                  decoration: InputDecoration(
                                    hintText: "Friend's code",
                                    hintStyle: TextStyle(color: mutedColor),
                                    isDense: true,
                                    enabledBorder: OutlineInputBorder(
                                      borderSide: BorderSide(color: borderColor),
                                    ),
                                    focusedBorder: const OutlineInputBorder(
                                      borderSide: BorderSide(color: AppColors.primary),
                                    ),
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide(color: borderColor),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                ),
                                onPressed: () async {
                                  final msg = await referral.redeemCode(redeemController.text);
                                  Get.snackbar(
                                    'Referral',
                                    msg,
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                  redeemController.clear();
                                },
                                child: const Text('Redeem'),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Transaction History',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 10),

            Obx(() {
              if (wallet.transactions.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: Text('No transactions yet', style: TextStyle(color: mutedColor)),
                  ),
                );
              }
              return Column(
                children: wallet.transactions.map((WalletTransaction t) {
                  final bool credit = t.amount >= 0;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                      boxShadow: isDark
                          ? []
                          : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: credit
                              ? Colors.green.withOpacity(0.15)
                              : Colors.red.withOpacity(0.15),
                          child: Icon(
                            credit ? Icons.arrow_downward : Icons.arrow_upward,
                            color: credit ? Colors.green : Colors.red,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.reason,
                                style: TextStyle(fontWeight: FontWeight.w600, color: textColor),
                              ),
                              Text(
                                '${t.date.day}/${t.date.month}/${t.date.year}',
                                style: TextStyle(fontSize: 11, color: mutedColor),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${credit ? '+' : ''}₹${t.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: credit ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}
