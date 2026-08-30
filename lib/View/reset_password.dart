import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'login_screen.dart';

/// Small immutable bundle of the colors that change between light/dark mode.
/// Computed fresh in build() from Theme.of(context) rather than stored as
/// ad-hoc mutable fields, so it can't go stale and there's one source of
/// truth for what each color means.
class _ResetTheme {
  final bool isDark;
  final Color scaffoldBg;
  final Color onBg;
  final Color onBgMuted;
  final Color cardBg;
  final Color cardBorder;
  final Color fieldBg;
  final Color circle1;
  final Color circle2;
  final List<Color> bgGradient;

  const _ResetTheme({
    required this.isDark,
    required this.scaffoldBg,
    required this.onBg,
    required this.onBgMuted,
    required this.cardBg,
    required this.cardBorder,
    required this.fieldBg,
    required this.circle1,
    required this.circle2,
    required this.bgGradient,
  });

  factory _ResetTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return const _ResetTheme(
        isDark: true,
        scaffoldBg: Color(0xFF1A7D73),
        onBg: Colors.white,
        onBgMuted: Color(0xBFFFFFFF), // white @ 75%
        cardBg: Color(0x1AFFFFFF), // white @ 10%
        cardBorder: Color(0x14FFFFFF), // white @ 8%
        fieldBg: Color(0x14FFFFFF), // white @ 8%
        circle1: Color(0x0DFFFFFF), // white @ 5%
        circle2: Color(0x0AFFFFFF), // white @ 4%
        bgGradient: [
          Color(0xFF071C36),
          Color(0xFF0F4F4A),
          Color(0xFF1A7D73),
        ],
      );
    }

    return const _ResetTheme(
      isDark: false,
      scaffoldBg: Color(0xFFEFFBF9),
      onBg: Color(0xFF0B2530),
      onBgMuted: Color(0xFF4B6B70),
      cardBg: Colors.white,
      cardBorder: Color(0xFFD8EDEA),
      fieldBg: Color(0xFFF1FAF8),
      circle1: Color(0x0D009688), // teal @ 5%
      circle2: Color(0x0A009688), // teal @ 4%
      bgGradient: [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ],
    );
  }
}

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  bool hidePassword = true;
  bool hideConfirmPassword = true;

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleResetPassword() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(isLogin: true),
        ),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = _ResetTheme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBg,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.bgGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// Background Circles
              Positioned(
                top: -80,
                right: -50,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    color: theme.circle1,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -120,
                left: -80,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    color: theme.circle2,
                    shape: BoxShape.circle,
                  ),
                ),
              ),

              /// Scroll Contents
              GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    InkWell(
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => Navigator.pop(context),
                                      child: Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: theme.cardBg,
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          Icons.arrow_back_ios_new,
                                          color: theme.onBg,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 40),
                                Container(
                                  width: 110,
                                  height: 110,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(30),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF2EE6D6),
                                        Color(0xFF18B5A5),
                                      ],
                                    ),
                                  ),
                                  // This sits on a fixed teal gradient in both
                                  // themes, so it must stay white regardless
                                  // of theme.onBg (which flips to a dark color
                                  // in light mode and would be invisible here).
                                  child: const Icon(
                                    Icons.lock_reset_rounded,
                                    color: Colors.white,
                                    size: 55,
                                  ),
                                ),
                                const SizedBox(height: 30),
                                Text(
                                  'reset_password_title'.tr,
                                  style: TextStyle(
                                    color: theme.onBg,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'create_strong_new_password'.tr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: theme.onBgMuted,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 40),

                                /// Glass Container Form Entry
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: theme.cardBg,
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: theme.cardBorder,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      _passwordField(
                                        theme: theme,
                                        controller: passwordController,
                                        hint: 'new_password'.tr,
                                        obscure: hidePassword,
                                        onToggle: () {
                                          setState(() {
                                            hidePassword = !hidePassword;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'please_enter_new_password'.tr;
                                          }
                                          if (value.length < 6) {
                                            return 'password_min_6_chars'.tr;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 20),
                                      _passwordField(
                                        theme: theme,
                                        controller: confirmPasswordController,
                                        hint: 'confirm_password'.tr,
                                        obscure: hideConfirmPassword,
                                        onToggle: () {
                                          setState(() {
                                            hideConfirmPassword = !hideConfirmPassword;
                                          });
                                        },
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'please_confirm_password'.tr;
                                          }
                                          if (value != passwordController.text) {
                                            return 'passwords_do_not_match'.tr;
                                          }
                                          return null;
                                        },
                                      ),
                                      const SizedBox(height: 35),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 58,
                                        child: ElevatedButton(
                                          onPressed: _handleResetPassword,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF18C9BB),
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(18),
                                            ),
                                          ),
                                          // Button background is a fixed teal
                                          // in both themes, so the label must
                                          // stay white for contrast — not
                                          // theme.onBg, which would go dark
                                          // (and unreadable) in light mode.
                                          child: Text(
                                            'reset_password_title'.tr,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 25),
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(
                                    'back_to_login'.tr,
                                    style: TextStyle(
                                      color: Color(0xFF2EE6D6),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 40),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passwordField({
    required _ResetTheme theme,
    required TextEditingController controller,
    required String hint,
    required bool obscure,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      validator: validator,
      style: TextStyle(
        color: theme.onBg,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: theme.onBgMuted,
          fontSize: 15,
        ),
        prefixIcon: Icon(
          Icons.lock_outline_rounded,
          color: theme.onBgMuted,
        ),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: theme.onBgMuted,
          ),
        ),
        filled: true,
        fillColor: theme.fieldBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: theme.cardBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Color(0xFF2EE6D6),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.redAccent,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: Colors.redAccent,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}