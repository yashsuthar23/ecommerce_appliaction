import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// The backend's order response has a `wallet_amount` field (see
/// order_model.dart) that Order Details, the PDF invoice, and OrderScreen
/// already know how to display ("Amount Paid" vs "Grand Total") — but the
/// backend never actually populates it, so it's always 0/null.
///
/// Since wallet-at-checkout (see payment_screen.dart) is local-only too
/// (no backend wallet endpoint), this store persists orderId -> wallet
/// amount used locally, so those existing display spots can show the
/// right figure without needing backend changes.
class LocalOrderWalletStore {
  static const _prefsKey = 'order_wallet_used_map';
  static Map<String, double> _cache = {};
  static bool _loaded = false;

  static Future<void> _ensureLoaded() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _cache = decoded.map((k, v) => MapEntry(k, (v as num).toDouble()));
      } catch (_) {
        _cache = {};
      }
    }
    _loaded = true;
  }

  /// Call once at app startup (see View/main.dart) so [walletUsedFor] can
  /// be read synchronously everywhere it's needed (Order Details build,
  /// PDF generation, WhatsApp share text) without threading a Future
  /// through every one of those call sites.
  static Future<void> preload() => _ensureLoaded();

  /// Records that [orderId] was paid for using [amount] from the wallet.
  /// Call right after the order is confirmed (see payment_screen.dart).
  static Future<void> setWalletUsed(String orderId, double amount) async {
    await _ensureLoaded();
    if (amount <= 0) return;
    _cache[orderId] = amount;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_cache));
  }

  /// Synchronous lookup from the in-memory cache. Returns 0 if nothing is
  /// recorded for [orderId] (or [preload] hasn't completed yet — in
  /// practice it always has by the time any order screen builds, since
  /// it's awaited before `runApp` in main.dart).
  static double walletUsedFor(String? orderId) {
    if (orderId == null || orderId.isEmpty) return 0;
    return _cache[orderId] ?? 0;
  }
}
