class ProductDetailModel {
  final bool status;
  final String message;
  final ProductDetailData data;

  ProductDetailModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
    return ProductDetailModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: ProductDetailData.fromJson(json['data']),
    );
  }
}

class ProductDetailData {
  final Product product;
  final List<Attribute> attributes;
  final List<Gallery> gallery;
  final List<Review> reviews;
  final double avgRating;

  ProductDetailData({
    required this.product,
    required this.attributes,
    required this.gallery,
    required this.reviews,
    required this.avgRating,
  });

  factory ProductDetailData.fromJson(Map<String, dynamic> json) {
    return ProductDetailData(
      product: Product.fromJson(json['product']),
      attributes: (json['attributes'] as List)
          .map((e) => Attribute.fromJson(e))
          .toList(),
      gallery: (json['gallery'] as List)
          .map((e) => Gallery.fromJson(e))
          .toList(),
      reviews: (json['reviews'] as List)
          .map((e) => Review.fromJson(e))
          .toList(),
      avgRating: (json['avg_rating'] ?? 0).toDouble(),
    );
  }
}

class Product {
  final int id;
  final String name;
  final String slug;
  final String sku;
  final String video;
  final String shortDetails;
  final String details;
  final String photo;
  final double discountPrice;
  final double gstRate;
  final int stock;
  final String thumbnail;

  final String? specificationName;
  final String? specificationDescription;
  final int? isSpecification;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.sku,
    required this.video,
    required this.shortDetails,
    required this.details,
    required this.photo,
    required this.discountPrice,
    this.gstRate = 18.0,
    required this.stock,
    required this.thumbnail,
    this.specificationName,
    this.specificationDescription,
    this.isSpecification,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      sku: json['sku'] ?? '',
      video: json['video'] ?? '',
      shortDetails: json['sort_details'] ?? '',
      details: json['details'] ?? '',
      photo: json['photo'] ?? '',
      discountPrice: (json['discount_price'] ?? 0).toDouble(),
      gstRate: double.tryParse((json['gst_rate'] ?? json['tax_rate'] ?? json['gst_percentage'] ?? 18).toString()) ?? 18.0,
      stock: json['stock'] ?? 0,
      thumbnail: json['thumbnail'] ?? '',
      specificationName: json['specification_name'],
      specificationDescription: json['specification_description'],
      isSpecification: json['is_specification'],
    );
  }
}

class Attribute {
  final int id;
  final int itemId;
  final String name;
  final String keyword;
  final List<AttributeOption> options;

  Attribute({
    required this.id,
    required this.itemId,
    required this.name,
    required this.keyword,
    required this.options,
  });

  factory Attribute.fromJson(Map<String, dynamic> json) {
    return Attribute(
      id: json['id'] ?? 0,
      itemId: json['item_id'] ?? 0,
      name: json['name'] ?? '',
      keyword: json['keyword'] ?? '',
      options: (json['options'] as List)
          .map((e) => AttributeOption.fromJson(e))
          .toList(),
    );
  }
}

class AttributeOption {
  final int id;
  final int attributeId;
  final String name;
  final double price;
  final String keyword;
  final String stock;

  AttributeOption({
    required this.id,
    required this.attributeId,
    required this.name,
    required this.price,
    required this.keyword,
    required this.stock,
  });

  factory AttributeOption.fromJson(Map<String, dynamic> json) {
    return AttributeOption(
      id: json['id'] ?? 0,
      attributeId: json['attribute_id'] ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      keyword: json['keyword'] ?? '',
      stock: json['stock'] ?? '',
    );
  }
}

class Gallery {
  final int id;
  final int itemId;
  final String photo;

  Gallery({required this.id, required this.itemId, required this.photo});

  factory Gallery.fromJson(Map<String, dynamic> json) {
    return Gallery(
      id: json['id'] ?? 0,
      itemId: json['item_id'] ?? 0,
      photo: json['photo'] ?? '',
    );
  }
}

class Review {
  final int id;
  final int userId;
  final int itemId;
  final String review;
  final String subject;
  final int rating;

  Review({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.review,
    required this.subject,
    required this.rating,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      itemId: json['item_id'] ?? 0,
      review: json['review'] ?? '',
      subject: json['subject'] ?? '',
      rating: json['rating'] ?? 0,
    );
  }
}
