class ProfileModel {
  final bool status;
  final String message;
  final UserData? data;

  ProfileModel({
    required this.status,
    required this.message,
    this.data,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      status: json["status"] ?? false,
      message: json["message"] ?? "",
      data: json["data"] != null ? UserData.fromJson(json["data"]) : null,
    );
  }
}

class UserData {
  final int id;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String photo;

  final String? shipAddress1;
  final String? shipAddress2;
  final String? shipZip;
  final String? shipCity;
  final String? shipCountry;

  final String? billAddress1;
  final String? billAddress2;
  final String? billZip;
  final String? billCity;
  final String? billCountry;

  final int? emailVerify;

  UserData({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.photo,
    this.shipAddress1,
    this.shipAddress2,
    this.shipZip,
    this.shipCity,
    this.shipCountry,
    this.billAddress1,
    this.billAddress2,
    this.billZip,
    this.billCity,
    this.billCountry,
    this.emailVerify,
  });

  // Dynamic Full Name Handler
  String get fullName {
    final combined = "$firstName $lastName".trim();
    if (combined.isNotEmpty) {
      return combined;
    }
    if (email.isNotEmpty && email.contains('@')) {
      return email.split('@').first;
    }
    return "User";
  }

  /// 🟢 Encoded, safe-to-load version of [photo].
  ///
  /// Server-stored filenames sometimes contain spaces (e.g. an uploaded
  /// file named "aadhar card.jpg" keeps its original name), which produces
  /// an invalid URL like ".../images/1785299726_aadhar card.jpg".
  /// `Image.network` fails silently on that and falls back to the
  /// error/placeholder icon. This getter percent-encodes spaces (and any
  /// other unsafe characters) so the URL is always valid, without
  /// double-encoding characters that are already valid in a URI.
  String get safePhoto {
    if (photo.isEmpty) return photo;
    try {
      final uri = Uri.parse(photo);
      final encodedSegments = uri.pathSegments
          .map((segment) => Uri.encodeComponent(segment))
          .toList();
      return uri.replace(pathSegments: encodedSegments).toString();
    } catch (_) {
      // Fallback: just escape spaces, the most common offender.
      return photo.replaceAll(' ', '%20');
    }
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json["id"] ?? 0,
      firstName: json["first_name"]?.toString() ?? json["firstName"]?.toString() ?? json["name"]?.toString() ?? "",
      lastName: json["last_name"]?.toString() ?? json["lastName"]?.toString() ?? "",
      phone: json["phone"]?.toString() ?? "",
      email: json["email"]?.toString() ?? "",
      photo: json["photo"]?.toString() ?? json["profile_image"]?.toString() ?? "",
      shipAddress1: json["ship_address1"]?.toString(),
      shipAddress2: json["ship_address2"]?.toString(),
      shipZip: json["ship_zip"]?.toString(),
      shipCity: json["ship_city"]?.toString(),
      shipCountry: json["ship_country"]?.toString(),
      billAddress1: json["bill_address1"]?.toString(),
      billAddress2: json["bill_address2"]?.toString(),
      billZip: json["bill_zip"]?.toString(),
      billCity: json["bill_city"]?.toString(),
      billCountry: json["bill_country"]?.toString(),
      emailVerify: json["email_verify"],
    );
  }
}