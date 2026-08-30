import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../Controller/profile_controller.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  static Color get primary => ThemeController.to.accentColor.value;

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white24;
  Color _fieldFill = Colors.white.withOpacity(.10);
  Color _avatarPlaceholderBg = Colors.white12;
  List<Color> _bgGradient = const [
    Color(0xFF081C2D),
    Color(0xFF0E3D47),
    Color(0xFF15746D),
  ];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _cardBg = Colors.white.withOpacity(.12);
      _cardBorder = Colors.white24;
      _fieldFill = Colors.white.withOpacity(.10);
      _avatarPlaceholderBg = Colors.white12;
      _bgGradient = const [
        Color(0xFF081C2D),
        Color(0xFF0E3D47),
        Color(0xFF15746D),
      ];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldFill = const Color(0xFFF1FAF8);
      _avatarPlaceholderBg = const Color(0xFFEAF6F4);
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  final ProfileController profileController = Get.find<ProfileController>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  bool isSaving = false;

  // 🟢 Worker that listens for user data changes and keeps the
  // text fields in sync — fixes the bug where fields stayed empty
  // if the profile hadn't finished loading yet when this screen opened.
  Worker? _userWorker;

  @override
  void initState() {
    super.initState();

    // Populate immediately if data is already available.
    _loadProfileData(profileController.user.value);

    // Also populate whenever user data changes (initial fetch completing
    // late, or a refresh after saving).
    _userWorker = ever(profileController.user, _loadProfileData);

    // If nothing is loaded yet, kick off a fetch so this screen doesn't
    // stay blank if it was opened before ProfileScreen finished loading.
    if (profileController.user.value == null &&
        !profileController.isLoading.value) {
      profileController.fetchProfile();
    }
  }

  void _loadProfileData(user) {
    // 🟢 The ProfileController is a permanent singleton, so its `user`
    // stream can still emit (e.g. a fetchProfile triggered from
    // ProfileScreen right after popping back to it) after this screen's
    // State — and its TextEditingControllers — have already been
    // disposed. Bail out if that's the case instead of touching a
    // disposed controller.
    if (!mounted) return;
    if (user == null) return;

    firstNameController.text = user.firstName;
    lastNameController.text = user.lastName;
    phoneController.text = user.phone;
    emailController.text = user.email;
  }

  Future<void> _saveProfile() async {
    setState(() {
      isSaving = true;
    });

    // 🟢 Call update function with image support
    final success = await profileController.updateProfileWithImage(
      firstName: firstNameController.text.trim(),
      lastName: lastNameController.text.trim(),
      phone: phoneController.text.trim(),
      email: emailController.text.trim(),
    );

    setState(() {
      isSaving = false;
    });

    if (success) {
      Get.back();
      Get.snackbar(
        'success'.tr,
        'profile_updated_successfully'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'error'.tr,
        profileController.errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            if (profileController.isLoading.value && !isSaving) {
              return Center(
                child: CircularProgressIndicator(color: primary),
              );
            }

            final user = profileController.user.value;
            final selectedImage = profileController.selectedImage.value;
            final photoVersion = profileController.photoVersion.value;

            // 🟢 Cache-busted URL so a freshly uploaded photo always shows,
            // even if the backend reuses the same filename.
            final String? photoUrl =
            (user?.safePhoto ?? "").isNotEmpty
                ? "${user!.safePhoto}${user.safePhoto.contains('?') ? '&' : '?'}v=$photoVersion"
                : null;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(
                          Icons.arrow_back_ios_new,
                          color: _onBg,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'edit_profile'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),

                  const SizedBox(height: 25),

                  /// 📸 Dynamic Profile Image with Local File / Network Picker
                  GestureDetector(
                    onTap: profileController.pickImage,
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: primary, width: 3),
                          ),
                          child: ClipOval(
                            child: SizedBox(
                              width: 120,
                              height: 120,
                              child: selectedImage != null
                                  ? Image.file(
                                selectedImage,
                                fit: BoxFit.cover,
                              )
                                  : (photoUrl != null
                                  ? Image.network(
                                photoUrl,
                                fit: BoxFit.cover,
                                // 🟢 404/failed load nahi to Red Exception nahi throw thaay
                                errorBuilder:
                                    (context, error, stackTrace) {
                                  return Container(
                                    color: _avatarPlaceholderBg,
                                    child: Icon(
                                      Icons.person,
                                      size: 60,
                                      color: _onBg,
                                    ),
                                  );
                                },
                              )
                                  : Container(
                                color: _avatarPlaceholderBg,
                                child: Icon(
                                  Icons.person,
                                  size: 60,
                                  color: _onBg,
                                ),
                              )),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// Card Form
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _cardBg,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: _cardBorder),
                    ),
                    child: Column(
                      children: [
                        _buildField(
                          controller: firstNameController,
                          hint: 'first_name'.tr,
                          icon: Icons.person_outline,
                        ),
                        _buildField(
                          controller: lastNameController,
                          hint: 'last_name'.tr,
                          icon: Icons.badge_outlined,
                        ),
                        _buildField(
                          controller: phoneController,
                          hint: 'phone_number'.tr,
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        _buildField(
                          controller: emailController,
                          hint: 'email_address'.tr,
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 15),

                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            onPressed: isSaving ? null : _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              elevation: 10,
                              shadowColor: primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: isSaving
                                ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                                : Text(
                              'save_changes'.tr,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: _fieldFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(color: _onBg),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: _onBgMuted),
          prefixIcon: Icon(icon, color: primary),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _userWorker?.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }
}