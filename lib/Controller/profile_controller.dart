import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Api/profile_api.dart';
import '../Model/profile_model.dart';
import '../View/login_screen.dart';

class ProfileController extends GetxController {
  final RxBool isLoading = false.obs;
  final Rxn<UserData> user = Rxn<UserData>();
  final RxString errorMessage = "".obs;

  // 📸 Image picker variables
  final Rxn<File> selectedImage = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  // 🟢 Bumped every time a save succeeds, so widgets showing the network
  // photo can append it as a cache-busting query param and force a
  // refetch even if the backend reuses the same filename.
  final RxInt photoVersion = 0.obs;

  static const String _sessionExpiredMessage =
      "Session expired. Please log in again.";

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  /// Profile fetch karva mate
  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = "";

      final response = await ProfileApi.getProfile();

      if (response != null && response.status && response.data != null) {
        user.value = response.data;
        print("PROFILE LOADED => ${user.value?.fullName}");
        print(
          "PROFILE FIELDS => first:'${user.value?.firstName}' last:'${user.value?.lastName}' phone:'${user.value?.phone}' photo:'${user.value?.photo}'",
        );
        return;
      }

      // response == null covers: no token, HTML/redirect response,
      // network error, or a non-200 status — all treated as "not
      // authenticated" rather than a generic load failure.
      user.value = null;
      errorMessage.value = response?.message ?? _sessionExpiredMessage;

      if (response == null) {
        await _handleSessionExpired();
      }
    } catch (e) {
      user.value = null;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Clears the stale token and routes back to login — but only when
  /// there truly is no token, so a transient network/server error
  /// doesn't wrongly log the user out.
  Future<void> _handleSessionExpired() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    if (token.isEmpty) {
      await prefs.remove('token');
      await prefs.setBool('is_logged_in', false);
      Get.offAll(() => const LoginPage(isLogin: true));
    }
  }

  /// Gallery mathi image select karva mate
  Future<void> pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Dynamic compression
      );

      if (pickedFile != null) {
        selectedImage.value = File(pickedFile.path);
      }
    } catch (e) {
      Get.snackbar('error'.tr, 'failed_to_pick_image'.trParams({'error': '$e'}));
    }
  }

  /// Profile update without image
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
  }) async {
    isLoading.value = true;

    final result = await ProfileApi.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      email: email,
    );

    if (result["success"] == true) {
      // Local image ne immediately clear na karo.
      // Backend new photo URL return karto nathi,
      // etle local selected image temporary display karishu.

      await fetchProfile();

      photoVersion.value++;

      isLoading.value = false;
      return true;
    }
    errorMessage.value = result["message"] ?? "Failed to update profile";
    isLoading.value = false;

    if (errorMessage.value == _sessionExpiredMessage) {
      await _handleSessionExpired();
    }
    return false;
  }

  /// 🟢 Profile update WITH Image upload
  Future<bool> updateProfileWithImage({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
  }) async {
    isLoading.value = true;

    final result = await ProfileApi.updateProfileWithImage(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      email: email,
      imageFile: selectedImage.value,
    );

    if (result["success"] == true) {
      selectedImage.value = null; // Clear picked image state
      await fetchProfile(); // Re-fetch profile data
      photoVersion.value++; // Force network image to bypass cache
      isLoading.value = false;
      return true;
    }

    errorMessage.value = result["message"] ?? "Failed to update profile";
    isLoading.value = false;

    if (errorMessage.value == _sessionExpiredMessage) {
      await _handleSessionExpired();
    }
    return false;
  }

  Future<void> refreshProfile() async {
    await fetchProfile();
  }

  void clearProfile() {
    user.value = null;
    selectedImage.value = null;
    errorMessage.value = "";
  }
}