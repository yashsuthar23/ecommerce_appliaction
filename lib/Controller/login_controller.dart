import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/login_api.dart';
import '../model/login_model.dart';
import '../View/category_screen.dart';
import '../Controller/cart_controller.dart';
import '../Controller/profile_controller.dart';

class LoginController extends GetxController {
  final LoginApi api = LoginApi();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final RxBool isLoading = false.obs;

  // ============================================================
  // REMEMBER ME
  // ============================================================
  final RxBool rememberMe = false.obs;

  LoginModel? loginModel;

  @override
  void onInit() {
    super.onInit();
    _loadRememberedEmail();
  }

  // ============================================================
  // LOAD REMEMBERED EMAIL (auto-fill)
  // ============================================================

  Future<void> _loadRememberedEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final bool remembered = prefs.getBool("remember_me") ?? false;

      if (remembered) {
        final String savedEmail = prefs.getString("remembered_email") ?? "";
        emailController.text = savedEmail;
        rememberMe.value = true;
      }
    } catch (e) {
      debugPrint("Remembered email load error => $e");
    }
  }

  // ============================================================
  // SAVE / CLEAR REMEMBER ME
  // ============================================================

  Future<void> _handleRememberMe(String email) async {
    final prefs = await SharedPreferences.getInstance();

    if (rememberMe.value) {
      await prefs.setBool("remember_me", true);
      await prefs.setString("remembered_email", email);
    } else {
      await prefs.setBool("remember_me", false);
      await prefs.remove("remembered_email");
    }
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<void> login() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      final response = await api.login(email: email, password: password);

      debugPrint("Login Response => ${response.data}");

      final data = response.data;

      final bool success = data['success'] == true || data['status'] == true;

      if (!success) {
        Get.snackbar(
          "Login Failed",
          data['message'] ?? "Invalid Email or Password",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      loginModel = LoginModel.fromJson(data);

      final String? token = _extractToken(data);

      if (token == null || token.isEmpty) {
        Get.snackbar(
          "Login Failed",
          "Login token was not received from server.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // SAVE LOGIN SESSION
      await _saveUserData(data, token);

      // SAVE / CLEAR REMEMBER ME
      await _handleRememberMe(email);

      // REFETCH USER PROFILE DATA FOR PROFILE SCREEN
      // 🟢 permanent: true so this matches the singleton created by
      // RegisterController / ProfileScreen — otherwise whichever of the
      // three creates it first can get silently replaced later by a
      // non-permanent Get.put() elsewhere, losing the fetched data.
      if (Get.isRegistered<ProfileController>()) {
        await Get.find<ProfileController>().fetchProfile();
      } else {
        final profileCtrl = Get.put(ProfileController(), permanent: true);
        await profileCtrl.fetchProfile();
      }

      // CLEAR OLD CART
      if (Get.isRegistered<CartController>()) {
        Get.find<CartController>().clearCart();
      }

      // CLOSE AUTOFILL
      TextInput.finishAutofillContext();

      Get.snackbar(
        "Success",
        data['message'] ?? "Login Successful",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // GO TO HOME
      Get.offAll(() => const CategoryScreen());
    } catch (e) {
      debugPrint("Login Error => $e");

      Get.snackbar(
        "Error",
        "Unable to login. Please check your internet connection.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // EXTRACT TOKEN
  // ============================================================

  String? _extractToken(dynamic responseData) {
    try {
      if (responseData is Map<String, dynamic>) {
        final dynamic token =
            responseData['token'] ??
            responseData['data']?['token'] ??
            responseData['access_token'] ??
            responseData['authorization']?['token'];

        if (token != null) {
          return token.toString();
        }
      }
    } catch (e) {
      debugPrint("Token extraction error => $e");
    }

    return null;
  }

  // ============================================================
  // SAVE USER SESSION
  // ============================================================

  Future<void> _saveUserData(Map<String, dynamic> data, String token) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("token", token);

    final userData = data["data"] is Map
        ? data["data"]
        : data["user"] is Map
        ? data["user"]
        : <String, dynamic>{};

    await prefs.setString(
      "user_name",
      userData["name"]?.toString() ??
          "${userData['first_name'] ?? ''} ${userData['last_name'] ?? ''}"
              .trim(),
    );

    await prefs.setString("user_email", userData["email"]?.toString() ?? "");

    await prefs.setBool("is_logged_in", true);
  }

  // ============================================================
  // GET TOKEN
  // ============================================================

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString("token");
  }

  // ============================================================
  // CHECK LOGIN
  // ============================================================

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    return token != null && token.isNotEmpty;
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("token");
    await prefs.remove("user_name");
    await prefs.remove("user_email");
    await prefs.setBool("is_logged_in", false);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    super.onClose();
  }
}
