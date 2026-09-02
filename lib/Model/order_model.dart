class OrderModel {
  OrderModel({required this.status, required this.data});

  final bool? status;
  final List<Datum> data;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      status: json["status"],
      data: json["data"] is List
          ? List<Datum>.from(
        (json["data"] as List).map(
              (x) => Datum.fromJson(x as Map<String, dynamic>),
        ),
      )
          : [],
    );
  }
}

class Datum {
  Datum({
    required this.id,
    required this.userId,
    required this.cart,
    required this.currencySign,
    required this.currencyValue,
    required this.discount,
    required this.shipping,
    required this.paymentMethod,
    required this.txnid,
    required this.tax,
    required this.chargeId,
    required this.transactionNumber,
    required this.orderStatus,
    required this.shippingInfo,
    required this.billingInfo,
    required this.paymentStatus,
    required this.createdAt,
    required this.updatedAt,
    required this.statePrice,
    required this.orderState,
    this.walletAmount, // 🆕
  });

  final int? id;
  final int? userId;
  final Cart? cart;
  final String? currencySign;
  final String? currencyValue;
  final String? discount;
  final Shipping? shipping;
  final String? paymentMethod;
  final dynamic txnid;
  final int? tax;
  final dynamic chargeId;
  final dynamic transactionNumber;
  final String? orderStatus;
  final ShippingInfo? shippingInfo;
  final BillingInfo? billingInfo;
  final String? paymentStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? statePrice;
  final OrderState? orderState;

  // 🆕 How much of this order was paid using the user's wallet balance.
  // Backend key assumed to be "wallet_amount" — adjust to match your API
  // if it uses a different key (e.g. "wallet_redeemed", "wallet_used").
  // Null/absent is treated as "no wallet used" everywhere this is read.
  final double? walletAmount;

  factory Datum.fromJson(Map<String, dynamic> json) {
    return Datum(
      id: json["id"],
      userId: json["user_id"],
      cart: json["cart"] is Map<String, dynamic>
          ? Cart.fromJson(json["cart"])
          : null,

      currencySign: json["currency_sign"],
      currencyValue: json["currency_value"],
      discount: json["discount"],
      shipping: json["shipping"] is Map<String, dynamic>
          ? Shipping.fromJson(json["shipping"])
          : null,
      paymentMethod: json["payment_method"],
      txnid: json["txnid"],
      tax: json["tax"],
      chargeId: json["charge_id"],
      transactionNumber: json["transaction_number"],
      orderStatus: json["order_status"],
      shippingInfo: json["shipping_info"] is Map<String, dynamic>
          ? ShippingInfo.fromJson(json["shipping_info"])
          : null,
      billingInfo: json["billing_info"] is Map<String, dynamic>
          ? BillingInfo.fromJson(json["billing_info"])
          : null,
      paymentStatus: json["payment_status"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
      statePrice: json["state_price"],
      orderState: json["state"] is Map<String, dynamic>
          ? OrderState.fromJson(json["state"])
          : null,
      // 🆕 Accepts either a numeric or string value from the API
      // (mirrors how `discount` is handled loosely elsewhere).
      walletAmount: json["wallet_amount"] != null
          ? double.tryParse(json["wallet_amount"].toString())
          : null,
    );
  }
}

class BillingInfo {
  BillingInfo({
    this.billFirstName,
    this.billLastName,
    this.billEmail,
    this.billPhone,
    this.billAddress1,
    this.billZip,
    this.billCity,
    this.billCountry,
  });

  final String? billFirstName;
  final String? billLastName;
  final String? billEmail;
  final String? billPhone;
  final String? billAddress1;
  final String? billZip;
  final String? billCity;
  final String? billCountry;

  factory BillingInfo.fromJson(Map<String, dynamic> json) {
    return BillingInfo(
      billFirstName: json["bill_first_name"],
      billLastName: json["bill_last_name"],
      billEmail: json["bill_email"],
      billPhone: json["bill_phone"],
      billAddress1: json["bill_address1"],
      billZip: json["bill_zip"],
      billCity: json["bill_city"],
      billCountry: json["bill_country"],
    );
  }
}

class Cart {
  final Map<String, CartItem> items;

  Cart({required this.items});

  factory Cart.fromJson(Map<String, dynamic> json) {
    final Map<String, CartItem> items = {};
    json.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        try {
          items[key] = CartItem.fromJson(value);
        } catch (e) {
          print("Cart item parse error for $key: $e");
        }
      }
    });
    return Cart(items: items);
  }
}

