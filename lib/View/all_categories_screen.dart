import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../controller/banner_controller.dart';
import '../controller/category_controller.dart';
import '../Controller/flash_sale_controller.dart';

import 'beauty_screen.dart';
import 'clothes_screen.dart';
import 'electronics_screen.dart';
import 'flash_sale_screen.dart';
import 'garden_screen.dart';
import 'medicine_health_screen.dart';
import 'notification_screen.dart';
import 'sports_entertainment_screen.dart';
import 'vehicle_accessories_screen.dart';
import 'website_services_screen.dart';
import 'women_clothes_screen.dart';
import 'all_products_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
IconData categoryIconFor(String name) {
  switch (name.toLowerCase()) {
    case "web themes & templates":
      return Icons.language_rounded;

    case "medicine & health care":
      return Icons.health_and_safety_rounded;

    case "home & garden":
      return Icons.cottage_rounded;

    case "sports & entertainment":
      return Icons.sports_basketball_rounded;

    case "vehicles & accessories":
      return Icons.directions_car_rounded;

    case "beauty & personal care":
      return Icons.spa_rounded;

    case "electronics":
      return Icons.devices_rounded;

    case "men clothing":
      return Icons.man_rounded;

    case "women clothing":
      return Icons.woman_rounded;

    default:
      return Icons.widgets_rounded;
  }
}

class AllCategoriesScreen extends StatefulWidget {
  const AllCategoriesScreen({super.key});

  @override
  State<AllCategoriesScreen> createState() => _AllCategoriesScreenState();
}

