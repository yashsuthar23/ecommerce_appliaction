import 'package:dio/dio.dart';

class LoginApi {
  final Dio dio = Dio();

  LoginApi() {
    dio.options.baseUrl = "https://anniecabs.com/emartnew/api/v1/";
    dio.options.connectTimeout = const Duration(seconds: 10);
    dio.options.receiveTimeout = const Duration(seconds: 10);

    dio.options.headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

        dio.options.validateStatus = (status) => status != null && status < 500;
  }

  Future<Response> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        "auth/login",           //  Short endpoint (baseUrl already set)
        data: {
          "email": email,
          "password": password,
        },
      );

      print("✅ API Success: ${response.statusCode}");
      return response;
    } on DioException catch (e) {
      print("❌ Dio Error: ${e.message}");
      print("❌ Response Data: ${e.response?.data}");

      if (e.type == DioExceptionType.connectionError) {
        throw Exception("Connection error. Check internet or CORS on server.");
      }

      throw Exception(
          e.response?.data?['message'] ??
              e.response?.data ??
              "Login Failed"
      );
    } catch (e) {
      print("❌ Unknown Error: $e");
      throw Exception("Something went wrong");
    }
  }
}