import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../Controller/login_controller.dart';
import '../Controller/register_controller.dart';
import 'forgot_password.dart';

class LoginPage extends StatefulWidget {
  final bool isLogin;

  const LoginPage({super.key, required this.isLogin});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late bool isLogin;

  final LoginController loginController = Get.put(LoginController());
  final RegisterController registerController = Get.put(RegisterController());

  static const Color secondary = Color(0xFF14B8A6);

  bool loginPasswordVisible = false;
  bool registerPasswordVisible = false;
  bool confirmPasswordVisible = false;

  // ============================================================
  // NEW: validation / feature state
  // ============================================================
  bool acceptTerms = false;

  String? mobileError;
  String? confirmPasswordError;

  double passwordStrengthValue = 0.0;
  String passwordStrengthLabel = "";

  Color get passwordStrengthColor {
    if (passwordStrengthValue <= 0.4) return Colors.redAccent;
    if (passwordStrengthValue <= 0.7) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  @override
  void initState() {
    super.initState();
    isLogin = widget.isLogin;

    registerController.mobileController.addListener(_onMobileChanged);
    registerController.passwordController.addListener(_onPasswordChanged);
    registerController.confirmPasswordController.addListener(
      _onConfirmPasswordChanged,
    );
  }

  @override
  void dispose() {
    registerController.mobileController.removeListener(_onMobileChanged);
    registerController.passwordController.removeListener(_onPasswordChanged);
    registerController.confirmPasswordController.removeListener(
      _onConfirmPasswordChanged,
    );
    super.dispose();
  }

  // ============================================================
  // LIVE VALIDATION HANDLERS
  // ============================================================

  void _onMobileChanged() {
    final mobile = registerController.mobileController.text.trim();

    setState(() {
      if (mobile.isEmpty) {
        mobileError = null;
      } else if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
        mobileError = "Enter a valid 10-digit mobile number";
      } else {
        mobileError = null;
      }
    });
  }

  void _onPasswordChanged() {
    final password = registerController.passwordController.text;

    int score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$&*~%^()_\-+=]').hasMatch(password)) score++;

    final double value = password.isEmpty ? 0.0 : score / 5;

    String label;
    if (value <= 0) {
      label = "";
    } else if (value <= 0.4) {
      label = "Weak";
    } else if (value <= 0.7) {
      label = "Medium";
    } else {
      label = "Strong";
    }

    setState(() {
      passwordStrengthValue = value;
      passwordStrengthLabel = label;
    });

