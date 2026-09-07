import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// Referral codes & redemption tracking, on-device only (no backend
/// endpoint yet). Each device generates its own code and remembers which
/// codes it has redeemed, so a code can't be reused on the same device.
///
/// LIMITATION: because there's no server, redeeming a friend's code can
/// only reward the person redeeming it (the "referee") — the original
/// referrer's device has no way to know a redemption happened elsewhere.
/// Wire this up to a real endpoint once one exists so both sides get
/// credited properly.
class LocalReferralStore {
  static Future<String> _userKey() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id != null) return 'uid_$id';
    final email = prefs.getString('user_email');
    if (email != null && email.isNotEmpty) return 'email_$email';
    return 'guest';
  }

  static Future<String> _codeKey() async => 'referral_code_${await _userKey()}';
  static Future<String> _redeemedKey() async => 'referral_redeemed_${await _userKey()}';

  /// The logged-in numeric user id, or null for a guest (guests can't
  /// take part in the Firestore-backed cross-device referral flow since
  /// there's nothing stable to key their record on).
  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  /// Returns this user's referral code, generating & persisting one the
  /// first time it's requested.
  static Future<String> getMyCode() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _codeKey();
    final existing = prefs.getString(key);
    if (existing != null && existing.isNotEmpty) return existing;

    final code = _generateCode();
    await prefs.setString(key, code);
    return code;
  }

  static String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    final suffix = List.generate(5, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'FRND$suffix';
  }

  static Future<bool> hasRedeemedACode() async {
    final prefs = await SharedPreferences.getInstance();
    final redeemed = prefs.getString(await _redeemedKey());
    return redeemed != null && redeemed.isNotEmpty;
  }

  /// Marks [code] as redeemed on this device. Call after crediting the
  /// wallet. Returns false if a code was already redeemed.
  static Future<bool> markRedeemed(String code) async {
    if (await hasRedeemedACode()) return false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(await _redeemedKey(), code);
    return true;
  }
}
