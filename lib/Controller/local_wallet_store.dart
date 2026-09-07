import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores wallet balance & transaction history on-device only.
///
/// The backend doesn't expose a wallet/store-credit endpoint yet, so the
/// balance lives in SharedPreferences, keyed per user (falls back to the
/// remembered email, then "guest" if neither is available). It is NOT
/// synced to the server and NOT visible on other devices — swap this out
/// for real API calls once a wallet endpoint exists.
class WalletTransaction {
  final String id;
  final double amount; // positive = credit, negative = debit
  final String reason;
  final DateTime date;

  WalletTransaction({
    required this.id,
    required this.amount,
    required this.reason,
    required this.date,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: json['id'].toString(),
        amount: (json['amount'] as num).toDouble(),
        reason: json['reason'] ?? '',
        date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'reason': reason,
        'date': date.toIso8601String(),
      };
}

class LocalWalletStore {
  static Future<String> _userKey() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id != null) return 'uid_$id';
    final email = prefs.getString('user_email');
    if (email != null && email.isNotEmpty) return 'email_$email';
    return 'guest';
  }

  static Future<String> _balanceKey() async => 'wallet_balance_${await _userKey()}';
  static Future<String> _txnKey() async => 'wallet_txns_${await _userKey()}';

  static Future<double> getBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(await _balanceKey()) ?? 0.0;
  }

  static Future<List<WalletTransaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(await _txnKey());
    if (raw == null || raw.isEmpty) return [];
    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => WalletTransaction.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  /// amount > 0 to add money, amount < 0 to deduct. Returns the new balance.
  /// Throws [InsufficientBalanceException] if a debit would go negative.
  static Future<double> addTransaction(double amount, String reason) async {
    final prefs = await SharedPreferences.getInstance();
    final currentBalance = await getBalance();

    if (amount < 0 && (currentBalance + amount) < 0) {
      throw InsufficientBalanceException();
    }

    final newBalance = currentBalance + amount;
    await prefs.setDouble(await _balanceKey(), newBalance);

    final txns = await getTransactions();
    final newTxn = WalletTransaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      reason: reason,
      date: DateTime.now(),
    );
    final updated = [newTxn, ...txns];
    await prefs.setString(
      await _txnKey(),
      jsonEncode(updated.map((t) => t.toJson()).toList()),
    );

    return newBalance;
  }
}

class InsufficientBalanceException implements Exception {
  @override
  String toString() => 'Insufficient wallet balance';
}
