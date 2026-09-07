import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/profile_model.dart';

class ProfileApi {
  static const String baseUrl = "https://anniecabs.com/emartnew/api/v1";

  /// Common headers builder (with auth token)
  static Future<Map<String, String>> _authHeaders({bool isJson = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    return {
      if (isJson) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Returns true if the stored token is missing/empty.
  static Future<bool> _hasNoToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return token.isEmpty;
  }

  /// Detects the "backend redirected to an HTML login page" case that
  /// happens when the token is missing/expired. Guards jsonDecode from
  /// throwing FormatException on `<!DOCTYPE html>...`.
  static bool _isHtmlResponse(http.Response response) {
    final contentType = response.headers['content-type'] ?? '';
    final looksLikeHtml = response.body.trimLeft().startsWith('<');
    return !contentType.contains('application/json') || looksLikeHtml;
  }

  /// Profile fetch karva mate
  static Future<ProfileModel?> getProfile() async {
    try {
      if (await _hasNoToken()) {
        print("PROFILE API: no token found — user not logged in");
        return null;
      }

      final headers = await _authHeaders();

      final response = await http.get(
        Uri.parse('$baseUrl/user/profile'),
        headers: headers,
      );

      print("PROFILE STATUS => ${response.statusCode}");
      print("PROFILE BODY => ${response.body}");

      if (_isHtmlResponse(response)) {
        print("PROFILE API: got non-JSON response (likely auth redirect / expired session)");
        return null;
      }

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return ProfileModel.fromJson(responseData);
      }

      print("PROFILE API: unexpected status ${response.statusCode}");
      return null;
    } catch (e) {
      print("PROFILE API ERROR: $e");
      return null;
    }
  }

  /// Profile update standard text fields mate (no image)
  ///
  /// NOTE: endpoint confirmed via Postman collection -> `POST /api/v1/user/update`.
  /// `$baseUrl/user/profile` is GET-only (405) and `$baseUrl/user/update-profile`
  /// doesn't exist (404) — both were tried and ruled out.
  static Future<Map<String, dynamic>> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
  }) async {
    try {
      if (await _hasNoToken()) {
        return {
          "success": false,
          "message": "Session expired. Please log in again.",
        };
      }

      final headers = await _authHeaders();

      final response = await http.post(
        Uri.parse('$baseUrl/user/update'),
        headers: headers,
        body: jsonEncode({
          'first_name': firstName,
          'last_name': lastName,
          'phone': phone,
          'email': email,
        }),
      );

      print("UPDATE PROFILE (no image) STATUS => ${response.statusCode}");
      print("UPDATE PROFILE (no image) BODY => ${response.body}");

      if (_isHtmlResponse(response)) {
        return {
          "success": false,
          "message": "Session expired. Please log in again.",
        };
      }

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Updated successfully",
        };
      }
      return {
        "success": false,
        "message": data["message"] ?? "Update failed",
      };
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  /// 🟢 Password change karva mate.
  ///
  /// NOTE: endpoint + field names follow this API's `/user/...` route
  /// style and the usual Laravel change-password convention
  /// (old_password / new_password / new_password_confirmation).
  /// This wasn't in the Postman collection used for `updateProfile`,
  /// so double check the exact route/field names against the real
  /// backend and adjust here if needed — the UI (ChangePasswordScreen)
  /// won't need to change either way.
  static Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      if (await _hasNoToken()) {
        return {
          "success": false,
          "message": "Session expired. Please log in again.",
        };
      }

      final headers = await _authHeaders();

      final response = await http.post(
        Uri.parse('$baseUrl/user/change-password'),
        headers: headers,
        body: jsonEncode({
          'old_password': oldPassword,
          'new_password': newPassword,
          'new_password_confirmation': newPassword,
        }),
      );

      print("CHANGE PASSWORD STATUS => ${response.statusCode}");
      print("CHANGE PASSWORD BODY => ${response.body}");

      if (_isHtmlResponse(response)) {
        return {
          "success": false,
          "message": "Session expired. Please log in again.",
        };
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Password changed successfully",
        };
      }

      return {
        "success": false,
        "message": data["message"] ?? "Failed to change password",
      };
    } catch (e) {
      print("CHANGE PASSWORD ERROR: $e");
      return {"success": false, "message": e.toString()};
    }
  }

  /// 🟢 Copies the picked file to a new temp file with a clean, safe
  /// filename (no spaces or special characters). This works around the
  /// backend failing to save files whose original name contains a space
  /// (e.g. "aadhar card.jpg" → 404 after upload), without needing any
  /// backend access.
  static Future<File> _sanitizedCopy(File original) async {
    final ext = original.path.contains('.')
        ? original.path.split('.').last
        : 'jpg';
    final safeName = 'photo_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final newPath = '${Directory.systemTemp.path}${Platform.pathSeparator}$safeName';
    return original.copy(newPath);
  }

  /// 🟢 Profile update WITH Image File (Multipart Upload)
  static Future<Map<String, dynamic>> updateProfileWithImage({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    File? imageFile,
  }) async {
    try {
      if (await _hasNoToken()) {
        return {
          "success": false,
          "message": "Session expired. Please log in again.",
        };
      }

      final headers = await _authHeaders(isJson: false);

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/user/update'),
      );

      request.headers.addAll(headers);

      // Text Fields
      request.fields['first_name'] = firstName;
      request.fields['last_name'] = lastName;
      request.fields['phone'] = phone;
      request.fields['email'] = email;

      // Image file attach karo (jo select kareli hoy to)
      if (imageFile != null) {
        final safeFile = await _sanitizedCopy(imageFile);
        print("SANITIZED UPLOAD FILENAME => ${safeFile.path}");
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            safeFile.path,
          ),
        );
      }

      // API Request send karo
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print("UPDATE PROFILE STATUS => ${response.statusCode}");
      print("UPDATE PROFILE RESPONSE => ${response.body}");

      if (_isHtmlResponse(response)) {
        return {
          "success": false,
          "message": "Session expired. Please log in again.",
        };
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Profile updated successfully!",
        };
      }
      return {
        "success": false,
        "message": data["message"] ?? "Update failed",
      };
    } catch (e) {
      print("UPDATE PROFILE ERROR: $e");
      return {"success": false, "message": e.toString()};
    }
  }
}