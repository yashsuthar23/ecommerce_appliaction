class RelatedProductModel {
  final bool status;
  final String message;
  final List<RelatedProduct> data;

  RelatedProductModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory RelatedProductModel.fromJson(Map<String, dynamic> json) {
    return RelatedProductModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<RelatedProduct>.from(
              json['data'].map((x) => RelatedProduct.fromJson(x)),
            )
          : [],
    );
  }
}

class RelatedProduct {
  final int id;
  final int? categoryId;
  final int? subcategoryId;
  final String name;
  final String slug;
  final String sku;
  final String photo;
  final String thumbnail;
  final double discountPrice;
  final double gstRate;
  final double? previousPrice;
  final int stock;
  final String details;
  final String? video;
  final String isType;

  RelatedProduct({
    required this.id,
    this.categoryId,
    this.subcategoryId,
    required this.name,
    required this.slug,
    required this.sku,
    required this.photo,
    required this.thumbnail,
    required this.discountPrice,
    this.gstRate = 18.0,
    this.previousPrice,
    required this.stock,
    required this.details,
    this.video,
    required this.isType,
  });

  factory RelatedProduct.fromJson(Map<String, dynamic> json) {
    return RelatedProduct(
      id: json['id'] ?? 0,
      categoryId: json['category_id'],
      subcategoryId: json['subcategory_id'],
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      sku: json['sku'] ?? '',
      photo: json['photo'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      discountPrice: double.tryParse(json['discount_price'].toString()) ?? 0.0,
      gstRate: double.tryParse((json['gst_rate'] ?? json['tax_rate'] ?? json['gst_percentage'] ?? 18).toString()) ?? 18.0,
      previousPrice: json['previous_price'] != null
          ? double.tryParse(json['previous_price'].toString())
          : null,
      stock: json['stock'] ?? 0,
      details: json['details'] ?? '',
      video: json['video'],
      isType: json['is_type'] ?? '',
    );
  }
}
