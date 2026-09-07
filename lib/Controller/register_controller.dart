import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'wallet_controller.dart';

import '../Api/register_api.dart';
import '../Controller/profile_controller.dart';

import '../Model/register_model.dart';
import '../View/category_screen.dart';

class RegisterController extends GetxController {
  final RegisterApiService apiService = RegisterApiService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final Rxn<RegisterModel> registerData = Rxn<RegisterModel>();

  // ============================================================
  // VALIDATION HELPERS
  // ============================================================

  static bool isValidMobile(String mobile) {
    return RegExp(r'^[0-9]{10}$').hasMatch(mobile);
  }

  /// Password strength: 0.0 = empty, 1.0 = strong
  static double passwordStrengthValue(String password) {
    if (password.isEmpty) return 0.0;

    int score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$&*~%^()_\-+=]').hasMatch(password)) score++;

    return score / 5;
  }

  static String passwordStrengthLabel(double value) {
    if (value <= 0) return "";
    if (value <= 0.4) return "Weak";
    if (value <= 0.7) return "Medium";
    return "Strong";
  }

  // ============================================================
  // REGISTER USER
  // ============================================================

  Future<void> registerUser() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final name = nameController.text.trim();
      final email = emailController.text.trim();
      final mobile = mobileController.text.trim();
      final password = passwordController.text.trim();
      final confirmPassword = confirmPasswordController.text.trim();

      // ========================================================
      // VALIDATION
      // ========================================================

      if (name.isEmpty) {
        _showError("Please enter full name");
        return;
      }

      if (mobile.isEmpty) {
        _showError("Please enter phone number");
        return;
      }

      if (!isValidMobile(mobile)) {
        _showError("Please enter a valid 10-digit mobile number");
        return;
      }

      if (email.isEmpty) {
        _showError("Please enter email");
        return;
      }

      if (!GetUtils.isEmail(email)) {
        _showError("Please enter a valid email");
        return;
      }

      if (password.isEmpty) {
        _showError("Please enter password");
        return;
      }

      if (confirmPassword.isEmpty) {
        _showError("Please confirm password");
        return;
      }

      if (password != confirmPassword) {
        _showError("Passwords do not match");
        return;
      }

      // ========================================================
      // API CALL
      // ========================================================

      final response = await apiService.registerUser(
        name: name,
        email: email,
        mobile: mobile,
        password: password,
        confirmPassword: confirmPassword,
      );

      registerData.value = response as RegisterModel?;

      // ========================================================
      // API SUCCESS
      // ========================================================

      if (response.success) {
        Get.snackbar(
          "Success",
          response.message.isNotEmpty
              ? response.message
              : "Registration successful",
          backgroundColor: Colors.green,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        // 1. Save local preferences (Token + Name) BEFORE clearing fields
        await _saveRegisteredUser(name, email);
        await _creditSignupBonus();

        // 2. 🟢 The /auth/register endpoint accepts first_name/last_name/
        // mobile but doesn't persist them (confirmed: its own response
        // returns them as null, and the profile fetch right after shows
        // the same). Push the values the user just typed through the
        // profile-update endpoint, which does save them, so the profile
        // isn't left blank. This also refetches the profile internally
        // on success, so no separate fetchProfile() call is needed here.
        await _syncProfileAfterRegister(name: name, mobile: mobile, email: email);

        // 3. Clear text fields
        _clearFields();

        // 4. Navigate to main flow
        // 4. Navigate to main flow
        Get.offAll(() => const CategoryScreen(isNewRegistration: true));
      } else {
        _showError(
          response.message.isNotEmpty
              ? response.message
              : "Registration failed",
        );
      }
    } catch (e) {
      debugPrint("REGISTER CONTROLLER ERROR: $e");
      _showError(_cleanErrorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  // ============================================================
  // SYNC NAME / PHONE INTO PROFILE (workaround for register endpoint
  // not persisting them — see comment above the call site)
  // ============================================================

  Future<void> _syncProfileAfterRegister({
    required String name,
    required String mobile,
    required String email,
  }) async {
    try {
      final parts = name.trim().split(RegExp(r'\s+'));
      final firstName = parts.isNotEmpty ? parts.first : '';
      final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

      final profileCtrl = Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController(), permanent: true);

      await profileCtrl.updateProfile(
        firstName: firstName,
        lastName: lastName,
        phone: mobile,
        email: email,
      );
    } catch (e) {
      debugPrint("PROFILE SYNC AFTER REGISTER ERROR => $e");
      // Non-fatal: registration itself already succeeded. Worst case the
      // user edits their profile manually afterwards.
    }
  }

  // ============================================================
  // SAVE USER DATA
  // ============================================================

  Future<void> _saveRegisteredUser(String name, String email) async {
    final prefs = await SharedPreferences.getInstance();

    // User Name & Email
    await prefs.setString("user_name", name);
    await prefs.setString("user_email", email);

    // User ID
    final userData = registerData.value?.data;

    if (userData is Map<String, dynamic>) {
      if (userData['id'] != null) {
        await prefs.setInt("user_id", userData['id']);
      }
    }

    // Token
    final token = registerData.value?.token;

    if (token != null && token.isNotEmpty) {
      await prefs.setString("token", token);
    }

    // Remember email
    await prefs.setBool("remember_me", true);
    await prefs.setString("remembered_email", email);
  }

  // ============================================================
  // SIGNUP BONUS (local wallet — no backend endpoint yet)
  // ============================================================

  Future<void> _creditSignupBonus() async {
    try {
      final WalletController wallet = Get.isRegistered<WalletController>()
          ? Get.find<WalletController>()
          : Get.put(WalletController(), permanent: true);
      await wallet.credit(50.0, "Welcome bonus");
    } catch (e) {
      debugPrint("Signup bonus credit error => $e");
    }
  }

  // ============================================================
  // CLEAR FIELDS
  // ============================================================

  void _clearFields() {
    nameController.clear();
    emailController.clear();
    mobileController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
  }

  // ============================================================
  // ERROR SNACKBAR
  // ============================================================

  void _showError(String message) {
    Get.snackbar(
      "Registration Failed",
      message,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 4),
    );
  }

  // ============================================================
  // CLEAN ERROR MESSAGE
  // ============================================================

  String _cleanErrorMessage(dynamic error) {
    final message = error.toString();

    if (message.contains("SocketException")) {
      return "No internet connection.";
    }

    if (message.contains("TimeoutException")) {
      return "Server took too long to respond.";
    }

    return message.replaceFirst("Exception: ", "");
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.onClose();
  }
}