class _AllCategoriesScreenState extends State<AllCategoriesScreen>
    with TickerProviderStateMixin {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF062B3A);
  static const Color cardBg = Color(0xFF1B4B59);
  static const Color accentYellow = Color(0xFFFFD700);

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _fieldBg = Colors.white.withOpacity(.08);
  Color _fieldBorder = Colors.white.withOpacity(.08);
  Color _cardBgDyn = const Color(0xFF1B4B59);
  List<Color> _bgGradient = const [
    Color(0xFF051E2B),
    Color(0xFF083344),
    Color(0xFF0B4654),
  ];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _fieldBg = Colors.white.withOpacity(.08);
      _fieldBorder = Colors.white.withOpacity(.08);
      _cardBgDyn = const Color(0xFF1B4B59);
      _bgGradient = const [
        Color(0xFF051E2B),
        Color(0xFF083344),
        Color(0xFF0B4654),
      ];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _fieldBg = Colors.white;
      _fieldBorder = const Color(0xFFD8EDEA);
      _cardBgDyn = Colors.white;
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  final BannerController bannerController = Get.put(BannerController());
  final CategoryController categoryController = Get.put(CategoryController());
  final FlashSaleController flashSaleController = Get.put(
    FlashSaleController(),
  );

  final PageController pageController = PageController(viewportFraction: 0.92);

  final TextEditingController searchController = TextEditingController();

  int currentPage = 0;
  Timer? bannerTimer;

  String searchQuery = '';

  // ============================================================
  // VOICE SEARCH
  // ============================================================
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;

  late AnimationController _pageAnimationController;

  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  late Animation<double> _searchFade;
  late Animation<Offset> _searchSlide;

  late Animation<double> _bannerFade;
  late Animation<double> _bannerScale;

  late Animation<double> _dealFade;
  late Animation<Offset> _dealSlide;

  late Animation<double> _categoryTitleFade;
  late Animation<Offset> _categoryTitleSlide;

  @override
  void initState() {
    super.initState();

    _pageAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _headerFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
    );

    _headerSlide =
        Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.0, 0.22, curve: Curves.easeOutCubic),
          ),
        );

    _searchFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.12, 0.38, curve: Curves.easeOut),
    );

    _searchSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.12, 0.38, curve: Curves.easeOutCubic),
          ),
        );

    _bannerFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.25, 0.55, curve: Curves.easeOut),
    );

    _bannerScale = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(
        parent: _pageAnimationController,
        curve: const Interval(0.25, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _dealFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.40, 0.68, curve: Curves.easeOut),
    );

    _dealSlide = Tween<Offset>(begin: const Offset(0, 0.20), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.40, 0.68, curve: Curves.easeOutCubic),
          ),
        );

    _categoryTitleFade = CurvedAnimation(
      parent: _pageAnimationController,
      curve: const Interval(0.55, 0.80, curve: Curves.easeOut),
    );

    _categoryTitleSlide =
        Tween<Offset>(begin: const Offset(0, 0.18), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _pageAnimationController,
            curve: const Interval(0.55, 0.80, curve: Curves.easeOutCubic),
          ),
        );

    _pageAnimationController.forward();

    startAutoSlider();
    _initSpeech();
  }

  // ------------------------------------------------------------
  // Initialize speech recognizer once. Mic permission is requested
  // automatically by the plugin on first use (Android/iOS). Make sure
  // the RECORD_AUDIO permission (Android) and NSMicrophoneUsageDescription
  // + NSSpeechRecognitionUsageDescription (iOS Info.plist) are added.
  // ------------------------------------------------------------
  Future<void> _initSpeech() async {
    try {
      _speechAvailable = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;

          if (status == 'done' || status == 'notListening') {
            setState(() {
              _isListening = false;
            });
          }
        },
        onError: (error) {
          if (!mounted) return;

          setState(() {
            _isListening = false;
          });

          Get.snackbar(
            "Voice Search",
            "Couldn't hear that. Please try again.",
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: cardBg,
            colorText: Colors.white,
          );
        },
      );
    } catch (_) {
      _speechAvailable = false;
    }

    if (mounted) setState(() {});
  }

  Future<void> _toggleVoiceSearch() async {
    if (!_speechAvailable) {
      Get.snackbar(
        "Voice Search Unavailable",
        "Please enable microphone permission to use voice search.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: cardBg,
        colorText: Colors.white,
      );
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() {
        _isListening = false;
      });
      return;
    }

    setState(() {
      _isListening = true;
    });

    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;

        final recognized = result.recognizedWords;

        searchController.text = recognized;
        searchController.selection = TextSelection.fromPosition(
          TextPosition(offset: recognized.length),
        );

        setState(() {
          searchQuery = recognized.trim().toLowerCase();
        });

        if (result.finalResult) {
          setState(() {
            _isListening = false;
          });
        }
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      cancelOnError: true,
      listenMode: stt.ListenMode.search,
    );
  }

  void startAutoSlider() {
    bannerTimer?.cancel();

    bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!mounted) return;

      final sliders = bannerController.bannerModel?.data.sliders ?? [];

      if (sliders.length <= 1) return;

      final nextPage = (currentPage + 1) % sliders.length;

      if (pageController.hasClients) {
        pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  Future<void> _handleRefresh() async {
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    _pageAnimationController.reset();
    _pageAnimationController.forward();

    startAutoSlider();

    setState(() {});
  }

  @override
  void dispose() {
    bannerTimer?.cancel();
    pageController.dispose();
    searchController.dispose();
    _pageAnimationController.dispose();
    if (_isListening) {
      _speech.stop();
    }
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
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: _topBar(),
                ),
              ),

              Expanded(
                child: RefreshIndicator(
                  color: primary,
                  backgroundColor: _cardBgDyn,
                  onRefresh: _handleRefresh,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),

                            FadeTransition(
                              opacity: _searchFade,
                              child: SlideTransition(
                                position: _searchSlide,
                                child: _searchBarBlock(),
                              ),
                            ),

                            const SizedBox(height: 20),

                            FadeTransition(
                              opacity: _bannerFade,
                              child: ScaleTransition(
                                scale: _bannerScale,
                                child: _banner(),
                              ),
                            ),

                            const SizedBox(height: 24),

                            FadeTransition(
                              opacity: _dealFade,
                              child: SlideTransition(
                                position: _dealSlide,
                                child: _dealOfTheDaySection(),
                              ),
                            ),

                            const SizedBox(height: 24),

                            FadeTransition(
                              opacity: _categoryTitleFade,
                              child: SlideTransition(
                                position: _categoryTitleSlide,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Text(
                                    "Shop by Category",
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: _onBg,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            _categoryGrid(),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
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
  // SEARCH BAR
  // ============================================================

  Widget _searchBarBlock() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: _fieldBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isListening ? primary.withOpacity(0.6) : _fieldBorder,
          ),
        ),
        child: TextField(
          controller: searchController,
          style: TextStyle(color: _onBg, fontSize: 15),
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: InputBorder.none,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: primary,
              size: 24,
            ),
            hintText: _isListening
                ? "Listening..."
                : "Search brands, categories, products...",
            hintStyle: TextStyle(color: _onBgFaint, fontSize: 14),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (searchQuery.isNotEmpty)
                  IconButton(
                    splashRadius: 18,
                    icon: Icon(Icons.close, color: _onBgFaint, size: 20),
                    onPressed: () {
                      searchController.clear();

                      setState(() {
                        searchQuery = '';
                      });
                    },
                  ),
                IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                      key: ValueKey(_isListening),
                      color: _isListening ? primary : _onBgMuted,
                    ),
                  ),
                  onPressed: _toggleVoiceSearch,
                ),
              ],
            ),
          ),
          onChanged: (value) {
            setState(() {
              searchQuery = value.trim().toLowerCase();
            });
          },
        ),
      ),
    );
  }

  // ============================================================
  // DEAL OF THE DAY
  // ============================================================

  Widget _dealOfTheDaySection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [Color(0xFF165A6E), Color(0xFF104454)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: primary.withOpacity(0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ============================================================
            // LEFT CONTENT
            // ============================================================
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // LIMITED TIME + TIMER
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: const Text(
                          "LIMITED TIME",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Flexible(
                        child: Obx(
                          () => Text(
                            "Ends in: ${flashSaleController.formattedTime}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFD700),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 9),

                  // TITLE
                  const Text(
                    "Mega Sale Live! 🔥",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // DESCRIPTION
                  Text(
                    "Get up to 60% off on premium devices, apparel, and lifestyle items.",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.72),
                      fontSize: 11,
                      height: 1.3,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // ============================================================
            // GRAB NOW BUTTON
            // ============================================================
            Obx(
              () => AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(
                    scale: animation,
                    child: FadeTransition(opacity: animation, child: child),
                  );
                },
                child: flashSaleController.isFlashSaleRunning
                    ? ElevatedButton(
                        key: const ValueKey("grab_now"),
                        onPressed: () {
                          Get.to(() => FlashSaleProductScreen());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.black,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 17,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Grab Now",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    : const SizedBox(key: ValueKey("empty_grab")),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _topBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          _animatedPressButton(
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: _fieldBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _fieldBorder),
              ),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _onBg,
                size: 20,
              ),
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Categories",
                  style: TextStyle(
                    color: _onBg,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Discover absolute best deals today",
                  style: TextStyle(color: _onBgMuted, fontSize: 12),
                ),
              ],
            ),
          ),

          _animatedPressButton(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
              );
            },
            child: Stack(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(.35),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.notifications_outlined,
                    color: Colors.black87,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 12,
                  child: _popAnimation(
                    child: Container(
                      height: 10,
                      width: 10,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 1.5),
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
  }

  // ============================================================
  // BANNER
  // ============================================================

  Widget _banner() {
    return Obx(() {
      if (bannerController.isLoading.value) {
        return SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      final sliders = bannerController.bannerModel?.data.sliders ?? [];

      if (sliders.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        children: [
          SizedBox(
            height: 210,
            child: PageView.builder(
              controller: pageController,
              itemCount: sliders.length,
              physics: const BouncingScrollPhysics(),
              onPageChanged: (value) {
                if (!mounted) return;

                setState(() {
                  currentPage = value;
                });
              },
              itemBuilder: (context, index) {
                final item = sliders[index];

                return AnimatedBuilder(
                  animation: pageController,
                  builder: (context, child) {
                    double page = currentPage.toDouble();

                    if (pageController.hasClients &&
                        pageController.position.haveDimensions) {
                      page = pageController.page ?? currentPage.toDouble();
                    }

                    final difference = (page - index).abs();

                    final scale = (1 - (difference * 0.06)).clamp(0.94, 1.0);
                    final opacity = (1 - (difference * 0.25)).clamp(0.72, 1.0);

                    return Transform.scale(
                      scale: scale,
                      child: Opacity(opacity: opacity, child: child),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.28),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _buildBannerImage(item.photo.toString()),

                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomLeft,
                                end: Alignment.topRight,
                                stops: const [0.0, 0.45, 0.75, 1.0],
                                colors: [
                                  Colors.black.withOpacity(.85),
                                  Colors.black.withOpacity(.45),
                                  Colors.black.withOpacity(.12),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),

                          Positioned(
                            left: 22,
                            right: 20,
                            bottom: 20,
                            child: TweenAnimationBuilder<double>(
                              key: ValueKey('${item.title}_$index'),
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: const Duration(milliseconds: 550),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 18 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (item.title.toString().isNotEmpty)
                                    Text(
                                      item.title.toString(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        height: 1.1,
                                      ),
                                    ),

                                  if (item.details.toString().isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      item.details.toString(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(.88),
                                        fontSize: 12,
                                        height: 1.35,
                                        fontWeight: FontWeight.w500,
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
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildBannerImage(String imageUrl) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) {
          return child;
        }

        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return Container(
          color: _cardBgDyn,
          child: Center(
            child: SizedBox(
              height: 26,
              width: 26,
              child: CircularProgressIndicator(
                color: primary,
                strokeWidth: 2.5,
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: _cardBgDyn,
          child: Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              size: 42,
              color: _onBgFainter,
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // CATEGORY GRID
  // ============================================================

  Widget _categoryGrid() {
    return Obx(() {
      if (categoryController.isLoading.value) {
        return Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      }

      if (categoryController.categoryList.isEmpty) {
        return _animatedEmptyState(
          Text(
            "No Categories Found",
            style: TextStyle(color: _onBg, fontSize: 16),
          ),
        );
      }

      final categories = [...categoryController.categoryList]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

      final filteredCategories = searchQuery.isEmpty
          ? categories
          : categories
                .where((c) => c.name.toLowerCase().contains(searchQuery))
                .toList();

      if (filteredCategories.isEmpty) {
        return _animatedEmptyState(
          Text(
            'No categories match "$searchQuery"',
            style: TextStyle(color: _onBgMuted, fontSize: 15),
            textAlign: TextAlign.center,
          ),
        );
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          int crossAxisCount;

          if (constraints.maxWidth < 600) {
            crossAxisCount = 2;
          } else if (constraints.maxWidth < 900) {
            crossAxisCount = 3;
          } else if (constraints.maxWidth < 1200) {
            crossAxisCount = 4;
          } else {
            crossAxisCount = 5;
          }

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: GridView.builder(
              key: ValueKey("${searchQuery}_${filteredCategories.length}"),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              itemCount: filteredCategories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: .78,
              ),
              itemBuilder: (context, index) {
                final category = filteredCategories[index];

                final bool isTrending = index % 3 == 0;

                return _animatedCategoryCard(
                  index: index,
                  category: category,
                  isTrending: isTrending,
                );
              },
            ),
          );
        },
      );
    });
  }

  // ============================================================
  // ANIMATED CATEGORY CARD
  // ============================================================

  Widget _animatedCategoryCard({
    required int index,
    required dynamic category,
    required bool isTrending,
  }) {
    final int delay = (index * 70).clamp(0, 700);

    return TweenAnimationBuilder<double>(
      key: ValueKey("category_${category.name}_$searchQuery"),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 500 + delay),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final curvedValue = Curves.easeOutCubic.transform(value);

        return Opacity(
          opacity: curvedValue,
          child: Transform.translate(
            offset: Offset(0, 35 * (1 - curvedValue)),
            child: Transform.scale(
              scale: 0.94 + (0.06 * curvedValue),
              child: child,
            ),
          ),
        );
      },
      child: _CategoryCardContent(
        category: category,
        isTrending: isTrending,
        primary: primary,
        onBg: _onBg,
        cardBg: _isDark ? Colors.white.withOpacity(.04) : Colors.white,
        cardBorder: _fieldBorder,
        onTap: () {
          Get.to(
            () => getCategoryScreen(category.name),
            transition: Transition.rightToLeft,
            duration: const Duration(milliseconds: 350),
          );
        },
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _animatedEmptyState(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.scale(scale: 0.85 + (0.15 * value), child: child),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Center(child: child),
      ),
    );
  }

  // ============================================================
  // PRESS / RIPPLE BUTTON
  // ============================================================

  Widget _animatedPressButton({
    required VoidCallback onTap,
    required Widget child,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        splashColor: primary.withOpacity(.20),
        highlightColor: primary.withOpacity(.08),
        child: child,
      ),
    );
  }

  // ============================================================
  // POP ANIMATION
  // ============================================================

  Widget _popAnimation({required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 500),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: child,
    );
  }

  // ============================================================
  // CATEGORY SCREENS
  // ============================================================

  Widget getCategoryScreen(String name) {
    switch (name.toLowerCase()) {
      case "men clothing":
        return const ClothingScreen();

      case "women clothing":
        return const WomenClothingScreen();

      case "electronics":
        return const ElectronicsScreen();

      case "sports & entertainment":
        return const SportsEntertainmentScreen();

      case "beauty & personal care":
        return const BeautyScreen();

      case "web themes & templates":
        return const WebScreen();

      case "medicine & health care":
        return const MedHealthScreen();

      case "home & garden":
        return const HGardenScreen();

      case "vehicles & accessories":
        return const VehicleAccessoriesScreen();

      default:
        return AllProductsScreen();
    }
  }
}

// ================================================================
// CATEGORY CARD WIDGET
// ================================================================

class _CategoryCardContent extends StatefulWidget {
  final dynamic category;
  final bool isTrending;
  final Color primary;
  final VoidCallback onTap;
  final Color onBg;
  final Color cardBg;
  final Color cardBorder;

  const _CategoryCardContent({
    required this.category,
    required this.isTrending,
    required this.primary,
    required this.onTap,
    required this.onBg,
    required this.cardBg,
    required this.cardBorder,
  });

  @override
  State<_CategoryCardContent> createState() => _CategoryCardContentState();
}

class _CategoryCardContentState extends State<_CategoryCardContent> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(24),
        splashColor: widget.primary.withOpacity(.15),
        highlightColor: widget.primary.withOpacity(.06),
        onHighlightChanged: (value) {
          setState(() {
            _pressed = value;
          });
        },
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  // Dark → dark glass card
                  // Light → clean white card
                  color: widget.cardBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: widget.cardBorder, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(
                        Theme.of(context).brightness == Brightness.dark
                            ? 0.18
                            : 0.06,
                      ),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // =====================================================
                    // CATEGORY ICON
                    // =====================================================
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.elasticOut,
                      builder: (context, value, child) {
                        return Transform.scale(scale: value, child: child);
                      },
                      child: Container(
                        height: 75,
                        width: 75,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              widget.primary.withOpacity(
                                Theme.of(context).brightness == Brightness.dark
                                    ? 0.25
                                    : 0.14,
                              ),
                              widget.primary.withOpacity(0.01),
                            ],
                          ),
                        ),
                        child: Icon(
                          categoryIconFor(widget.category.name),
                          color: widget.primary,
                          size: 34,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // =====================================================
                    // CATEGORY NAME
                    // =====================================================
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        widget.category.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: widget.onBg,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          letterSpacing: 0.15,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // =====================================================
                    // EXPLORE
                    // =====================================================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Explore",
                          style: TextStyle(
                            color: widget.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: widget.primary,
                          size: 10,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ==========================================================
              // NEW BADGE
              // ==========================================================
              if (widget.isTrending)
                Positioned(
                  top: 10,
                  left: 10,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.orangeAccent.withOpacity(.25),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        "NEW",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .3,
                        ),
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
}
