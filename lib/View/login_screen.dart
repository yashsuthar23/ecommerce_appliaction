import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../Controller/login_controller.dart';
import '../Controller/register_controller.dart';
import 'forgot_password.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class LoginPage extends StatefulWidget {
  final bool isLogin;

  const LoginPage({super.key, required this.isLogin});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  late bool isLogin;

  final LoginController loginController = Get.put(LoginController());
  final RegisterController registerController = Get.put(RegisterController());

  // ============================================================
  // DESIGN TOKENS (matches eMart app-wide theme)
  // ============================================================

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF081C2D);
  static const Color secondaryBg = Color(0xFF0F4C5C);

  // Theme-aware tokens — read Theme.of(context) so Light/Dark/System all
  // resolve correctly. `context` is available via State.context.
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  List<Color> get _bgGradient => _isDark
      ? const [darkBg, secondaryBg, Color(0xFF0B3446)]
      : const [Color(0xFFEFFBF9), Color(0xFFE0F3EF), Color(0xFFD3ECE7)];

  Color get _scaffoldBg => _isDark ? darkBg : const Color(0xFFEFFBF9);
  Color get _onBg => _isDark ? Colors.white : const Color(0xFF0B2530);
  Color get _onBgMuted =>
      _isDark ? Colors.white.withOpacity(.8) : const Color(0xFF33555A);
  Color get _onBgFaint => _isDark ? Colors.white70 : const Color(0xFF5E7B7F);
  Color get _cardBg =>
      _isDark ? Colors.white.withOpacity(.08) : Colors.white;
  Color get _cardBorder =>
      _isDark ? Colors.white.withOpacity(.12) : const Color(0xFFD8EDEA);
  Color get _fieldFill =>
      _isDark ? Colors.white.withOpacity(.08) : const Color(0xFFF2FAF8);
  Color get _fieldBorder =>
      _isDark ? Colors.white.withOpacity(.08) : const Color(0xFFD8EDEA);
  Color get _toggleTrackBg =>
      _isDark ? Colors.white.withOpacity(.12) : const Color(0xFFE3F5F2);
  Color get _shadowColor =>
      _isDark ? Colors.black.withOpacity(.25) : Colors.black.withOpacity(.06);

  // ============================================================
  // PASSWORD VISIBILITY
  // ============================================================

  bool loginPasswordVisible = false;
  bool registerPasswordVisible = false;
  bool confirmPasswordVisible = false;

  // ============================================================
  // VALIDATION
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

  // ============================================================
  // PAGE ANIMATION
  // ============================================================

  late AnimationController _pageAnimationController;

  late Animation<double> _logoFade;
  late Animation<double> _logoScale;

  late Animation<Offset> _titleSlide;
  late Animation<double> _titleFade;

  late Animation<Offset> _welcomeSlide;
  late Animation<double> _welcomeFade;

  late Animation<double> _toggleScale;
  late Animation<double> _toggleFade;

  late Animation<Offset> _formSlide;
  late Animation<double> _formFade;

  // ============================================================
  // STAGGERED FIELD ANIMATION (fixed: built ONCE, not per build)
  // ============================================================

  // Enough slots for the longest form (register form uses indices 0-6).
  static const int _fieldSlotCount = 7;

  late final List<AnimationController> _fieldControllers;
  late final List<Animation<double>> _fieldFade;
  late final List<Animation<Offset>> _fieldSlide;

  // ============================================================
  // BUTTON PRESS ANIMATION
  // ============================================================

  bool loginButtonPressed = false;
  bool registerButtonPressed = false;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    isLogin = widget.isLogin;

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _logoFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.65, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.0, 0.40, curve: Curves.easeOutBack),
      ),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.20, 0.55, curve: Curves.easeOutCubic),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.20, 0.55, curve: Curves.easeOut),
    );

    _welcomeSlide =
        Tween<Offset>(begin: const Offset(0, 0.30), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.30, 0.65, curve: Curves.easeOutCubic),
          ),
        );

    _welcomeFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.30, 0.65, curve: Curves.easeOut),
    );

    _toggleScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.40, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _toggleFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.40, 0.75, curve: Curves.easeOut),
    );

    _formSlide = Tween<Offset>(begin: const Offset(0, 0.20), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.50, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _formFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.50, 1.0, curve: Curves.easeOut),
    );

    // ------------------------------------------------------------
    // Staggered field controllers — created ONCE here (was being
    // recreated on every rebuild before, leaking a controller +
    // a postFrameCallback on every keystroke).
    // ------------------------------------------------------------

    _fieldControllers = List.generate(
      _fieldSlotCount,
          (_) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 500),
      ),
    );

    _fieldFade = _fieldControllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOutCubic))
        .toList();

    _fieldSlide = _fieldFade
        .map(
          (fade) => Tween<Offset>(
        begin: const Offset(0, 0.15),
        end: Offset.zero,
      ).animate(fade),
    )
        .toList();

    // ------------------------------------------------------------
    // LISTENERS
    // ------------------------------------------------------------

    registerController.mobileController.addListener(_onMobileChanged);
    registerController.passwordController.addListener(_onPasswordChanged);
    registerController.confirmPasswordController.addListener(
      _onConfirmPasswordChanged,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _pageAnimationController.forward();
        _playFieldStagger();
      }
    });
  }

  @override
  void dispose() {
    registerController.mobileController.removeListener(_onMobileChanged);
    registerController.passwordController.removeListener(_onPasswordChanged);
    registerController.confirmPasswordController.removeListener(
      _onConfirmPasswordChanged,
    );

    _pageAnimationController.dispose();

    for (final c in _fieldControllers) {
      c.dispose();
    }

    super.dispose();
  }

  // ============================================================
  // STAGGERED FIELD PLAYBACK
  // ============================================================

  void _playFieldStagger() {
    for (final c in _fieldControllers) {
      c.value = 0;
    }
    for (int i = 0; i < _fieldControllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 70), () {
        if (mounted) _fieldControllers[i].forward();
      });
    }
  }

  // ============================================================
  // LIVE MOBILE VALIDATION
  // ============================================================

  void _onMobileChanged() {
    final mobile = registerController.mobileController.text.trim();
    if (!mounted) return;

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

  // ============================================================
  // PASSWORD STRENGTH
  // ============================================================

  void _onPasswordChanged() {
    final password = registerController.passwordController.text;

    int score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$&*~%^()_\-+=]').hasMatch(password)) score++;

    final value = password.isEmpty ? 0.0 : score / 5;

    String label;
    if (value <= 0) {
      label = "";
    } else if (value <= 0.4) {
      label = 'weak'.tr;
    } else if (value <= 0.7) {
      label = 'medium'.tr;
    } else {
      label = 'strong'.tr;
    }

    if (!mounted) return;

    setState(() {
      passwordStrengthValue = value;
      passwordStrengthLabel = label;
    });

    _onConfirmPasswordChanged();
  }

  // ============================================================
  // CONFIRM PASSWORD
  // ============================================================

  void _onConfirmPasswordChanged() {
    final password = registerController.passwordController.text;
    final confirm = registerController.confirmPasswordController.text;
    if (!mounted) return;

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

  // ============================================================
  // SWITCH LOGIN / REGISTER
  // ============================================================

  void _changeMode(bool login) {
    if (isLogin == login) return;

    setState(() {
      isLogin = login;
    });

    _pageAnimationController.forward(from: 0.45);
    _playFieldStagger();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _scaffoldBg,
      resizeToAvoidBottomInset: true,
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _bgGradient,
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                _backgroundCircle(
                  builder: (context, value, child) => Positioned(
                    top: -120 * value,
                    right: -80 * value,
                    child: Transform.scale(
                      scale: value,
                      child: _glowCircle(250),
                    ),
                  ),
                  begin: 0.85,
                  duration: 1800,
                ),
                _backgroundCircle(
                  builder: (context, value, child) => Positioned(
                    bottom: -120 * value,
                    left: -80 * value,
                    child: Transform.scale(
                      scale: value,
                      child: _glowCircle(280, opacity: .04),
                    ),
                  ),
                  begin: 0.80,
                  duration: 2200,
                ),

                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 30),

                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: _logoWidget(),
                        ),
                      ),

                      const SizedBox(height: 25),

                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: Text(
                            'app_tagline'.tr,
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),

                      FadeTransition(
                        opacity: _welcomeFade,
                        child: SlideTransition(
                          position: _welcomeSlide,
                          child: Text(
                            isLogin ? 'welcome_back'.tr : 'create_your_account'.tr,
                            style: TextStyle(color: _onBgMuted, fontSize: 15),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      FadeTransition(
                        opacity: _toggleFade,
                        child: ScaleTransition(
                          scale: _toggleScale,
                          child: _toggleWidget(),
                        ),
                      ),

                      const SizedBox(height: 25),

                      FadeTransition(
                        opacity: _formFade,
                        child: SlideTransition(
                          position: _formSlide,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: _cardBg,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: _cardBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: _shadowColor,
                                  blurRadius: 30,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            // AnimatedSize smooths the height change
                            // between the Login and Register forms
                            // (they were snapping instantly before).
                            child: AnimatedSize(
                              duration: const Duration(milliseconds: 350),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 400),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) {
                                  final slide =
                                  Tween<Offset>(
                                    begin: const Offset(0, 0.08),
                                    end: Offset.zero,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: animation,
                                      curve: Curves.easeOutCubic,
                                    ),
                                  );
                                  return FadeTransition(
                                    opacity: animation,
                                    child: SlideTransition(
                                      position: slide,
                                      child: child,
                                    ),
                                  );
                                },
                                child: AutofillGroup(
                                  key: ValueKey(isLogin),
                                  child: isLogin
                                      ? _loginForm()
                                      : _registerForm(),
                                ),
                              ),
                            ),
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
      ),
    );
  }

  // ============================================================
  // BACKGROUND HELPERS
  // ============================================================

  Widget _backgroundCircle({
    required Widget Function(BuildContext, double, Widget?) builder,
    required double begin,
    required int duration,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: begin, end: 1.0),
      duration: Duration(milliseconds: duration),
      curve: Curves.easeInOut,
      builder: builder,
    );
  }

  Widget _glowCircle(double size, {double opacity = .05}) {
    final Color glowColor = _isDark
        ? Colors.white.withOpacity(opacity)
        : primary.withOpacity(opacity + .03);

    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: glowColor),
    );
  }

  // ============================================================
  // LOGO
  // ============================================================

  Widget _logoWidget() {
    return Container(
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
              color: darkBg,
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // LOGIN FORM
  // ============================================================

  Widget _loginForm() {
    return Column(
      key: const ValueKey("login"),
      children: [
        _field(0, _textField(
          hint: 'email_address'.tr,
          icon: Icons.email_outlined,
          controller: loginController.emailController,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email, AutofillHints.username],
        )),

        const SizedBox(height: 16),

        _field(1, _textField(
          hint: 'password'.tr,
          icon: Icons.lock_outline,
          controller: loginController.passwordController,
          isPassword: true,
          autofillHints: const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          isVisible: loginPasswordVisible,
          onToggle: () => setState(() {
            loginPasswordVisible = !loginPasswordVisible;
          }),
        )),

        const SizedBox(height: 14),

        _field(2, Row(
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
                      activeColor: primary,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      onChanged: (value) {
                        loginController.rememberMe.value = value ?? false;
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'remember_me'.tr,
                    style: TextStyle(color: _onBgFaint, fontSize: 13),
                  ),
                ],
              ),
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Get.to(() => const ForgotPasswordScreen()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 5,
                  ),
                  child: Text(
                    'forgot_password'.tr,
                    style: TextStyle(
                      color: _onBg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        )),

        const SizedBox(height: 30),

        Obx(
              () => _field(3, _primaryButton(
            title: 'login'.tr,
            loading: loginController.isLoading.value,
            pressed: loginButtonPressed,
            onPressStart: () => setState(() => loginButtonPressed = true),
            onPressEnd: () => setState(() => loginButtonPressed = false),
            onTap: () {
              final email = loginController.emailController.text.trim();
              final password =
              loginController.passwordController.text.trim();

              if (email.isEmpty) {
                Get.snackbar('error'.tr, 'please_enter_email'.tr);
                return;
              }
              if (!GetUtils.isEmail(email)) {
                Get.snackbar('error'.tr, 'please_enter_valid_email'.tr);
                return;
              }
              if (password.isEmpty) {
                Get.snackbar('error'.tr, 'please_enter_password'.tr);
                return;
              }

              loginController.login();
            },
          )),
        ),

        const SizedBox(height: 25),

        _animatedBottomText(
          text: 'dont_have_account'.tr,
          action: 'register'.tr,
          onTap: () => _changeMode(false),
        ),
      ],
    );
  }

  // ============================================================
  // REGISTER FORM
  // ============================================================

  Widget _registerForm() {
    return Column(
      key: const ValueKey("register"),
      children: [
        _field(0, _textField(
          hint: 'full_name'.tr,
          icon: Icons.person_outline,
          controller: registerController.nameController,
          autofillHints: const [AutofillHints.name],
        )),

        const SizedBox(height: 16),

        _field(1, _textField(
          hint: 'phone_number'.tr,
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          controller: registerController.mobileController,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10),
          ],
          errorText: mobileError,
        )),

        const SizedBox(height: 16),

        _field(2, _textField(
          hint: "Email Address",
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          controller: registerController.emailController,
        )),

        const SizedBox(height: 16),

        _field(3, _textField(
          hint: "Password",
          icon: Icons.lock_outline,
          controller: registerController.passwordController,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          isVisible: registerPasswordVisible,
          onToggle: () => setState(() {
            registerPasswordVisible = !registerPasswordVisible;
          }),
        )),

        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: registerController.passwordController.text.isNotEmpty
              ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: passwordStrengthValue),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 6,
                        backgroundColor: _toggleTrackBg,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          passwordStrengthColor,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      passwordStrengthLabel,
                      key: ValueKey(passwordStrengthLabel),
                      style: TextStyle(
                        color: passwordStrengthColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
              : const SizedBox.shrink(),
        ),

        const SizedBox(height: 16),

        _field(4, _textField(
          hint: 'confirm_password'.tr,
          icon: Icons.lock_outline,
          controller: registerController.confirmPasswordController,
          isPassword: true,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.done,
          isVisible: confirmPasswordVisible,
          onToggle: () => setState(() {
            confirmPasswordVisible = !confirmPasswordVisible;
          }),
          errorText: confirmPasswordError,
        )),

        const SizedBox(height: 18),

        _field(5, Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => setState(() => acceptTerms = !acceptTerms),
              child: AnimatedScale(
                scale: acceptTerms ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutBack,
                child: SizedBox(
                  height: 22,
                  width: 22,
                  child: Checkbox(
                    value: acceptTerms,
                    activeColor: primary,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    onChanged: (value) =>
                        setState(() => acceptTerms = value ?? false),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => acceptTerms = !acceptTerms),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(
                          color: _onBgFaint,
                          fontSize: 13,
                        ),
                        children: [
                          TextSpan(text: 'i_agree_to_the'.tr),
                          TextSpan(
                            text: 'terms_conditions'.tr,
                            style: TextStyle(
                              color: primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        )),

        const SizedBox(height: 20),

        Obx(
              () => _field(6, _primaryButton(
            title: 'create_account'.tr,
            loading: registerController.isLoading.value,
            pressed: registerButtonPressed,
            onPressStart: () => setState(() => registerButtonPressed = true),
            onPressEnd: () => setState(() => registerButtonPressed = false),
            onTap: () async {
              final name = registerController.nameController.text.trim();
              final mobile =
              registerController.mobileController.text.trim();
              final email = registerController.emailController.text.trim();
              final password =
              registerController.passwordController.text.trim();
              final confirmPassword = registerController
                  .confirmPasswordController.text
                  .trim();

              if (name.isEmpty) {
                Get.snackbar('error'.tr, 'please_enter_full_name'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (mobile.isEmpty) {
                Get.snackbar('error'.tr, 'please_enter_phone_number'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (!RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
                Get.snackbar(
                    'error'.tr, 'please_enter_valid_mobile'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (email.isEmpty) {
                Get.snackbar('error'.tr, 'please_enter_email'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (!GetUtils.isEmail(email)) {
                Get.snackbar('error'.tr, 'please_enter_valid_email'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (password.isEmpty) {
                Get.snackbar('error'.tr, 'please_enter_password'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (password != confirmPassword) {
                Get.snackbar('error'.tr, 'passwords_do_not_match'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }
              if (!acceptTerms) {
                Get.snackbar('error'.tr,
                    'please_accept_terms'.tr,
                    snackPosition: SnackPosition.BOTTOM);
                return;
              }

              await registerController.registerUser();
            },
          )),
        ),

        const SizedBox(height: 25),

        _animatedBottomText(
          text: 'already_have_account'.tr,
          action: 'login'.tr,
          onTap: () => _changeMode(true),
        ),
      ],
    );
  }

  // ============================================================
  // STAGGERED FIELD WRAPPER (uses pre-built controllers)
  // ============================================================

  Widget _field(int index, Widget child) {
    return FadeTransition(
      opacity: _fieldFade[index],
      child: SlideTransition(position: _fieldSlide[index], child: child),
    );
  }

  // ============================================================
  // TOGGLE
  // ============================================================

  Widget _toggleWidget() {
    return Container(
      height: 58,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _toggleTrackBg,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        children: [
          _toggleButton(
              title: 'login'.tr,
              selected: isLogin,
              onTap: () => _changeMode(true)),
          _toggleButton(
              title: 'register'.tr,
              selected: !isLogin,
              onTap: () => _changeMode(false)),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(50),
              gradient: selected
                  ? LinearGradient(
                colors: [primary, secondaryBg],
              )
                  : null,
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 250),
              style: TextStyle(
                color: selected ? Colors.white : _onBgFaint,
                fontWeight: FontWeight.bold,
                fontSize: selected ? 15 : 14,
              ),
              child: Text(title),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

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
      style: TextStyle(color: _onBg),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: TextStyle(color: _onBgFaint),
        errorText: errorText,
        errorStyle: const TextStyle(color: Colors.orangeAccent, fontSize: 12),
        prefixIcon: Icon(icon, color: _onBgFaint),
        suffixIcon: isPassword
            ? IconButton(
          onPressed: onToggle,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Icon(
              isVisible ? Icons.visibility : Icons.visibility_off,
              key: ValueKey(isVisible),
              color: _onBgFaint,
            ),
          ),
        )
            : null,
        filled: true,
        fillColor: _fieldFill,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: _fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.orangeAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.orangeAccent, width: 1.5),
        ),
      ),
    );
  }

  // ============================================================
  // PRIMARY BUTTON
  // ============================================================

  Widget _primaryButton({
    required String title,
    required bool loading,
    required bool pressed,
    required VoidCallback onTap,
    required VoidCallback onPressStart,
    required VoidCallback onPressEnd,
  }) {
    return GestureDetector(
      onTapDown: (_) {
        if (!loading) onPressStart();
      },
      onTapUp: (_) {
        if (!loading) onPressEnd();
      },
      onTapCancel: () {
        if (!loading) onPressEnd();
      },
      onTap: loading ? null : onTap,
      child: AnimatedScale(
        scale: pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: SizedBox(
          width: double.infinity,
          height: 58,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primary, secondaryBg]),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(.35),
                  blurRadius: pressed ? 10 : 20,
                  offset: Offset(0, pressed ? 4 : 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(scale: animation, child: child),
                  ),
                  child: loading
                      ? const SizedBox(
                    key: ValueKey("loader"),
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    title,
                    key: ValueKey(title),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM TEXT
  // ============================================================

  Widget _animatedBottomText({
    required String text,
    required String action,
    required VoidCallback onTap,
  }) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: _bottomText(
        key: ValueKey("$text$action$isLogin"),
        text: text,
        action: action,
        onTap: onTap,
      ),
    );
  }

  Widget _bottomText({
    Key? key,
    required String text,
    required String action,
    required VoidCallback onTap,
  }) {
    return Row(
      key: key,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: TextStyle(color: _onBgFaint)),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              child: Text(
                action,
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}