class CartItem {
  CartItem({
    required this.optionsId,
    this.attribute,
    this.attributePrice,
    this.name,
    this.slug,
    this.qty,
    this.price,
    this.mainPrice,
    this.gstRate = 18.0,
    this.photo,
    this.itemType,
    this.itemLN,
    this.itemLK,
  });

  final List<int> optionsId;
  final Attribute? attribute;
  final int? attributePrice;
  final String? name;
  final String? slug;
  final int? qty;
  final double? price;
  final double? mainPrice;
  final double gstRate;
  final String? photo;
  final String? itemType;
  final dynamic itemLN;
  final dynamic itemLK;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      optionsId: json["options_id"] is List
          ? List<int>.from(
        json["options_id"]!.map((x) => int.tryParse(x.toString()) ?? 0),
      )
          : [],
      attribute: json["attribute"] is Map<String, dynamic>
          ? Attribute.fromJson(json["attribute"])
          : null,
      attributePrice: json["attribute_price"] is int
          ? json["attribute_price"]
          : int.tryParse(json["attribute_price"].toString()),
      name: json["name"],
      slug: json["slug"],
      qty: json["qty"] is int
          ? json["qty"]
          : int.tryParse(json["qty"].toString()),
      price: json["price"]?.toDouble(),
      gstRate: double.tryParse((json["gst_rate"] ?? json["tax_rate"] ?? json["gst_percentage"] ?? 18).toString()) ?? 18.0,
      mainPrice: json["main_price"]?.toDouble(),
      photo: json["photo"],
      itemType: json["item_type"],
      itemLN: json["item_l_n"],
      itemLK: json["item_l_k"],
    );
  }
}

class Attribute {
  Attribute({
    required this.names,
    required this.optionName,
    required this.optionPrice,
  });

  final List<String> names;
  final List<String> optionName;
  final List<int> optionPrice;

  factory Attribute.fromJson(Map<String, dynamic> json) {
    return Attribute(
      names: json["names"] is List
          ? List<String>.from(json["names"]!.map((x) => x.toString()))
          : [],
      optionName: json["option_name"] is List
          ? List<String>.from(json["option_name"]!.map((x) => x.toString()))
          : [],
      optionPrice: json["option_price"] is List
          ? List<int>.from(
        json["option_price"]!.map((x) => int.tryParse(x.toString()) ?? 0),
      )
          : [],
    );
  }
}

class Shipping {
  Shipping({
    this.id,
    this.title,
    this.price,
    this.minimumPrice,
    this.isCondition,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String? title;
  final int? price;
  final int? minimumPrice;
  final int? isCondition;
  final int? status;
  final dynamic createdAt;
  final dynamic updatedAt;

  factory Shipping.fromJson(Map<String, dynamic> json) => Shipping(
    id: json["id"],
    title: json["title"],
    price: json["price"],
    minimumPrice: json["minimum_price"],
    isCondition: json["is_condition"],
    status: json["status"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
  );
}

class ShippingInfo {
  ShippingInfo({
    this.shipFirstName,
    this.shipLastName,
    this.shipEmail,
    this.shipPhone,
    this.shipAddress1,
    this.shipZip,
    this.shipCity,
    this.shipCountry,
  });

  final String? shipFirstName;
  final String? shipLastName;
  final String? shipEmail;
  final String? shipPhone;
  final String? shipAddress1;
  final String? shipZip;
  final String? shipCity;
  final String? shipCountry;

  factory ShippingInfo.fromJson(Map<String, dynamic> json) => ShippingInfo(
    shipFirstName: json["ship_first_name"],
    shipLastName: json["ship_last_name"],
    shipEmail: json["ship_email"],
    shipPhone: json["ship_phone"],
    shipAddress1: json["ship_address1"],
    shipZip: json["ship_zip"],
    shipCity: json["ship_city"],
    shipCountry: json["ship_country"],
  );
}

class OrderState {
  OrderState({this.id, this.name, this.price, this.status, this.type});

  final int? id;
  final String? name;
  final int? price;
  final int? status;
  final String? type;

  factory OrderState.fromJson(Map<String, dynamic> json) => OrderState(
    id: json["id"],
    name: json["name"],
    price: json["price"],
    status: json["status"],
    type: json["type"],
  );
}