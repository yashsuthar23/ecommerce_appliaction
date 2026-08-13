class LoginModel {
  final bool status;
  final String message;
  final UserData? data;

  LoginModel({
    required this.status,
    required this.message,
    this.data,
  });

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? UserData.fromJson(json['data']) : null,
    );
  }
}

class UserData {
  final int id;
  final String? name;
  final String email;
  final String phone;
  final String photo;
  final String token;

  UserData({
    required this.id,
    this.name,
    required this.email,
    required this.phone,
    required this.photo,
    required this.token,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? 0,
      name: json['name'],
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      photo: json['photo'] ?? '',
      token: json['token'] ?? json['access_token'] ?? '',
    );
  }
}