class RegisterModel {
  final bool success;
  final String message;
  final dynamic data;
  final String? token;

  RegisterModel({
    required this.success,
    required this.message,
    this.data,
    this.token,
  });

  factory RegisterModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return RegisterModel(
      success: json['status'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'],
      token: json['token']?.toString(),
    );
  }
}