    // Password changed -> re-check confirm password match too
    _onConfirmPasswordChanged();
  }

  void _onConfirmPasswordChanged() {
    final password = registerController.passwordController.text;
    final confirm = registerController.confirmPasswordController.text;

    setState(() {
      if (confirm.isEmpty) {
        confirmPasswordError = null;
      } else if (password != confirm) {
        confirmPasswordError = "Passwords do not match";
      } else {
        confirmPasswordError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F766E),
      resizeToAvoidBottomInset: true,
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF134E4A), Color(0xFF0F766E)],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Positioned(
                  top: -120,
                  right: -80,
                  child: Container(
                    height: 250,
                    width: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(.05),
                    ),
                  ),
                ),

                Positioned(
                  bottom: -120,
                  left: -80,
                  child: Container(
                    height: 280,
                    width: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(.04),
                    ),
                  ),
                ),

                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),

                      //logo
                      Container(
                        height: 130,
                        width: 130,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(35),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.15),
                              blurRadius: 25,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: Image.asset(
                            'assets/images/logoemart.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.shopping_cart_rounded,
                                size: 70,
                                color: Color(0xFF0F766E),
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        "E-Commerce",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isLogin ? "Welcome Back 👋" : "Create Your Account",
                        style: TextStyle(
                          color: Colors.white.withOpacity(.8),
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 30),

                      _toggleWidget(),

                      const SizedBox(height: 25),

                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.12),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withOpacity(.15),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: AutofillGroup(
                            key: ValueKey(isLogin),
                            child: isLogin ? _loginForm() : _registerForm(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _loginForm() {
    return Column(
      key: const ValueKey("login"),
      children: [
        _textField(
          hint: "Email Address",
          icon: Icons.email_outlined,
          controller: loginController.emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email, AutofillHints.username],
        ),

        const SizedBox(height: 16),

        _textField(
          hint: "Password",
          icon: Icons.lock_outline,
          controller: loginController.passwordController,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,

          isVisible: loginPasswordVisible,
          onToggle: () {
            setState(() {
              loginPasswordVisible = !loginPasswordVisible;
            });
          },
        ),

        const SizedBox(height: 14),

        // ============================================================
        // REMEMBER ME  +  FORGOT PASSWORD
        // ============================================================
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Obx(
              () => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 22,
                    width: 22,
                    child: Checkbox(
                      value: loginController.rememberMe.value,
                      activeColor: secondary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (value) {
                        loginController.rememberMe.value = value ?? false;
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    "Remember Me",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                Get.to(() => const ForgotPasswordScreen());
              },
              child: const Text(
                "Forgot Password?",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 30),

        Obx(
          () => _primaryButton(
            title: "Login",
            loading: loginController.isLoading.value,
            onTap: () {
              final email = loginController.emailController.text.trim();
              final password = loginController.passwordController.text.trim();

              if (email.isEmpty) {
                Get.snackbar("Error", "Please enter email");
                return;
              }

              if (!GetUtils.isEmail(email)) {
                Get.snackbar("Error", "Please enter a valid email");
                return;
              }

              if (password.isEmpty) {
                Get.snackbar("Error", "Please enter password");
                return;
              }

              loginController.login();
            },
          ),
        ),

        const SizedBox(height: 25),

        _bottomText(
          text: "Don't have an account? ",
          action: "Register",
          onTap: () {
            setState(() {
              isLogin = false;
            });
          },
        ),
      ],
    );
  }

  Widget _registerForm() {
    return Column(
      key: const ValueKey("register"),
      children: [
        _textField(
          hint: "Full Name",
          icon: Icons.person_outline,
          controller: registerController.nameController,
          autofillHints: const [AutofillHints.name],
        ),

        const SizedBox(height: 16),

        _textField(
          hint: "Phone Number",
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          controller: registerController.mobileController,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          errorText: mobileError,
        ),

        const SizedBox(height: 16),

        _textField(
          hint: "Email Address",
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          controller: registerController.emailController,
        ),

        const SizedBox(height: 16),

        _textField(
          hint: "Password",
          icon: Icons.lock_outline,
          controller: registerController.passwordController,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          isVisible: registerPasswordVisible,
          onToggle: () {
            setState(() {
              registerPasswordVisible = !registerPasswordVisible;
            });
          },
        ),

        // ============================================================
        // PASSWORD STRENGTH METER
        // ============================================================
        if (registerController.passwordController.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: passwordStrengthValue,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(.15),
              valueColor: AlwaysStoppedAnimation<Color>(passwordStrengthColor),
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              passwordStrengthLabel,
              style: TextStyle(
                color: passwordStrengthColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],

        const SizedBox(height: 16),

        _textField(
          hint: "Confirm Password",
          icon: Icons.lock_outline,
          controller: registerController.confirmPasswordController,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          isVisible: confirmPasswordVisible,
          onToggle: () {
            setState(() {
              confirmPasswordVisible = !confirmPasswordVisible;
            });
          },
          errorText: confirmPasswordError,
        ),

        const SizedBox(height: 18),

        // ============================================================
        // TERMS & CONDITIONS
        // ============================================================
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 22,
              width: 22,
              child: Checkbox(
                value: acceptTerms,
                activeColor: secondary,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: (value) {
                  setState(() {
                    acceptTerms = value ?? false;
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    acceptTerms = !acceptTerms;
                  });
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                    children: [
                      TextSpan(text: "I agree to the "),
                      TextSpan(
                        text: "Terms & Conditions",
                        style: TextStyle(
                          color: secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        Obx(
          () => _primaryButton(
            title: "Create Account",
            loading: registerController.isLoading.value,
            onTap: () async {
              final name = registerController.nameController.text.trim();
              final mobile = registerController.mobileController.text.trim();
              final email = registerController.emailController.text.trim();
              final password = registerController.passwordController.text
                  .trim();
              final confirmPassword = registerController
                  .confirmPasswordController
                  .text
                  .trim();

              if (name.isEmpty) {
                Get.snackbar(
                  "Error",
                  "Please enter full name",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (mobile.isEmpty) {
                Get.snackbar(
                  "Error",
                  "Please enter phone number",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
                Get.snackbar(
                  "Error",
                  "Please enter a valid 10-digit mobile number",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (email.isEmpty) {
                Get.snackbar(
                  "Error",
                  "Please enter email",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (!GetUtils.isEmail(email)) {
                Get.snackbar(
                  "Error",
                  "Please enter a valid email",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (password.isEmpty) {
                Get.snackbar(
                  "Error",
                  "Please enter password",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (password != confirmPassword) {
                Get.snackbar(
                  "Error",
                  "Passwords do not match",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              if (!acceptTerms) {
                Get.snackbar(
                  "Error",
                  "Please accept the Terms & Conditions to continue",
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }

              await registerController.registerUser();
            },
          ),
        ),

        const SizedBox(height: 25),

        _bottomText(
          text: "Already have an account? ",
          action: "Login",
          onTap: () {
            setState(() {
              isLogin = true;
            });
          },
        ),
      ],
    );
  }

  Widget _toggleWidget() {
    return Container(
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.15),
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          _toggleButton(
            title: "Login",
            selected: isLogin,
            onTap: () {
              setState(() {
                isLogin = true;
              });
            },
          ),
          _toggleButton(
            title: "Register",
            selected: !isLogin,
            onTap: () {
              setState(() {
                isLogin = false;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _toggleButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
                  )
                : null,
          ),
          child: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _textField({
    required String hint,
    required IconData icon,
    TextEditingController? controller,
    bool isPassword = false,
    bool isVisible = false,
    VoidCallback? onToggle,
    Iterable<String>? autofillHints,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    String? errorText,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      enableSuggestions: true,
      autocorrect: false,
      obscureText: isPassword ? !isVisible : false,
      inputFormatters: inputFormatters,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white70),
        errorText: errorText,
        errorStyle: const TextStyle(color: Colors.orangeAccent, fontSize: 12),
        prefixIcon: Icon(icon, color: Colors.white70),
        suffixIcon: isPassword
            ? IconButton(
                onPressed: onToggle,
                icon: Icon(
                  isVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white70,
                ),
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(.08),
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
          borderSide: BorderSide(color: Colors.white.withOpacity(.08)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: secondary, width: 1.5),
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String title,
    required bool loading,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF14B8A6), Color(0xFF0F766E)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.teal.withOpacity(.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
          child: loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _bottomText({
    required String text,
    required String action,
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: const TextStyle(color: Colors.white70)),
        GestureDetector(
          onTap: onTap,
          child: Text(
            action,
            style: const TextStyle(
              color: Color(0xFF14B8A6),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
