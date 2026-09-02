class ProductSearchModel {
  final bool status;
  final String message;
  final int count;
  final List<SearchProduct> data;

  ProductSearchModel({
    required this.status,
    required this.message,
    required this.count,
    required this.data,
  });

  factory ProductSearchModel.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    return ProductSearchModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      count: json['count'] ?? 0,
      data: rawList is List
          ? rawList.map((x) => SearchProduct.fromJson(x)).toList()
          : <SearchProduct>[],
    );
  }
}

class SearchProduct {
  final int id;
  final int categoryId;
  final int? subcategoryId;
  final int? childcategoryId;
  final int taxId;
  final String name;
  final String slug;
  final String sku;
  final String? tags;
  final String? video;
  final String? shortDetails;
  final String? details;
  final String photo;
  final double discountPrice;
  final double gstRate;
  final double? previousPrice;
  final int stock;
  final int status;
  final String isType;
  final String thumbnail;

  SearchProduct({
    required this.id,
    required this.categoryId,
    this.subcategoryId,
    this.childcategoryId,
    required this.taxId,
    required this.name,
    required this.slug,
    required this.sku,
    this.tags,
    this.video,
    this.shortDetails,
    this.details,
    required this.photo,
    required this.discountPrice,
    this.gstRate = 18.0,
    this.previousPrice,
    required this.stock,
    required this.status,
    required this.isType,
    required this.thumbnail,
  });

  factory SearchProduct.fromJson(Map<String, dynamic> json) {
    return SearchProduct(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 0,
      subcategoryId: json['subcategory_id'],
      childcategoryId: json['childcategory_id'],
      taxId: json['tax_id'] ?? 0,
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      tags: json['tags']?.toString(),
      video: json['video']?.toString(),
      shortDetails: json['sort_details']?.toString(),
      details: json['details']?.toString(),
      photo: json['photo']?.toString() ?? '',
      discountPrice: double.tryParse(json['discount_price'].toString()) ?? 0.0,
      gstRate: double.tryParse((json['gst_rate'] ?? json['tax_rate'] ?? json['gst_percentage'] ?? 18).toString()) ?? 18.0,
      previousPrice: json['previous_price'] == null
          ? null
          : double.tryParse(json['previous_price'].toString()),
      stock: json['stock'] ?? 0,
      status: json['status'] ?? 0,
      isType: json['is_type']?.toString() ?? '',
      thumbnail: json['thumbnail']?.toString() ?? '',
    );
  }
}