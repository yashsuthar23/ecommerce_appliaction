import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/services.dart';

import 'otp_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
// ============================================================
// THEME COLORS
// ============================================================

Color get kPrimary => ThemeController.to.accentColor.value;
const Color kPrimaryLight = Color(0xFF2EE6D6);

// ============================================================
// FORGOT PASSWORD SCREEN
// ============================================================

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

// ============================================================
// STATE
// ============================================================

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController phoneController =
  TextEditingController();

  // ============================================================
  // THEME HELPERS
  // ============================================================

  bool get _isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get _backgroundText =>
      _isDark
          ? Colors.white
          : const Color(0xFF0B2530);

  Color get _backgroundMuted =>
      _isDark
          ? Colors.white.withOpacity(.75)
          : const Color(0xFF4B6B70);

  Color get _backgroundFaint =>
      _isDark
          ? Colors.white.withOpacity(.50)
          : const Color(0xFF718C90);

  Color get _cardBackground =>
      _isDark
          ? Colors.white.withOpacity(.10)
          : Colors.white;

  Color get _cardBorder =>
      _isDark
          ? Colors.white.withOpacity(.08)
          : const Color(0xFFD8EDEA);

  Color get _fieldBackground =>
      _isDark
          ? Colors.white.withOpacity(.08)
          : const Color(0xFFF1FAF8);

  List<Color> get _backgroundGradient =>
      _isDark
          ? const [
        Color(0xFF071C36),
        Color(0xFF0D4B48),
        Color(0xFF1A7D73),
      ]
          : const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];

  Color get _circleTop =>
      _isDark
          ? Colors.white.withOpacity(.05)
          : Colors.teal.withOpacity(.05);

  Color get _circleBottom =>
      _isDark
          ? Colors.white.withOpacity(.04)
          : Colors.teal.withOpacity(.04);

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  // ============================================================
  // CONTINUE
  // ============================================================

  void _continue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const OtpScreen(),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: _backgroundGradient.last,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _backgroundGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // ==================================================
              // BACKGROUND DECORATION
              // ==================================================

              Positioned(
                top: -100,
                right: -70,
                child: _buildCircle(
                  size: 250,
                  color: _circleTop,
                ),
              ),

              Positioned(
                bottom: -120,
                left: -80,
                child: _buildCircle(
                  size: 280,
                  color: _circleBottom,
                ),
              ),

              // ==================================================
              // MAIN CONTENT
              // ==================================================

              GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: SingleChildScrollView(
                  physics:
                  const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        // ========================================
                        // BACK BUTTON
                        // ========================================

                        Align(
                          alignment:
                          Alignment.centerLeft,
                          child: _buildBackButton(),
                        ),

                        const SizedBox(height: 40),

                        // ========================================
                        // LOCK ICON
                        // ========================================

                        _buildLockIcon(),

                        const SizedBox(height: 30),

                        // ========================================
                        // TITLE
                        // ========================================

                        Text(
                          'forgot_password_title'.tr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _backgroundText,
                            fontSize: 32,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        // ========================================
                        // DESCRIPTION
                        // ========================================

                        Text(
                          "Enter your registered mobile number\n"
                              "and we'll send you an OTP.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _backgroundMuted,
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),

                        const SizedBox(height: 40),

                        // ========================================
                        // FORM CARD
                        // ========================================

                        _buildFormCard(),

                        const SizedBox(height: 20),

                        // ========================================
                        // BACK TO LOGIN
                        // ========================================

                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'back_to_login'.tr,
                            style: TextStyle(
                              color: kPrimaryLight,
                              fontWeight:
                              FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BACKGROUND CIRCLE
  // ============================================================

  Widget _buildCircle({
    required double size,
    required Color color,
  }) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  // ============================================================
  // BACK BUTTON
  // ============================================================

  Widget _buildBackButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        borderRadius:
        BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _cardBackground,
            borderRadius:
            BorderRadius.circular(14),
            border: Border.all(
              color: _cardBorder,
            ),
          ),
          child: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _backgroundText,
            size: 18,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOCK ICON
  // ============================================================

  Widget _buildLockIcon() {
    return Container(
      height: 110,
      width: 110,
      decoration: BoxDecoration(
        borderRadius:
        BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            kPrimaryLight,
            Color(0xFF18B5A5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withOpacity(.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.lock_reset_rounded,
        color: _isDark
            ? Colors.white
            : const Color(0xFF073B3A),
        size: 55,
      ),
    );
  }

  // ============================================================
  // FORM CARD
  // ============================================================

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardBackground,
        borderRadius:
        BorderRadius.circular(30),
        border: Border.all(
          color: _cardBorder,
        ),
        boxShadow: [
          if (!_isDark)
            BoxShadow(
              color: const Color(0xFF0B5C56)
                  .withOpacity(.06),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          // ==============================================
          // LABEL
          // ==============================================

          Text(
            'mobile_number'.tr,
            style: TextStyle(
              color: _backgroundText,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 15),

          // ==============================================
          // PHONE FIELD
          // ==============================================

          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            style: TextStyle(
              color: _backgroundText,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            inputFormatters: [
              FilteringTextInputFormatter
                  .digitsOnly,
            ],
            validator: (value) {
              final phone =
                  value?.trim() ?? '';

              if (phone.isEmpty) {
                return 'please_enter_mobile_number'.tr;
              }

              if (phone.length != 10) {
                return 'enter_valid_10_digit_number'.tr;
              }

              return null;
            },
            decoration:
            _phoneInputDecoration(),
          ),

          const SizedBox(height: 30),

          // ==============================================
          // SEND OTP BUTTON
          // ==============================================

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              onPressed: _continue,
              style:
              ElevatedButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor:
                _isDark
                    ? Colors.white
                    : const Color(0xFF073B3A),
                elevation: 0,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.sms_outlined,
                    size: 20,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    'send_otp'.tr,
                    style: TextStyle(
                      color: _isDark
                          ? Colors.white
                          : const Color(0xFF073B3A),
                      fontSize: 17,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PHONE INPUT DECORATION
  // ============================================================

  InputDecoration _phoneInputDecoration() {
    return InputDecoration(
      counterText: '',
      hintText: 'enter_mobile_number'.tr,
      hintStyle: TextStyle(
        color: _backgroundMuted,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        Icons.phone_outlined,
        color: _backgroundMuted,
      ),
      filled: true,
      fillColor: _fieldBackground,
      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),

      // ----------------------------------------------
      // NORMAL BORDER
      // ----------------------------------------------

      border: OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),

      // ----------------------------------------------
      // ENABLED BORDER
      // ----------------------------------------------

      enabledBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(18),
        borderSide: BorderSide(
          color: _cardBorder,
        ),
      ),

      // ----------------------------------------------
      // FOCUSED BORDER
      // ----------------------------------------------

      focusedBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(18),
        borderSide: const BorderSide(
          color: kPrimaryLight,
          width: 1.5,
        ),
      ),

      // ----------------------------------------------
      // ERROR BORDER
      // ----------------------------------------------

      errorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(18),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1,
        ),
      ),

      // ----------------------------------------------
      // FOCUSED ERROR BORDER
      // ----------------------------------------------

      focusedErrorBorder:
      OutlineInputBorder(
        borderRadius:
        BorderRadius.circular(18),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),

      errorStyle: const TextStyle(
        color: Colors.redAccent,
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}