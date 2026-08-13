class CategoryModel {
  final bool status;
  final String message;
  final List<CategoryData> data;

  CategoryModel({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      status: json['status'],
      message: json['message'],
      data: List<CategoryData>.from(
        json['data'].map((x) => CategoryData.fromJson(x)),
      ),
    );
  }
}

class CategoryData {
  final int id;
  final String name;
  final String slug;
  final String photo;
  final dynamic metaKeywords;
  final dynamic metaDescriptions;
  final int status;
  final int isFeature;
  final int serial;

  CategoryData({
    required this.id,
    required this.name,
    required this.slug,
    required this.photo,
    this.metaKeywords,
    this.metaDescriptions,
    required this.status,
    required this.isFeature,
    required this.serial,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    return CategoryData(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      photo: json['photo'],
      metaKeywords: json['meta_keywords'],
      metaDescriptions: json['meta_descriptions'],
      status: json['status'],
      isFeature: json['is_feature'],
      serial: json['serial'],
    );
  }
}
