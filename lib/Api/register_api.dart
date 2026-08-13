import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../Model/register_model.dart';


class RegisterApiService {
  static const String baseUrl =
      'https://anniecabs.com/emartnew/api/v1/auth/register';

  Future<RegisterModel> registerUser({
    required String name,
    required String email,
    required String mobile,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      // 🟢 Backend stores first_name/last_name separately. Splitting the
      // single "Full Name" field here so the profile screen (which reads
      // first_name + last_name) shows the real name instead of falling
      // back to the email prefix.
      final nameParts = name.trim().split(RegExp(r'\s+'));
      final firstName = nameParts.isNotEmpty ? nameParts.first : "";
      final lastName =
      nameParts.length > 1 ? nameParts.sublist(1).join(" ") : "";

      final requestBody = {
        "first_name": firstName,
        "last_name": lastName,
        "name": name, // kept for backward compatibility if backend reads this too
        "email": email,
        "mobile": mobile,
        "password": password,
        "password_confirmation": confirmPassword,
      };

      debugPrint("=================================");
      debugPrint("REGISTER API URL: $baseUrl");
      debugPrint(
        "REGISTER REQUEST: ${jsonEncode(requestBody)}",
      );

      final response = await http
          .post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(requestBody),
      )
          .timeout(
        const Duration(seconds: 30),
      );

      debugPrint(
        "REGISTER STATUS: ${response.statusCode}",
      );

      debugPrint(
        "REGISTER RESPONSE: ${response.body}",
      );

      debugPrint("=================================");

      Map<String, dynamic> data;

      try {
        data = jsonDecode(response.body)
        as Map<String, dynamic>;
      } catch (_) {
        throw Exception(
          "Server returned invalid response",
        );
      }

      final result = RegisterModel.fromJson(data);

      // HTTP status check
      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw Exception(
          result.message.isNotEmpty
              ? result.message
              : "Registration failed (${response.statusCode})",
        );
      }

      // API status check
      if (!result.success) {
        throw Exception(
          result.message.isNotEmpty
              ? result.message
              : "Registration failed",
        );
      }

      return result;
    } catch (e) {
      debugPrint(
        "REGISTER API ERROR: $e",
      );

      rethrow;
    }
  }
}