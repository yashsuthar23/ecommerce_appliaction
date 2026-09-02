class ProductModel {
  bool? status;
  String? message;
  List<Data>? data;

  ProductModel({this.status, this.message, this.data});

  ProductModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];

    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = {};

    dataMap['status'] = status;
    dataMap['message'] = message;

    if (data != null) {
      dataMap['data'] = data!.map((v) => v.toJson()).toList();
    }

    return dataMap;

  }
}

class Data {
  int? id;
  int? categoryId;
  int? subcategoryId;
  dynamic childcategoryId;
  int? taxId;
  double? gstRate;
  int? brandId;
  String? name;
  String? slug;
  String? sku;
  String? tags;
  String? video;
  String? sortDetails;
  String? specificationName;
  String? specificationDescription;
  int? isSpecification;
  String? details;
  String? photo;
  double? discountPrice;
  double? previousPrice;
  int? stock;
  String? metaKeywords;
  dynamic metaDescription;
  int? status;
  String? isType;
  String? date;
  String? file;
  String? link;
  dynamic fileType;
  String? createdAt;
  String? updatedAt;
  dynamic licenseName;
  dynamic licenseKey;
  String? itemType;
  String? thumbnail;
  dynamic affiliateLink;
  List<Attributes>? attributes;

  Data({
    this.id,
    this.categoryId,
    this.subcategoryId,
    this.childcategoryId,
    this.taxId,
    this.gstRate,
    this.brandId,
    this.name,
    this.slug,
    this.sku,
    this.tags,
    this.video,
    this.sortDetails,
    this.specificationName,
    this.specificationDescription,
    this.isSpecification,
    this.details,
    this.photo,
    this.discountPrice,
    this.previousPrice,
    this.stock,
    this.metaKeywords,
    this.metaDescription,
    this.status,
    this.isType,
    this.date,
    this.file,
    this.link,
    this.fileType,
    this.createdAt,
    this.updatedAt,
    this.licenseName,
    this.licenseKey,
    this.itemType,
    this.thumbnail,
    this.affiliateLink,
    this.attributes,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryId = json['category_id'];
    subcategoryId = json['subcategory_id'];
    childcategoryId = json['childcategory_id'];
    taxId = json['tax_id'];
    gstRate = double.tryParse((json['gst_rate'] ?? json['tax_rate'] ?? json['gst_percentage'] ?? 18).toString());
    brandId = json['brand_id'];
    name = json['name'];
    slug = json['slug'];
    sku = json['sku'];
    tags = json['tags'];
    video = json['video'];
    sortDetails = json['sort_details'];
    specificationName = json['specification_name'];
    specificationDescription = json['specification_description'];
    isSpecification = json['is_specification'];
    details = json['details'];
    photo = json['photo'];

    discountPrice =
        double.tryParse(json['discount_price'].toString());

    previousPrice =
        double.tryParse(json['previous_price'].toString());

    stock = json['stock'];
    metaKeywords = json['meta_keywords'];
    metaDescription = json['meta_description'];
    status = json['status'];
    isType = json['is_type'];
    date = json['date'];
    file = json['file'];
    link = json['link'];
    fileType = json['file_type'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    licenseName = json['license_name'];
    licenseKey = json['license_key'];
    itemType = json['item_type'];
    thumbnail = json['thumbnail'];
    affiliateLink = json['affiliate_link'];

    if (json['attributes'] != null) {
      attributes = <Attributes>[];

      json['attributes'].forEach((v) {
        attributes!.add(Attributes.fromJson(v));
      });
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = {};

    dataMap['id'] = id;
    dataMap['category_id'] = categoryId;
    dataMap['subcategory_id'] = subcategoryId;
    dataMap['childcategory_id'] = childcategoryId;
    dataMap['tax_id'] = taxId;
    dataMap['gst_rate'] = gstRate;
    dataMap['brand_id'] = brandId;
    dataMap['name'] = name;
    dataMap['slug'] = slug;
    dataMap['sku'] = sku;
    dataMap['tags'] = tags;
    dataMap['video'] = video;
    dataMap['sort_details'] = sortDetails;
    dataMap['specification_name'] = specificationName;
    dataMap['specification_description'] =
        specificationDescription;
    dataMap['is_specification'] = isSpecification;
    dataMap['details'] = details;
    dataMap['photo'] = photo;
    dataMap['discount_price'] = discountPrice;
    dataMap['previous_price'] = previousPrice;
    dataMap['stock'] = stock;
    dataMap['meta_keywords'] = metaKeywords;
    dataMap['meta_description'] = metaDescription;
    dataMap['status'] = status;
    dataMap['is_type'] = isType;
    dataMap['date'] = date;
    dataMap['file'] = file;
    dataMap['link'] = link;
    dataMap['file_type'] = fileType;
    dataMap['created_at'] = createdAt;
    dataMap['updated_at'] = updatedAt;
    dataMap['license_name'] = licenseName;
    dataMap['license_key'] = licenseKey;
    dataMap['item_type'] = itemType;
    dataMap['thumbnail'] = thumbnail;
    dataMap['affiliate_link'] = affiliateLink;

    if (attributes != null) {
      dataMap['attributes'] =
          attributes!.map((v) => v.toJson()).toList();
    }

    return dataMap;

  }
}

class Attributes {
  int? id;
  int? itemId;
  String? name;
  String? keyword;
  dynamic createdAt;
  dynamic updatedAt;
  List<Options>? options;

  Attributes({
    this.id,
    this.itemId,
    this.name,
    this.keyword,
    this.createdAt,
    this.updatedAt,
    this.options,
  });

  Attributes.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    itemId = json['item_id'];
    name = json['name'];
    keyword = json['keyword'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];

    if (json['options'] != null) {
      options = <Options>[];

      json['options'].forEach((v) {
        options!.add(Options.fromJson(v));
      });
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = {};

    dataMap['id'] = id;
    dataMap['item_id'] = itemId;
    dataMap['name'] = name;
    dataMap['keyword'] = keyword;
    dataMap['created_at'] = createdAt;
    dataMap['updated_at'] = updatedAt;

    if (options != null) {
      dataMap['options'] =
          options!.map((v) => v.toJson()).toList();
    }

    return dataMap;

  }
}

class Options {
  int? id;
  int? attributeId;
  String? name;
  int? price;
  String? keyword;
  dynamic createdAt;
  dynamic updatedAt;
  String? stock;

  Options({
    this.id,
    this.attributeId,
    this.name,
    this.price,
    this.keyword,
    this.createdAt,
    this.updatedAt,
    this.stock,
  });

  Options.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    attributeId = json['attribute_id'];
    name = json['name'];
    price = json['price'];
    keyword = json['keyword'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    stock = json['stock'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> dataMap = {};

    dataMap['id'] = id;
    dataMap['attribute_id'] = attributeId;
    dataMap['name'] = name;
    dataMap['price'] = price;
    dataMap['keyword'] = keyword;
    dataMap['created_at'] = createdAt;
    dataMap['updated_at'] = updatedAt;
    dataMap['stock'] = stock;

    return dataMap;

  }
}