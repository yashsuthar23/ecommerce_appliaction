import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/product_detail_model.dart';

/// Stores user-submitted product reviews on-device only.
///
/// The backend doesn't expose a review-submission endpoint yet, so
/// reviews written via the "Write a Review" sheet are saved locally
/// (SharedPreferences), keyed per product id, and merged into the API's
/// review list whenever a product's details are loaded. They show up
/// immediately for this device but are NOT synced to the server or
/// visible to other users — swap this out once a real endpoint exists.
class LocalReviewStore {
  static String _key(int productId) => 'local_reviews_$productId';

  static Future<List<Review>> getReviews(int productId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(productId));
    if (raw == null || raw.isEmpty) return [];

    try {
      final List decoded = jsonDecode(raw);
      return decoded.map((e) => Review.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<Review> addReview(
    int productId, {
    required int userId,
    required int rating,
    required String subject,
    required String review,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = await getReviews(productId);

    // Negative id marks it as local-only / not yet known to the backend.
    final newReview = Review(
      id: -DateTime.now().millisecondsSinceEpoch,
      userId: userId,
      itemId: productId,
      review: review,
      subject: subject,
      rating: rating,
    );

    final updated = [newReview, ...existing];
    await prefs.setString(_key(productId), jsonEncode(updated.map(_toJson).toList()));

    return newReview;
  }

  static Map<String, dynamic> _toJson(Review r) => {
        'id': r.id,
        'user_id': r.userId,
        'item_id': r.itemId,
        'review': r.review,
        'subject': r.subject,
        'rating': r.rating,
      };
}
