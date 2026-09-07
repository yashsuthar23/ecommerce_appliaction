import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Api/login_api.dart';
import '../Model/login_model.dart';
import '../View/category_screen.dart';
import '../Controller/cart_controller.dart';
import '../Controller/profile_controller.dart';
import '../Controller/theme_controller.dart';
import '../Controller/language_controller.dart';
import '../Controller/notification_controller.dart';
import '../Controller/wishlist_controller.dart';
import '../Controller/local_review_store.dart';
import '../Controller/wallet_controller.dart';
import '../Controller/referral_controller.dart';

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

    // Needed so per-user local stores (wallet, referral code, etc. — see
    // local_wallet_store.dart / local_referral_store.dart) key correctly.
    // Without this, every account that logs in (as opposed to registering
    // fresh on this device) fell back to sharing the same "guest" bucket,
    // which is why different accounts were seeing the same referral code
    // and the same ₹50 balance.
    final rawId = userData["id"];
    final userId = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '');
    if (userId != null) {
      await prefs.setInt("user_id", userId);
    } else {
      await prefs.remove("user_id");
    }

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

  /// Logout only clears the current login session and local/user-specific
  /// customization. It NEVER deletes the backend account or account data.
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    // ------------------------------------------------------------
    // 1. Clear authentication/session only.
    // Backend account, orders, addresses, wishlist, etc. are untouched.
    // ------------------------------------------------------------
    await prefs.remove("token");
    await prefs.remove("access_token");
    await prefs.remove("user_name");
    await prefs.remove("user_email");
    await prefs.remove("user_id");
    await prefs.setBool("is_logged_in", false);

    // Login-screen convenience data should not carry the previous user's
    // identity into the next session.
    await prefs.remove("remember_me");
    await prefs.remove("remembered_email");

    // ------------------------------------------------------------
    // 2. Reset local app customization.
    // ------------------------------------------------------------
    if (Get.isRegistered<ThemeController>()) {
      await Get.find<ThemeController>().resetToDefault();
    }

    if (Get.isRegistered<LanguageController>()) {
      await Get.find<LanguageController>().resetToDefault();
    }

    // ------------------------------------------------------------
    // 3. Clear only in-memory/local user-session state.
    // ------------------------------------------------------------
    if (Get.isRegistered<CartController>()) {
      Get.find<CartController>().clearCart();
    }

    if (Get.isRegistered<WishlistController>()) {
      Get.find<WishlistController>().clearWishlist();
    }

    if (Get.isRegistered<NotificationController>()) {
      await Get.find<NotificationController>().resetForLogout();
    }

    if (Get.isRegistered<ProfileController>()) {
      final profile = Get.find<ProfileController>();
      profile.user.value = null;
      profile.selectedImage.value = null;
      profile.errorMessage.value = '';
    }

    // Wallet balance and referral code are cached in-memory (RxDouble/
    // RxString) after first load and only re-read from SharedPreferences
    // on controller creation — so on the SAME running app instance, the
    // next user (login or fresh register) would otherwise keep seeing the
    // previous user's code/balance until an app restart. Delete them here
    // so WalletScreen recreates them fresh, keyed to whoever logs in next.
    if (Get.isRegistered<WalletController>()) {
      Get.delete<WalletController>(force: true);
    }

    if (Get.isRegistered<ReferralController>()) {
      Get.delete<ReferralController>(force: true);
    }

    // Local reviews are device-only/user-session data in this project.
    // Remove them so another user on the same device cannot see them.
    final allKeys = prefs.getKeys().toList();
    for (final key in allKeys) {
      if (key.startsWith('local_reviews_')) {
        await prefs.remove(key);
      }
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();

    super.onClose();
  }
}
