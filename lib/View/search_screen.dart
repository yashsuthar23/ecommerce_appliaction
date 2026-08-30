import 'dart:async';

import 'package:emart/View/product_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../Model/search_model.dart';
import '../controller/search_controller.dart' as controller;

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  final controller.SearchController searchController = Get.put(
    controller.SearchController(),
  );

  final TextEditingController searchTextController = TextEditingController();
  final FocusNode searchFocus = FocusNode();
  Timer? _debounce;

  final List<String> trendingSearches = [
    "Camera",
    "Phone",
    "Shirt",
    "Jacket",
    "Beauty",
  ];

  List<String> recentSearches = [];

  static Color get primaryColor => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF0B2239);

  // ---- Theme-aware colors (recomputed in _refreshTheme every build) ----
  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white54;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = darkBg;
  Color _cardBorder = Colors.white24;
  Color _fieldBg = Colors.white10;
  List<Color> _bgGradient = const [
    Color(0xFF081C34),
    Color(0xFF0F4C5C),
    Color(0xFF138A7E),
  ];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white54;
      _onBgFainter = Colors.white38;
      _cardBg = darkBg;
      _cardBorder = Colors.white24;
      _fieldBg = Colors.white10;
      _bgGradient = const [
        Color(0xFF081C34),
        Color(0xFF0F4C5C),
        Color(0xFF138A7E),
      ];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldBg = const Color(0xFFF1FAF8);
      _bgGradient = const [
        Color(0xFFEFFBF9),
        Color(0xFFE3F5F2),
        Color(0xFFD7EFEA),
      ];
    }
  }

  bool hasSearched = false;

  // ---- Voice search state ----
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  // Whether the recognizer has been successfully initialized. We
  // initialize once up-front (in initState) instead of on every tap, so
  // the mic button responds instantly instead of waiting on
  // _speech.initialize() to resolve each time.
  bool _speechAvailable = false;

  // Live recognized text shown inline in the search bar area while the
  // user is speaking.
  final ValueNotifier<String> _liveVoiceText = ValueNotifier<String>('');

  // If the user hasn't said anything within this window after tapping the
  // mic, listening auto-closes instead of waiting out the full
  // listenFor/pauseFor duration. Cancelled as soon as any speech comes in.
  Timer? _noSpeechTimer;
  static const Duration _noSpeechTimeout = Duration(seconds: 3);

  // ---- Animation: search bar fade + slide down on load ----
  late final AnimationController _headerAnimController;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  // ---- Animation: mic pulse while listening ----
  late final AnimationController _micPulseController;

  /// ---------------- FILTER STATE ----------------
  String selectedSort = "Relevance";
  RangeValues priceRange = const RangeValues(0, 100000);
  double minRating = 0;

  bool get sortActive => selectedSort != "Relevance";

  bool get priceActive => priceRange.start > 0 || priceRange.end < 100000;

  bool get ratingActive => minRating > 0;

  bool get filtersActive => sortActive || priceActive || ratingActive;

  @override
  void initState() {
    super.initState();

    _headerAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _headerFade = CurvedAnimation(
      parent: _headerAnimController,
      curve: Curves.easeOut,
    );
    _headerSlide =
        Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _headerAnimController,
            curve: Curves.easeOutCubic,
          ),
        );
    _headerAnimController.forward();

    _micPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    // Search bar focus glow: repaint the bar whenever focus changes so the
    // border/shadow can animate smoothly between focused/unfocused states.
    searchFocus.addListener(() {
      if (mounted) setState(() {});
    });

    // Pre-warm the speech recognizer once when the screen loads, so the
    // first (and every) mic tap doesn't have to wait on initialize().
    _initSpeech();

    if (widget.initialQuery != null && widget.initialQuery!.trim().isNotEmpty) {
      searchTextController.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _searchProduct());
    }
  }

  @override
  void dispose() {
    _liveVoiceText.dispose();
    _noSpeechTimer?.cancel();
    _debounce?.cancel();
    searchTextController.dispose();
    searchFocus.dispose();
    _headerAnimController.dispose();
    _micPulseController.dispose();
    if (_isListening) _speech.stop();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    final text = value.trim();
    _debounce?.cancel();

    if (text.isEmpty) {
      setState(() => hasSearched = false);
      return;
    }

    setState(() => hasSearched = false);
    _debounce = Timer(const Duration(milliseconds: 400), () {
      searchController.searchProduct(text);
    });
  }

  void _searchProduct([String? overrideText]) {
    final text = (overrideText ?? searchTextController.text).trim();
    if (text.isEmpty) return;

    _debounce?.cancel();
    if (overrideText != null) searchTextController.text = overrideText;

    searchFocus.unfocus();
    searchController.searchProduct(text);
    _addToRecent(text);
    setState(() => hasSearched = true);
  }

  void _addToRecent(String text) {
    setState(() {
      recentSearches.removeWhere((e) => e.toLowerCase() == text.toLowerCase());
      recentSearches.insert(0, text);
      if (recentSearches.length > 8) {
        recentSearches = recentSearches.sublist(0, 8);
      }
    });
  }

  void _removeRecent(String text) {
    setState(() => recentSearches.remove(text));
  }

  void _clearQuery() {
    searchTextController.clear();
    setState(() => hasSearched = false);
  }

  // =========================================================
  // Voice search
  // =========================================================
  //
  // FIX HISTORY:
  // 1) Earlier there was no explicit listenFor/pauseFor, and the
  //    controller only triggered a search when `result.finalResult == true`.
  //    On some devices/OS versions the plugin stops listening (status ==
  //    'done' or 'notListening') WITHOUT ever sending a final result. Fixed
  //    by giving it a generous listenFor/pauseFor window, and — as a safety
  //    net — also triggering the search from whatever text we have as soon
  //    as listening actually stops, instead of relying solely on
  //    finalResult.
  // 2) Tapping the mic felt laggy before the pulse/"listening" UI kicked
  //    in. That's because `_speech.initialize()` (an async call) was being
  //    awaited fresh on every single tap before `_isListening` ever
  //    flipped to true. Fixed by initializing the recognizer once in
  //    initState (`_initSpeech`), and flipping `_isListening = true`
  //    immediately on tap — before the locale lookup / listen() call — so
  //    the UI reacts instantly.
  // 3) An Amazon/Flipkart-style "Listening..." bottom sheet was tried, but
  //    that pattern doesn't fit this layout — the listening state now
  //    renders INLINE, directly in place of the search bar / chip row,
  //    instead of as a modal. `_liveVoiceText` feeds the inline live
  //    transcript, and every stop-path (final result, status callback,
  //    manual stop, error) funnels through `_finishListening` so the
  //    inline UI and the recognizer always stay in sync.

  /// Initializes the speech recognizer once (called from initState).
  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted && _isListening) {
            _finishListening(search: true);
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isListening = false);
        }

        Get.snackbar(
          'voice_search'.tr,
          'couldnt_hear_try_again2'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
    if (mounted) setState(() => _speechAvailable = available);
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      await _finishListening(search: true);
      return;
    }

    if (!_speechAvailable) {
      await _initSpeech();

      if (!_speechAvailable) {
        Get.snackbar(
          'voice_search'.tr,
          'microphone_permission_required'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    // Immediately show mic listening animation (renders inline, see
    // _listeningBar() in build())
    setState(() => _isListening = true);
    _liveVoiceText.value = '';

    String? localeId;

    try {
      final systemLocale = await _speech.systemLocale();
      localeId = systemLocale?.localeId;
    } catch (_) {
      localeId = null;
    }

    _speech.listen(
      localeId: localeId,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 2),
      // 5s -> 2s, faster finalize
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.search,
      ),
      onResult: (result) {
        _noSpeechTimer?.cancel();

        searchTextController.text = result.recognizedWords;
        searchTextController.selection = TextSelection.fromPosition(
          TextPosition(offset: searchTextController.text.length),
        );
        _liveVoiceText.value = result.recognizedWords;

        // Fire search immediately on every partial result (debounced),
        // instead of waiting for finalResult/pauseFor silence.
        final text = result.recognizedWords.trim();
        if (text.isNotEmpty) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(milliseconds: 250), () {
            searchController.searchProduct(text);
            setState(() => hasSearched = true);
          });
        }

        if (result.finalResult) {
          _finishListening(search: true);
        }
      },
    );

    // Auto-close if the user hasn't said anything within _noSpeechTimeout,
    // instead of sitting there listening for the full 30s/5s window.
    _noSpeechTimer?.cancel();
    _noSpeechTimer = Timer(_noSpeechTimeout, () {
      if (!mounted || !_isListening) return;
      if (_liveVoiceText.value.trim().isEmpty) {
        _speech.stop();
        _finishListening(search: false);
      }
    });
  }

  /// Called when listening ends, from any path (final result, status
  /// callback, manual stop, or error). Flips `_isListening` off — which
  /// collapses the inline listening bar back into the normal search bar
  /// state — and fires the search with whatever was recognized.
  Future<void> _finishListening({required bool search}) async {
    if (!mounted) return;
    _noSpeechTimer?.cancel();
    _debounce?.cancel();
    setState(() => _isListening = false);

    final spoken = searchTextController.text.trim();
    if (search && spoken.isNotEmpty) {
      _searchProduct(spoken);
    }
  }

  List<SearchProduct> _applyFilters(List<SearchProduct> source) {
    List<SearchProduct> list = source.where((p) {
      final price = p.discountPrice;
      return price >= priceRange.start && price <= priceRange.end;
    }).toList();

    if (selectedSort == "Price: Low to High") {
      list.sort((a, b) => a.discountPrice.compareTo(b.discountPrice));
    } else if (selectedSort == "Price: High to Low") {
      list.sort((a, b) => b.discountPrice.compareTo(a.discountPrice));
    }
    return list;
  }

  void _resetFilters() {
    setState(() {
      selectedSort = "Relevance";
      priceRange = const RangeValues(0, 100000);
      minRating = 0;
    });
  }

  /// Small helper so both bottom sheets (Filter + Sort) get a consistent
  /// slide-up + fade-in entrance instead of the flat default slide.
  Widget _fadeInSheet({required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, value, c) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 24),
            child: c,
          ),
        );
      },
      child: child,
    );
  }

  // =========================================================
  // FILTER BOTTOM SHEET
  // =========================================================
  void _openFilterSheet() {
    RangeValues tempRange = priceRange;
    double tempRating = minRating;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.55,
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return _fadeInSheet(
              child: Container(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 12,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 28,
                ),
                decoration: const BoxDecoration(
                  color: darkBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Text(
                            'filters'.tr,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                tempRange = const RangeValues(0, 100000);
                                tempRating = 0;
                              });
                            },
                            child: Text(
                              'clear_all2'.tr,
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ---- Price Range ----
                       Text(
                        'price_range'.tr,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                             Text(
                              'selected_range'.tr,
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              "\$${tempRange.start.toInt()} - \$${tempRange.end.toInt()}",
                              style: TextStyle(
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 10,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 18,
                          ),
                          trackHeight: 3,
                        ),
                        child: RangeSlider(
                          values: tempRange,
                          min: 0,
                          max: 100000,
                          divisions: 100,
                          activeColor: primaryColor,
                          inactiveColor: Colors.white.withOpacity(.15),
                          labels: RangeLabels(
                            "\$${tempRange.start.toInt()}",
                            "\$${tempRange.end.toInt()}",
                          ),
                          onChanged: (values) =>
                              setSheetState(() => tempRange = values),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // ---- Minimum Rating: 2x2 grid ----
                       Text(
                        'minimum_rating'.tr,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.8,
                        children: [4.0, 3.0, 2.0, 1.0].map((rating) {
                          final isSelected = tempRating == rating;
                          return InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              setSheetState(() {
                                tempRating = isSelected ? 0 : rating;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor
                                    : Colors.white.withOpacity(.10),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? primaryColor
                                      : Colors.white.withOpacity(.15),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Colors.amber,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    "${rating.toInt()} & up",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),

                      // ---- Apply Button ----
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              priceRange = tempRange;
                              minRating = tempRating;
                            });
                            Get.back();
                          },
                          child:  Text(
                            'apply_filters'.tr,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // =========================================================
  // SORT BOTTOM SHEET (separate from Filters)
  // =========================================================
  void _openSortSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _fadeInSheet(
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            decoration: const BoxDecoration(
              color: darkBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                 Text(
                  'sort_by'.tr,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                ...(() {
                  const options = [
                    "Relevance",
                    "Price: Low to High",
                    "Price: High to Low",
                  ];
                  final widgets = <Widget>[];
                  for (var i = 0; i < options.length; i++) {
                    final option = options[i];
                    final isSelected = selectedSort == option;
                    widgets.add(
                      InkWell(
                        onTap: () {
                          setState(() => selectedSort = option);
                          Get.back();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Icon(
                                isSelected
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                                color: isSelected
                                    ? primaryColor
                                    : Colors.white38,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                option,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (i != options.length - 1) {
                      widgets.add(
                        Divider(
                          color: Colors.white.withOpacity(.08),
                          height: 1,
                        ),
                      );
                    }
                  }
                  return widgets;
                })(),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================================================
  // BUILD
  // =========================================================
  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);
    final query = searchTextController.text.trim();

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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _onBg.withOpacity(.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: _onBg,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'search_products_title'.tr,
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'find_favorite_products'.tr,
                            style: TextStyle(
                              color: _onBgMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      height: 55,
                      decoration: BoxDecoration(
                        color: _fieldBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _isListening
                              ? primaryColor.withOpacity(0.6)
                              : (searchFocus.hasFocus
                              ? primaryColor.withOpacity(0.6)
                              : _cardBorder),
                        ),
                      ),
                      child: TextField(
                        controller: searchTextController,
                        focusNode: searchFocus,
                        autofocus: widget.initialQuery == null,
                        style: TextStyle(
                          color: _onBg,
                          fontSize: 15,
                        ),
                        textAlignVertical: TextAlignVertical.center,
                        textInputAction: TextInputAction.search,
                        onChanged: _onQueryChanged,
                        onSubmitted: (_) => _searchProduct(),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          border: InputBorder.none,
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: searchFocus.hasFocus
                                ? primaryColor
                                : _onBgMuted,
                            size: 24,
                          ),
                          hintText: _isListening
                              ? (_liveVoiceText.value.isEmpty
                              ? "Listening..."
                              : _liveVoiceText.value)
                              : 'search_hint_products_brands'.tr,
                          hintStyle: TextStyle(
                            color: _onBgFaint,
                            fontSize: 14,
                          ),
                          suffixIcon: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (query.isNotEmpty)
                                IconButton(
                                  splashRadius: 18,
                                  icon: Icon(
                                    Icons.close,
                                    color: _onBgFaint,
                                    size: 20,
                                  ),
                                  onPressed: _clearQuery,
                                ),
                              IconButton(
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    _isListening
                                        ? Icons.mic_rounded
                                        : Icons.mic_none_rounded,
                                    key: ValueKey(_isListening),
                                    color: _isListening
                                        ? primaryColor
                                        : _onBgMuted,
                                  ),
                                ),
                                onPressed: _toggleListening,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---- Filter / Sort chip row: slides + fades in once results
              // are showing, instead of popping into the layout. ----
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position:
                    Tween<Offset>(
                      begin: const Offset(0, -0.2),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    child: child,
                  ),
                ),
                child: hasSearched
                    ? Column(
                  key: const ValueKey('filter-sort-row'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _AnimatedActionChip(
                              icon: Icons.tune,
                              label: 'filter'.tr,
                              active: filtersActive,
                              primaryColor: primaryColor,
                              isDark: _isDark,
                              onTap: _openFilterSheet,
                            ),
                            const SizedBox(width: 10),
                            _AnimatedActionChip(
                              icon: Icons.swap_vert,
                              label: sortActive ? selectedSort : 'sort'.tr,
                              active: sortActive,
                              primaryColor: primaryColor,
                              isDark: _isDark,
                              onTap: _openSortSheet,
                            ),
                            if (filtersActive) ...[
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: _resetFilters,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  child: Text(
                                    'reset'.tr,
                                    style: TextStyle(
                                      color: _onBgMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                )
                    : const SizedBox.shrink(key: ValueKey('filter-sort-empty')),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: !hasSearched
                      ? (query.isEmpty
                      ? _landingView()
                      : _suggestionsView(query))
                      : _resultsGrid(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Inline "Listening..." content that swaps in for the normal search row,
  /// directly inside the search bar — no modal/bottom sheet. Shows a
  /// pulsing mic, the live recognized text, and a tap-to-stop button.
  Widget _listeningBarRow() {
    return Row(
      key: const ValueKey('listening-row'),
      children: [
        AnimatedBuilder(
          animation: _micPulseController,
          builder: (context, child) {
            final scale = 1.0 + (_micPulseController.value * 0.25);
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryColor,
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(.5),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(Icons.mic, color: Colors.white, size: 15),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ValueListenableBuilder<String>(
            valueListenable: _liveVoiceText,
            builder: (context, text, _) {
              return Text(
                text.isEmpty ? 'listening_speak_now'.tr : text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: text.isEmpty ? _onBgFaint : _onBg,
                  fontSize: 13.5,
                  fontWeight: text.isEmpty
                      ? FontWeight.normal
                      : FontWeight.w500,
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _toggleListening,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _cardBg,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.stop_rounded,
              color: _onBg,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _landingView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (recentSearches.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'recent_searches'.tr,
                  style: TextStyle(
                    color: _onBg.withOpacity(.9),
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => recentSearches.clear()),
                  child: Text(
                    'clear_all2'.tr,
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...recentSearches.map((term) {
              return InkWell(
                onTap: () => _searchProduct(term),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.history,
                        color: _onBgFaint,
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          term,
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _removeRecent(term),
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            color: _onBgFaint,
                            size: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 20),
          ],
          Text(
            'trending_searches'.tr,
            style: TextStyle(
              color: _onBg.withOpacity(.9),
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: trendingSearches.asMap().entries.map((entry) {
              final index = entry.key;
              final term = entry.value;
              return _AnimatedTrendingChip(
                index: index,
                child: GestureDetector(
                  onTap: () => _searchProduct(term),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(.15),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: primaryColor.withOpacity(.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          color: primaryColor,
                          size: 15,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          term,
                          style: TextStyle(
                            color: _onBg,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _suggestionsView(String query) {
    return Obx(() {
      if (searchController.isLoading.value) {
        return Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(child: CircularProgressIndicator(color: primaryColor)),
        );
      }

      final suggestions = searchController.searchList.take(6).toList();

      if (suggestions.isEmpty) {
        return Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Center(
            child: Text(
              'keep_typing_suggestions'.tr,
              style: TextStyle(color: _onBgFaint),
            ),
          ),
        );
      }

      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(top: 6),
        itemCount: suggestions.length + 1,
        itemBuilder: (context, index) {
          if (index == suggestions.length) {
            return GestureDetector(
              onTap: () => _searchProduct(),
              child: Container(
                margin: const EdgeInsets.only(top: 6, bottom: 20),
                padding: const EdgeInsets.symmetric(vertical: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(.4)),
                ),
                child: Text(
                  'see_all_results_for'.trParams({'query': query}),
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          }

          final product = suggestions[index];
          return GestureDetector(
            onTap: () => _searchProduct(product.name),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.search, color: _onBgFaint, size: 18),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _onBg, fontSize: 14),
                    ),
                  ),
                  Icon(Icons.north_west, color: _onBgFainter, size: 16),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _resultsGrid() {
    return Obx(() {
      if (searchController.isLoading.value) {
        return Center(
          child: CircularProgressIndicator(color: primaryColor),
        );
      }

      if (searchController.searchList.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 70, color: _onBgFaint),
              const SizedBox(height: 15),
              Text(
                'no_products_found2'.tr,
                style: TextStyle(color: _onBgMuted, fontSize: 16),
              ),
            ],
          ),
        );
      }

      final totalCount = searchController.searchList.length;
      final filteredList = _applyFilters(searchController.searchList);

      if (filteredList.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.filter_alt_off, size: 70, color: _onBgFaint),
              const SizedBox(height: 15),
              Text(
                'no_products_match_filters'.tr,
                style: TextStyle(color: _onBgMuted, fontSize: 16),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _resetFilters,
                child: Text(
                  'clear_filters'.tr,
                  style: TextStyle(color: primaryColor),
                ),
              ),
            ],
          ),
        );
      }

      // Key changes whenever the underlying result set changes (new query,
      // sort, price range, or rating filter) so AnimatedSwitcher can
      // cross-fade the old grid out and the new grid in.
      final resultsKey = ValueKey(
        '${searchTextController.text}_${filteredList.length}_'
            '${selectedSort}_${priceRange.start}_${priceRange.end}_$minRating',
      );

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: Column(
          key: resultsKey,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                "Showing ${filteredList.length} of $totalCount products",
                style: TextStyle(color: _onBgFaint, fontSize: 12),
              ),
            ),
            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 20),
                itemCount: filteredList.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  mainAxisExtent: 218,
                ),
                itemBuilder: (context, index) {
                  final SearchProduct product = filteredList[index];
                  return _productCard(product, index);
                },
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _productCard(SearchProduct product, int index) {
    final double? originalPrice =
    product.previousPrice != null &&
        product.previousPrice! > product.discountPrice
        ? product.previousPrice
        : null;
    const double rating = 4.8;
    final int? discountPercent = originalPrice != null && originalPrice > 0
        ? (100 - (product.discountPrice / originalPrice * 100)).round()
        : null;

    return _AnimatedProductCard(
      index: index,
      onTap: () => Get.to(() => ProductDetailsScreen(productId: product.id)),
      child: Container(
        decoration: BoxDecoration(
          color: _fieldBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'search_product_${product.id}_$index',
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: SizedBox(
                      height: 110,
                      width: double.infinity,
                      child: Image.network(
                        product.photo,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.black12,
                          child: Icon(Icons.image, color: _onBgFainter),
                        ),
                      ),
                    ),
                  ),
                ),
                if (discountPercent != null && discountPercent > 0)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.redAccent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        "🔥$discountPercent% OFF",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(.55),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 3),
                        Text(
                          rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _onBg,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        "\$${product.discountPrice.toStringAsFixed(0)}",
                        style: TextStyle(
                          color: primaryColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (originalPrice != null &&
                          originalPrice > product.discountPrice) ...[
                        const SizedBox(width: 6),
                        Text(
                          "\$${originalPrice.toStringAsFixed(0)}",
                          style: TextStyle(
                            color: _onBgFainter,
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================
// Animated action chip (Filter / Sort): scale down on press
// + Material ripple on tap.
// =========================================================
class _AnimatedActionChip extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool active;
  final Color primaryColor;
  final bool isDark;
  final VoidCallback onTap;

  const _AnimatedActionChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.primaryColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_AnimatedActionChip> createState() => _AnimatedActionChipState();
}
class _AnimatedActionChipState extends State<_AnimatedActionChip> {
  double _scale = 1.0;

  void _onTapDown(_) => setState(() => _scale = 0.94);

  void _onTapUp(_) => setState(() => _scale = 1.0);

  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    final bool isDark =
        Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor = widget.active
        ? widget.primaryColor
        : isDark
        ? Colors.white.withOpacity(.12)
        : const Color(0xFFE8F4F2);

    final Color borderColor = widget.active
        ? widget.primaryColor
        : isDark
        ? Colors.white.withOpacity(.15)
        : const Color(0xFFC8E2DE);

    final Color contentColor = widget.active
        ? Colors.white
        : isDark
        ? Colors.white
        : const Color(0xFF244B50);

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Material(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            splashColor: isDark
                ? Colors.white.withOpacity(.25)
                : widget.primaryColor.withOpacity(.12),
            highlightColor: isDark
                ? Colors.white.withOpacity(.08)
                : widget.primaryColor.withOpacity(.06),
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: borderColor,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    widget.icon,
                    color: contentColor,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: TextStyle(
                      color: contentColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  if (widget.active) ...[
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =========================================================
// Trending search chip wrapper: staggered fade + scale-in
// entrance (each chip pops in slightly after the previous one).
// =========================================================
class _AnimatedTrendingChip extends StatefulWidget {
  final Widget child;
  final int index;

  const _AnimatedTrendingChip({required this.child, required this.index});

  @override
  State<_AnimatedTrendingChip> createState() => _AnimatedTrendingChipState();
}

class _AnimatedTrendingChipState extends State<_AnimatedTrendingChip> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: 60 * widget.index);
    Future.delayed(delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _visible ? 1.0 : 0.7,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// =========================================================
// Animated product card wrapper: staggered fade + slide-up
// entrance, plus scale on tap.
// =========================================================
class _AnimatedProductCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final int index;

  const _AnimatedProductCard({
    required this.child,
    required this.onTap,
    required this.index,
  });

  @override
  State<_AnimatedProductCard> createState() => _AnimatedProductCardState();
}

class _AnimatedProductCardState extends State<_AnimatedProductCard> {
  double _scale = 1.0;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    final delay = Duration(milliseconds: 40 * (widget.index % 12));
    Future.delayed(delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  void _onTapDown(_) => setState(() => _scale = 0.96);

  void _onTapUp(_) => setState(() => _scale = 1.0);

  void _onTapCancel() => setState(() => _scale = 1.0);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedSlide(
          offset: _visible ? Offset.zero : const Offset(0, 0.15),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          child: AnimatedOpacity(
            opacity: _visible ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}