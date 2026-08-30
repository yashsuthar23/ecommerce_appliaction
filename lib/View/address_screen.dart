import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/address_controller.dart';
import '../Controller/profile_controller.dart';
import 'add_new_address.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen>
    with TickerProviderStateMixin {
  final AddressController controller = Get.put(AddressController());
  final ProfileController profileController = Get.find();

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF071C2F);

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white54;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.08);
  Color _cardBorder = Colors.white.withOpacity(.08);
  List<Color> _bgGradient = const [darkBg, Color(0xFF0E5B59)];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white54;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.08);
      _cardBorder = Colors.white.withOpacity(.08);
      _bgGradient = const [darkBg, Color(0xFF0E5B59)];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _bgGradient = const [Color(0xFFEFFBF9), Color(0xFFD7EFEA)];
    }
  }

  late AnimationController _pageAnimationController;
  late AnimationController _buttonAnimationController;

  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  late Animation<double> _contentFade;
  late Animation<Offset> _contentSlide;

  late Animation<double> _buttonScale;

  @override
  void initState() {
    super.initState();

    // ================= PAGE ANIMATION =================

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _headerFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(
        0.0,
        0.35,
        curve: Curves.easeOut,
      ),
    );

    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(
          0.0,
          0.45,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    _contentFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(
        0.25,
        0.8,
        curve: Curves.easeOut,
      ),
    );

    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(
          0.2,
          0.85,
          curve: Curves.easeOutCubic,
        ),
      ),
    );

    // ================= BUTTON PRESS ANIMATION =================

    _buttonAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 180),
    );

    _buttonScale = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.easeOut,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _pageAnimationController.forward();
      }
    });
  }

  @override
  void dispose() {
    _pageAnimationController.dispose();
    _buttonAnimationController.dispose();
    super.dispose();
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
          child: Column(
            children: [
              // ================= HEADER =================

              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: _buildHeader(),
                ),
              ),

              // ================= CONTENT =================

              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: primary,
                      ),
                    );
                  }

                  final address = controller.address.value;

                  return FadeTransition(
                    opacity: _contentFade,
                    child: SlideTransition(
                      position: _contentSlide,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          0,
                          16,
                          100,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),

                            // ================= EMPTY STATE =================

                            if (address == null)
                              _animatedEmptyState()

                            // ================= ADDRESS =================

                            else ...[
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 10,
                                ),
                                child: Text(
                                  'saved_address'.tr,
                                  style: TextStyle(
                                    color: _onBgFaint,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),

                              // HOME CARD
                              _animatedAddressCard(
                                delay: 0,
                                child: _flipkartAddressCard(
                                  tag: 'home_tag'.tr,
                                  name: address.shipAddress1,
                                  landmark: address.shipAddress2,
                                  cityZip: _cityZip(
                                    address.shipCity,
                                    address.shipZip,
                                  ),
                                  country: address.shipCountry,
                                  isDefault: true,
                                ),
                              ),

                              const SizedBox(height: 14),

                              // BILLING CARD
                              if (_billDiffersFromShip(address))
                                _animatedAddressCard(
                                  delay: 120,
                                  child: _flipkartAddressCard(
                                    tag: 'billing_tag'.tr,
                                    name: address.billAddress1,
                                    landmark: address.billAddress2,
                                    cityZip: _cityZip(
                                      address.billCity,
                                      address.billZip,
                                    ),
                                    country: address.billCountry,
                                    isDefault: false,
                                  ),
                                ),
                            ],

                            const SizedBox(height: 20),

                            // ================= ADD BUTTON =================

                            _animatedAddButton(),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        15,
        20,
        10,
      ),
      child: Row(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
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
          ),

          Expanded(
            child: Center(
              child: Text(
                'manage_addresses'.tr,
                style: TextStyle(
                  color: _onBg,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(width: 40),
        ],
      ),
    );
  }

  // ============================================================
  // ADDRESS CARD ANIMATION
  // ============================================================

  Widget _animatedAddressCard({
    required Widget child,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.0,
        end: 1.0,
      ),
      duration: Duration(
        milliseconds: 550 + delay,
      ),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              30 * (1 - value),
            ),
            child: Transform.scale(
              scale: 0.96 + (0.04 * value),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }

  // ============================================================
  // EMPTY STATE ANIMATION
  // ============================================================

  Widget _animatedEmptyState() {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0.75,
        end: 1.0,
      ),
      duration: const Duration(
        milliseconds: 550,
      ),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Opacity(
          opacity: scale.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: scale,
            child: child,
          ),
        );
      },
      child: _emptyState(),
    );
  }

  // ============================================================
  // ADD BUTTON ANIMATION
  // ============================================================

  Widget _animatedAddButton() {
    return GestureDetector(
      onTapDown: (_) {
        _buttonAnimationController.forward();
      },
      onTapUp: (_) {
        _buttonAnimationController.reverse();
        _openAddNewAddress();
      },
      onTapCancel: () {
        _buttonAnimationController.reverse();
      },
      child: ScaleTransition(
        scale: _buttonScale,
        child: _addNewAddressButton(),
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _emptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(30),
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_off,
            color: _onBgMuted,
            size: 60,
          ),
          const SizedBox(height: 15),
          Text(
            'no_address_found'.tr,
            style: TextStyle(color: _onBg, fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            'add_delivery_address_continue'.tr,
            style: TextStyle(color: _onBgFaint, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ADDRESS CARD
  // ============================================================

  Widget _flipkartAddressCard({
    required String tag,
    required String? name,
    String? landmark,
    required String? cityZip,
    required String? country,
    required bool isDefault,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDefault ? primary.withOpacity(.6) : _cardBorder,
          width: isDefault ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(
              isDefault
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isDefault ? primary : _onBgFainter,
              size: 20,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(.18),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: primary.withOpacity(.4),
                        ),
                      ),
                      child: Text(
                        tag.toUpperCase(),
                        style: TextStyle(
                          color: primary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),

                    if (isDefault) ...[
                      const SizedBox(width: 8),
                      Text(
                        'default_tag'.tr,
                        style: TextStyle(
                          color: _onBgFainter,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 10),

                Text(
                  (name != null && name.trim().isNotEmpty)
                      ? name
                      : "-",
                  style: TextStyle(
                    color: _onBg,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                if (landmark != null &&
                    landmark.trim().isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    landmark,
                    style: TextStyle(color: _onBgMuted, fontSize: 13),
                  ),
                ],

                if (cityZip != null &&
                    cityZip.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    country != null &&
                        country.isNotEmpty
                        ? "$cityZip, $country"
                        : cityZip,
                    style: TextStyle(color: _onBgFaint, fontSize: 13),
                  ),
                ],

                const SizedBox(height: 12),

                Row(
                  children: [
                    _pillAction(
                      icon: Icons.edit_outlined,
                      label: 'edit'.tr,
                      onTap: _openAddNewAddress,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // EDIT ADDRESS
  // ============================================================

  Future<void> _openAddNewAddress() async {
    if (controller.isOpeningEditScreen) return;

    controller.isOpeningEditScreen = true;

    final result = await Get.to(
          () => const AddNewAddressScreen(),
    );

    controller.isOpeningEditScreen = false;

    if (result == true) {
      await controller.fetchAddress();
    }
  }

  // ============================================================
  // PILL ACTION
  // ============================================================

  Widget _pillAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: _cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: primary,
                size: 15,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: _onBg,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ADD NEW ADDRESS BUTTON
  // ============================================================

  Widget _addNewAddressButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: primary,
            width: 1.4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        onPressed: _openAddNewAddress,
        icon: Icon(
          Icons.add_location_alt_outlined,
          color: primary,
        ),
        label: Text(
          'add_new_address'.tr,
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // HELPERS
  // ============================================================

  bool _billDiffersFromShip(dynamic address) {
    return address.billAddress1 != address.shipAddress1 ||
        address.billZip != address.shipZip;
  }

  String? _cityZip(String? city, String? zip) {
    if (city == null || city.isEmpty) return null;

    return (zip != null && zip.isNotEmpty)
        ? "$city - $zip"
        : city;
  }
}