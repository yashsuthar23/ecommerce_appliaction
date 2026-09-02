class WishlistModel {
  final bool status;
  final String message;
  final int count;
  final List<WishlistItem> data;

  WishlistModel({
    required this.status,
    required this.message,
    required this.count,
    required this.data,
  });

  factory WishlistModel.fromJson(Map<String, dynamic> json) {
    return WishlistModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      count: json['count'] ?? 0,
      data: (json['data'] as List? ?? [])
          .map((e) => WishlistItem.fromJson(e))
          .toList(),
    );
  }
}

class WishlistItem {
  final int wishlistId;
  final int id;
  final int categoryId;
  final String name;
  final String slug;
  final String sku;
  final String? tags;
  final String? video;
  final String? sortDetails;
  final String? details;
  final String photo;
  final double discountPrice;
  final double gstRate;
  final double previousPrice;
  final int stock;
  final String thumbnail;

  WishlistItem({
    required this.wishlistId,
    required this.id,
    required this.categoryId,
    required this.name,
    required this.slug,
    required this.sku,
    this.tags,
    this.video,
    this.sortDetails,
    this.details,
    required this.photo,
    required this.discountPrice,
    this.gstRate = 18.0,
    required this.previousPrice,
    required this.stock,
    required this.thumbnail,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      wishlistId: json['wishlist_id'] ?? 0,
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      sku: json['sku'] ?? '',
      tags: json['tags'],
      video: json['video'],
      sortDetails: json['sort_details'],
      details: json['details'],
      photo: json['photo'] ?? '',
      discountPrice:
      double.tryParse(json['discount_price'].toString()) ?? 0.0,
      gstRate: double.tryParse((json['gst_rate'] ?? json['tax_rate'] ?? json['gst_percentage'] ?? 18).toString()) ?? 18.0,
      previousPrice:
      double.tryParse(json['previous_price'].toString()) ?? 0.0,
      stock: json['stock'] ?? 0,
      thumbnail: json['thumbnail'] ?? '',
    );
  }
}