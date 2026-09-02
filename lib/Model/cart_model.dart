class CartModel {
  final bool status;
  final int count;
  final List<CartItem> data;
  final double? shippingCharge;

  CartModel({
    required this.status,
    required this.count,
    required this.data,
    this.shippingCharge,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      status: json["status"] ?? false,
      count: json["count"] ?? 0,
      shippingCharge: double.tryParse((json["shipping_charge"] ?? json["delivery_charge"] ?? json["shipping_cost"] ?? "").toString()),
      data: json["data"] == null
          ? []
          : List<CartItem>.from(
        json["data"].map((x) => CartItem.fromJson(x)),
      ),
    );
  }
}

class CartItem {
  final int cartId;
  final int qty;
  final int itemId;
  final String name;
  final String slug;
  final String photo;
  final double discountPrice;
  final double previousPrice;
  final double gstRate;
  final List<Attribute> attributes;

  CartItem({
    required this.cartId,
    required this.qty,
    required this.itemId,
    required this.name,
    required this.slug,
    required this.photo,
    required this.discountPrice,
    required this.previousPrice,
    this.gstRate = 18.0,
    required this.attributes,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartId: json["cart_id"] ?? 0,
      qty: json["qty"] ?? 0,
      itemId: json["item_id"] ?? 0,
      name: json["name"] ?? "",
      slug: json["slug"] ?? "",
      photo: json["photo"] ?? "",
      discountPrice:
      double.tryParse(json["discount_price"].toString()) ?? 0.0,
      previousPrice:
      double.tryParse(json["previous_price"].toString()) ?? 0.0,
      gstRate: double.tryParse((json["gst_rate"] ?? json["tax_rate"] ?? json["gst_percentage"] ?? 18).toString()) ?? 18.0,
      attributes: json["attributes"] == null
          ? []
          : List<Attribute>.from(
        json["attributes"].map((x) => Attribute.fromJson(x)),
      ),
    );
  }
}

class Attribute {
  final int id;
  final int itemId;
  final String name;
  final String keyword;
  final List<Option> options;

  Attribute({
    required this.id,
    required this.itemId,
    required this.name,
    required this.keyword,
    required this.options,
  });

  factory Attribute.fromJson(Map<String, dynamic> json) {
    return Attribute(
      id: json["id"] ?? 0,
      itemId: json["item_id"] ?? 0,
      name: json["name"] ?? "",
      keyword: json["keyword"] ?? "",
      options: json["options"] == null
          ? []
          : List<Option>.from(
        json["options"].map((x) => Option.fromJson(x)),
      ),
    );
  }
}

class Option {
  final int id;
  final int attributeId;
  final String name;
  final double price;
  final String keyword;
  final String stock;

  Option({
    required this.id,
    required this.attributeId,
    required this.name,
    required this.price,
    required this.keyword,
    required this.stock,
  });

  factory Option.fromJson(Map<String, dynamic> json) {
    return Option(
      id: json["id"] ?? 0,
      attributeId: json["attribute_id"] ?? 0,
      name: json["name"] ?? "",
      price: double.tryParse(json["price"].toString()) ?? 0.0,
      keyword: json["keyword"] ?? "",
      stock: json["stock"] ?? "",
    );
  }
}