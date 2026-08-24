import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'reset_password.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> controllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> focusNodes =
  List.generate(4, (_) => FocusNode());

  Timer? _timer;

  int _secondsRemaining = 119;
  bool _isVerifying = false;

  static Color get primaryColor => ThemeController.to.accentColor.value;
  static const Color primaryDark = Color(0xFF0F9F94);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        focusNodes.first.requestFocus();
      }
    });

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final controller in controllers) {
      controller.dispose();
    }

    for (final node in focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  String get otp => controllers.map((e) => e.text).join();

  bool get isOtpComplete => otp.length == 4;

  void _startTimer() {
    _timer?.cancel();

    setState(() {
      _secondsRemaining = 119;
    });

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (_secondsRemaining <= 0) {
          timer.cancel();
          return;
        }

        setState(() {
          _secondsRemaining--;
        });
      },
    );
  }

  String get _formattedTime {
    final minutes = _secondsRemaining ~/ 60;
    final seconds = _secondsRemaining % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  void _resendOtp() {
    if (_secondsRemaining > 0) return;

    for (final controller in controllers) {
      controller.clear();
    }

    _startTimer();

    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        focusNodes.first.requestFocus();
      }
    });

    _showMessage(
      "OTP sent successfully",
      isError: false,
    );
  }

  void _verifyOtp() {
    if (!isOtpComplete) {
      _showMessage(
        "Please enter the complete 4-digit OTP",
        isError: true,
      );
      return;
    }

    if (_secondsRemaining <= 0) {
      _showMessage(
        "OTP has expired. Please request a new OTP.",
        isError: true,
      );
      return;
    }

    setState(() {
      _isVerifying = true;
    });

    FocusScope.of(context).unfocus();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;

      setState(() {
        _isVerifying = false;
      });

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ResetPasswordPage(),
        ),
      );
    });
  }

  void _showMessage(
      String message, {
        required bool isError,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          backgroundColor:
          isError ? const Color(0xFFE53935) : primaryDark,
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline
                    : Icons.check_circle_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundGradient = isDark
        ? const [
      Color(0xFF071C36),
      Color(0xFF0F4F4A),
      Color(0xFF1A7D73),
    ]
        : const [
      Color(0xFFF5FFFD),
      Color(0xFFE8F8F5),
      Color(0xFFDDF3EF),
    ];

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF102A32);

    final mutedTextColor = isDark
        ? Colors.white.withOpacity(.72)
        : const Color(0xFF60777B);

    final cardColor = isDark
        ? Colors.white.withOpacity(.10)
        : Colors.white;

    final cardBorderColor = isDark
        ? Colors.white.withOpacity(.12)
        : const Color(0xFFD8EDEA);

    final fieldColor = isDark
        ? Colors.white.withOpacity(.08)
        : const Color(0xFFF2FAF8);

    return Scaffold(
      backgroundColor: backgroundGradient.first,
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: backgroundGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: -100,
                right: -70,
                child: _backgroundCircle(
                  size: 250,
                  color: isDark
                      ? Colors.white.withOpacity(.05)
                      : primaryColor.withOpacity(.06),
                ),
              ),

              Positioned(
                bottom: -120,
                left: -80,
                child: _backgroundCircle(
                  size: 280,
                  color: isDark
                      ? Colors.white.withOpacity(.04)
                      : primaryColor.withOpacity(.05),
                ),
              ),

              GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    24,
                    15,
                    24,
                    30,
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _backButton(
                          isDark: isDark,
                          iconColor: textColor,
                        ),
                      ),

                      const SizedBox(height: 38),

                      _otpIcon(),

                      const SizedBox(height: 25),

                      Text(
                        "OTP Verification",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 31,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.5,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "Enter the verification code sent to your "
                            "registered mobile number",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: mutedTextColor,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 35),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: cardBorderColor,
                          ),
                          boxShadow: isDark
                              ? null
                              : [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(.05),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceEvenly,
                              children: List.generate(
                                4,
                                    (index) => _otpField(
                                  index,
                                  isDark: isDark,
                                  textColor: textColor,
                                  fieldColor: fieldColor,
                                  borderColor:
                                  cardBorderColor,
                                ),
                              ),
                            ),

                            const SizedBox(height: 28),

                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Didn't receive code? ",
                                  style: TextStyle(
                                    color: mutedTextColor,
                                    fontSize: 14,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: _secondsRemaining == 0
                                      ? _resendOtp
                                      : null,
                                  child: Text(
                                    "Resend",
                                    style: TextStyle(
                                      color: _secondsRemaining == 0
                                          ? primaryColor
                                          : mutedTextColor
                                          .withOpacity(.5),
                                      fontSize: 14,
                                      fontWeight:
                                      FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),

                            SizedBox(
                              width: double.infinity,
                              height: 58,
                              child: ElevatedButton(
                                onPressed:
                                _isVerifying
                                    ? null
                                    : _verifyOtp,
                                style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  backgroundColor:
                                  primaryColor,
                                  disabledBackgroundColor:
                                  primaryColor
                                      .withOpacity(.55),
                                  shape:
                                  RoundedRectangleBorder(
                                    borderRadius:
                                    BorderRadius.circular(18),
                                  ),
                                ),
                                child: _isVerifying
                                    ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child:
                                  CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor:
                                    AlwaysStoppedAnimation<
                                        Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                    : const Text(
                                  "Verify OTP",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight:
                                    FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 17,
                            color: mutedTextColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _secondsRemaining > 0
                                ? "Code expires in $_formattedTime"
                                : "OTP expired",
                            style: TextStyle(
                              color: mutedTextColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      if (_secondsRemaining == 0) ...[
                        const SizedBox(height: 8),
                        Text(
                          "Tap Resend to receive a new code",
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _backgroundCircle({
    required double size,
    required Color color,
  }) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }

  Widget _backButton({
    required bool isDark,
    required Color iconColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pop(context),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(.10)
                : Colors.white.withOpacity(.85),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(.10)
                  : const Color(0xFFD8EDEA),
            ),
          ),
          child: Icon(
            Icons.arrow_back_ios_new,
            color: iconColor,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _otpIcon() {
    return Container(
      height: 105,
      width: 105,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2EE6D6),
            Color(0xFF18B5A5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(.25),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(
        Icons.sms_outlined,
        color: Colors.white,
        size: 52,
      ),
    );
  }

  Widget _otpField(
      int index, {
        required bool isDark,
        required Color textColor,
        required Color fieldColor,
        required Color borderColor,
      }) {
    return AnimatedBuilder(
      animation: focusNodes[index],
      builder: (context, child) {
        final isFocused = focusNodes[index].hasFocus;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 60,
          height: 62,
          decoration: BoxDecoration(
            color: fieldColor,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(
              color: isFocused
                  ? primaryColor
                  : borderColor,
              width: isFocused ? 2 : 1,
            ),
            boxShadow: isFocused
                ? [
              BoxShadow(
                color: primaryColor.withOpacity(.15),
                blurRadius: 12,
              ),
            ]
                : null,
          ),
          child: TextField(
            controller: controllers[index],
            focusNode: focusNodes[index],
            textAlign: TextAlign.center,
            textInputAction: index == 3
                ? TextInputAction.done
                : TextInputAction.next,
            keyboardType: TextInputType.number,
            maxLength: 1,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: TextStyle(
              color: textColor,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
            decoration: const InputDecoration(
              counterText: "",
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                if (index < focusNodes.length - 1) {
                  focusNodes[index + 1].requestFocus();
                } else {
                  focusNodes[index].unfocus();
                }

                if (isOtpComplete) {
                  // Keeps the OTP complete without automatically
                  // navigating to the next screen.
                  setState(() {});
                }
              }
            },
            onSubmitted: (_) {
              if (index == 3) {
                _verifyOtp();
              }
            },
          ),
        );
      },
    );
  }
}