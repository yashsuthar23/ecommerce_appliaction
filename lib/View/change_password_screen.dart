import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Api/profile_api.dart';
import '../Controller/theme_controller.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  /// App's current accent color (Settings > Theme), so this screen
  /// stays in sync with whatever color the user picked instead of
  /// always showing the original hardcoded teal.
  Color get primary => ThemeController.to.accentColor.value;

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white.withOpacity(.15);
  Color _fieldFill = Colors.white.withOpacity(.10);
  List<Color> _bgGradient = const [
    Color(0xFF071C36),
    Color(0xFF0F4F4A),
    Color(0xFF1A7D73),
  ];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _cardBg = Colors.white.withOpacity(.12);
      _cardBorder = Colors.white.withOpacity(.15);
      _fieldFill = Colors.white.withOpacity(.10);
      _bgGradient = const [
        Color(0xFF071C36),
        Color(0xFF0F4F4A),
        Color(0xFF1A7D73),
      ];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldFill = const Color(0xFFF1FAF8);
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool oldVisible = false;
  bool newVisible = false;
  bool confirmVisible = false;

  bool _isSubmitting = false;

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate() || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    final result = await ProfileApi.changePassword(
      oldPassword: oldPasswordController.text,
      newPassword: newPasswordController.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success'] == true) {
      Get.snackbar(
        'success'.tr,
        'password_changed_successfully'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      Navigator.pop(context);
    } else {
      Get.snackbar(
        'error'.tr,
        (result['message'] as String?) ?? 'something_went_wrong'.tr,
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
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _bgGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// Background circles
              Positioned(
                top: -80,
                right: -50,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: _isDark
                        ? Colors.white.withOpacity(.06)
                        : Colors.teal.withOpacity(.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              Positioned(
                bottom: -100,
                left: -80,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    color: _isDark
                        ? Colors.white.withOpacity(.04)
                        : Colors.teal.withOpacity(.04),
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    /// Back Button
                    Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _cardBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              color: _onBg,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 30),

                    /// Lock Icon
                    Container(
                      height: 110,
                      width: 110,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: LinearGradient(
                          colors: [
                            primary,
                            Color.alphaBlend(
                              Colors.black.withOpacity(.18),
                              primary,
                            ),
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.lock_outline,
                        color: Colors.white,
                        size: 55,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Text(
                      'change_password'.tr,
                      style: TextStyle(
                        color: _onBg,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'update_your_account_security'.tr,
                      style: TextStyle(color: _onBgMuted, fontSize: 15),
                    ),

                    const SizedBox(height: 40),

                    /// Glass Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: _cardBg,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildPasswordField(
                              controller: oldPasswordController,
                              hint: 'current_password'.tr,
                              icon: Icons.lock_outline,
                              obscure: !oldVisible,
                              onTap: () {
                                setState(() {
                                  oldVisible = !oldVisible;
                                });
                              },
                            ),

                            const SizedBox(height: 20),

                            _buildPasswordField(
                              controller: newPasswordController,
                              hint: 'new_password'.tr,
                              icon: Icons.lock_reset,
                              obscure: !newVisible,
                              onTap: () {
                                setState(() {
                                  newVisible = !newVisible;
                                });
                              },
                            ),

                            const SizedBox(height: 20),

                            _buildPasswordField(
                              controller: confirmPasswordController,
                              hint: 'confirm_password'.tr,
                              icon: Icons.verified_user_outlined,
                              obscure: !confirmVisible,
                              onTap: () {
                                setState(() {
                                  confirmVisible = !confirmVisible;
                                });
                              },
                            ),

                            const SizedBox(height: 35),

                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton(
                                onPressed: _isSubmitting ? null : _changePassword,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor: primary,
                                  disabledBackgroundColor: primary.withOpacity(.6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                          valueColor: AlwaysStoppedAnimation(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        'update_password'.tr,
                                        style: TextStyle(
                                          fontSize: 17,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool obscure,
    required VoidCallback onTap,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: _onBg),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'required_field'.tr;
        }

        if (controller == newPasswordController && value.length < 6) {
          return 'minimum_6_characters'.tr;
        }

        if (controller == confirmPasswordController &&
            value != newPasswordController.text) {
          return 'passwords_do_not_match'.tr;
        }

        return null;
      },
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: _onBgMuted),
        prefixIcon: Icon(icon, color: _onBgMuted),
        suffixIcon: IconButton(
          onPressed: onTap,
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: _onBgMuted,
          ),
        ),
        filled: true,
        fillColor: _fieldFill,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: _cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
      ),
    );
  }
}
