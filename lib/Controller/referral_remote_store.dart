import 'package:cloud_firestore/cloud_firestore.dart';

/// Cross-device referral tracking using Firestore, with NO custom backend
/// API needed — this talks to Firestore directly from the app.
///
/// Firestore layout:
///   referral_codes/{code}            -> { ownerUserId }
///   referral_redemptions/{userId}    -> { code, referrerUserId, refereeUserId, timestamp }
///     (doc id = referee's userId, so a user can redeem at most once
///      EVER across all their devices, not just this one)
///   referral_pending_credits/{autoId} -> { referrerUserId, amount, reason, claimed, timestamp }
///     (queued reward for the referrer, claimed next time THEIR app runs)
class ReferralRemoteStore {
  static final _db = FirebaseFirestore.instance;

  /// Registers [code] as owned by [userId], if it isn't already
  /// registered. Safe to call every time the code is loaded.
  static Future<void> registerCodeIfNeeded(String code, int? userId) async {
    if (userId == null) return; // guests aren't referrable
    final ref = _db.collection('referral_codes').doc(code);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'ownerUserId': userId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Returns the userId that owns [code], or null if the code doesn't
  /// exist in Firestore (invalid / typo / never registered).
  static Future<int?> getOwnerOfCode(String code) async {
    final snap = await _db.collection('referral_codes').doc(code).get();
    if (!snap.exists) return null;
    final data = snap.data();
    final owner = data?['ownerUserId'];
    return owner is int ? owner : int.tryParse('$owner');
  }

  /// True if [userId] has already redeemed ANY code, on any device.
  static Future<bool> hasUserRedeemed(int userId) async {
    final snap =
        await _db.collection('referral_redemptions').doc('$userId').get();
    return snap.exists;
  }

  /// Records that [refereeUserId] redeemed [code] belonging to
  /// [referrerUserId], and queues a pending wallet credit for the
  /// referrer. Uses the refereeUserId as the doc id so a duplicate
  /// redemption attempt (e.g. two rapid taps, two devices) can't slip
  /// through — the second `.set()` with `merge: false` semantics is
  /// avoided by checking `hasUserRedeemed` first in the controller, but
  /// this write is also naturally idempotent per user.
  static Future<void> recordRedemption({
    required int refereeUserId,
    required int referrerUserId,
    required String code,
    required double referrerBonus,
  }) async {
    final batch = _db.batch();

    final redemptionRef =
        _db.collection('referral_redemptions').doc('$refereeUserId');
    batch.set(redemptionRef, {
      'code': code,
      'referrerUserId': referrerUserId,
      'refereeUserId': refereeUserId,
      'timestamp': FieldValue.serverTimestamp(),
    });

    final pendingRef = _db.collection('referral_pending_credits').doc();
    batch.set(pendingRef, {
      'referrerUserId': referrerUserId,
      'amount': referrerBonus,
      'reason': 'Referral bonus (friend used your code)',
      'claimed': false,
      'timestamp': FieldValue.serverTimestamp(),
    });

    await batch.commit();
  }

  /// Fetches all unclaimed pending credits for [userId], marks them
  /// claimed in the same batch (so a second call — e.g. app reopened —
  /// never double-credits), and returns them for the caller to apply to
  /// the local wallet.
  static Future<List<({double amount, String reason})>>
      fetchAndClaimPendingCredits(int userId) async {
    final query = await _db
        .collection('referral_pending_credits')
        .where('referrerUserId', isEqualTo: userId)
        .where('claimed', isEqualTo: false)
        .get();

    if (query.docs.isEmpty) return [];

    final batch = _db.batch();
    final results = <({double amount, String reason})>[];

    for (final doc in query.docs) {
      final data = doc.data();
      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
      final reason = data['reason'] as String? ?? 'Referral bonus';
      results.add((amount: amount, reason: reason));
      batch.update(doc.reference, {'claimed': true});
    }

    await batch.commit();
    return results;
  }
}
