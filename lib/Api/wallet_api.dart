import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Model/wallet_model.dart';

/// Wallet API client.
///
/// NOTE: adjust [_baseUrl] to match wherever the rest of the eMart API
/// lives, and adjust the SharedPreferences key used for the auth token
/// below if it's not "token" in the rest of the app (check CartApi /
/// ProfileApi for the exact key already in use).
class WalletApi {
  static const String _baseUrl = "https://anniecabs.com/emartnew/api";

  Future<Map<String, String>> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token") ?? "";
    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  Future<double> fetchBalance(int userId) async {
    final headers = await _authHeaders();
    final uri = Uri.parse("$_baseUrl/wallet/balance?user_id=$userId");
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == true) {
        return double.tryParse(data['balance'].toString()) ?? 0.0;
      }
    }
    throw Exception("Couldn't fetch wallet balance");
  }

  Future<WalletTransactionPage> fetchTransactions(
      int userId, {
        int page = 1,
      }) async {
    final headers = await _authHeaders();
    final uri = Uri.parse(
      "$_baseUrl/wallet/transactions?user_id=$userId&page=$page",
    );
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == true) {
        return WalletTransactionPage.fromJson(data);
      }
    }
    throw Exception("Couldn't fetch wallet transactions");
  }

  /// Redeems [amount] from the wallet toward [orderId]. The backend is
  /// the source of truth on how much is actually allowed — never assume
  /// the requested amount was fully applied without checking the response.
  Future<WalletRedeemResult> redeem({
    required int userId,
    required int orderId,
    required double amount,
  }) async {
    final headers = await _authHeaders();
    final uri = Uri.parse("$_baseUrl/wallet/redeem");
    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({
        "user_id": userId,
        "order_id": orderId,
        "amount": amount,
      }),
    );

    final data = jsonDecode(response.body);
    return WalletRedeemResult(
      success: data['status'] == true,
      message: data['message']?.toString() ?? "",
      newBalance: data['new_balance'] != null
          ? double.tryParse(data['new_balance'].toString())
          : null,
      redeemedAmount: data['redeemed_amount'] != null
          ? double.tryParse(data['redeemed_amount'].toString())
          : null,
    );
  }
}

class WalletRedeemResult {
  final bool success;
  final String message;
  final double? newBalance;
  final double? redeemedAmount;

  WalletRedeemResult({
    required this.success,
    required this.message,
    this.newBalance,
    this.redeemedAmount,
  });
}