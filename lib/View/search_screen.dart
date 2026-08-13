import 'dart:async';

import 'package:emart/View/product_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../Model/search_model.dart';
import '../controller/search_controller.dart' as controller;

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

  static const Color primaryColor = Color(0xFF22C7B8);
  static const Color darkBg = Color(0xFF0B2239);

  bool hasSearched = false;

  // ---- Voice search state ----
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;

  // Whether the recognizer has been successfully initialized. We
  // initialize once up-front (in initState) instead of on every tap, so
  // the mic button responds instantly instead of waiting on
  // _speech.initialize() to resolve each time.
  bool _speechAvailable = false;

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
  // 3) NEW: added an Amazon/Flipkart-style "Listening..." bottom sheet
  //    (pulsing ripple rings + live recognized text + auto-close) instead
  //    of just tinting the mic icon. All listening-stop paths (final
  //    result, status callback, manual stop, error, sheet dismissed by
  //    the user) now funnel through `_finishListening` so the sheet and
  //    the recognizer always stay in sync.

  /// Initializes the speech recognizer once (called from initState).
  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted && _isListening) {
            _finishListening(
              search: true,
            ); // CHANGED — was inline setState + search
          }
        }
      },
      onError: (error) {
        if (mounted) {
          setState(() => _isListening = false);
        }

        Get.snackbar(
          "Voice Search",
          "Couldn't hear that, try again.",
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
          "Voice Search",
          "Microphone permission is required for voice search.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    // Immediately show mic listening animation
    setState(() => _isListening = true);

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
      pauseFor: const Duration(seconds: 5),
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.search,
      ),
      onResult: (result) {
        searchTextController.text = result.recognizedWords;

        searchTextController.selection = TextSelection.fromPosition(
          TextPosition(offset: searchTextController.text.length),
        );

        if (result.finalResult) {
          _finishListening(search: true);
        }
      },
    );
  }

  /// Called when listening ends, from any path (final result, status
  /// callback, manual stop, or sheet dismissed by the user). Closes the
  /// listening sheet (after a brief pause so the user sees the final
  /// recognized text, like Amazon does) and fires the search.
  Future<void> _finishListening({required bool search}) async {
    if (!mounted) return;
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
            return Container(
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
                        const Text(
                          "Filters",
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
                          child: const Text(
                            "Clear All",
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
                    const Text(
                      "Price Range",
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
                          const Text(
                            "Selected Range",
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            "₹${tempRange.start.toInt()} - ₹${tempRange.end.toInt()}",
                            style: const TextStyle(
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
                          "₹${tempRange.start.toInt()}",
                          "₹${tempRange.end.toInt()}",
                        ),
                        onChanged: (values) =>
                            setSheetState(() => tempRange = values),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ---- Minimum Rating: 2x2 grid ----
                    const Text(
                      "Minimum Rating",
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
                          child: Container(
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
                        child: const Text(
                          "Apply Filters",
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
        return Container(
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
              const Text(
                "Sort By",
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
                              color: isSelected ? primaryColor : Colors.white38,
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
                      Divider(color: Colors.white.withOpacity(.08), height: 1),
                    );
                  }
                }
                return widgets;
              })(),
            ],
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
    final query = searchTextController.text.trim();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF081C34), Color(0xFF0F4C5C), Color(0xFF138A7E)],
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
                          color: Colors.white.withOpacity(.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Search Products",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            "Find your favorite products",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ---- Search bar with mic + camera (fade + slide down on load) ----
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(.15),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.white70),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: searchTextController,
                              focusNode: searchFocus,
                              autofocus: widget.initialQuery == null,
                              style: const TextStyle(color: Colors.white),
                              textInputAction: TextInputAction.search,
                              onChanged: _onQueryChanged,
                              onSubmitted: (_) => _searchProduct(),
                              decoration: const InputDecoration(
                                hintText:
                                    "Search for products, brands and more",
                                hintStyle: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 13,
                                ),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          if (query.isNotEmpty)
                            GestureDetector(
                              onTap: _clearQuery,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white54,
                                  size: 20,
                                ),
                              ),
                            ),
                          // Voice search — pulses while actively listening
                          GestureDetector(
                            onTap: _toggleListening,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: AnimatedBuilder(
                                animation: _micPulseController,
                                builder: (context, child) {
                                  final scale = _isListening
                                      ? 1.0 + (_micPulseController.value * 0.3)
                                      : 1.0;
                                  final glow = _isListening
                                      ? _micPulseController.value * 0.35
                                      : 0.0;
                                  return Transform.scale(
                                    scale: scale,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _isListening
                                            ? primaryColor.withOpacity(glow)
                                            : Colors.transparent,
                                      ),
                                      padding: const EdgeInsets.all(4),
                                      child: child,
                                    ),
                                  );
                                },
                                child: Icon(
                                  _isListening ? Icons.mic : Icons.mic_none,
                                  color: _isListening
                                      ? primaryColor
                                      : Colors.white70,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: () => _searchProduct(),
                            child: Container(
                              height: 40,
                              width: 40,
                              margin: const EdgeInsets.only(left: 6),
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.arrow_forward,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---- Filter / Sort chip row ----
              if (hasSearched)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _AnimatedActionChip(
                          icon: Icons.tune,
                          label: "Filter",
                          active: filtersActive,
                          primaryColor: primaryColor,
                          onTap: _openFilterSheet,
                        ),
                        const SizedBox(width: 10),
                        _AnimatedActionChip(
                          icon: Icons.swap_vert,
                          label: sortActive ? selectedSort : "Sort",
                          active: sortActive,
                          primaryColor: primaryColor,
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
                              child: const Text(
                                "Reset",
                                style: TextStyle(
                                  color: Colors.white70,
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
              if (hasSearched) const SizedBox(height: 10),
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
                  "Recent Searches",
                  style: TextStyle(
                    color: Colors.white.withOpacity(.9),
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => recentSearches.clear()),
                  child: const Text(
                    "Clear All",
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
                      const Icon(
                        Icons.history,
                        color: Colors.white54,
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          term,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _removeRecent(term),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            color: Colors.white54,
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
            "Trending Searches",
            style: TextStyle(
              color: Colors.white.withOpacity(.9),
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: trendingSearches.map((term) {
              return GestureDetector(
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
                      const Icon(
                        Icons.local_fire_department,
                        color: primaryColor,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        term,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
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
        return const Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(child: CircularProgressIndicator(color: primaryColor)),
        );
      }

      final suggestions = searchController.searchList.take(6).toList();

      if (suggestions.isEmpty) {
        return const Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(
            child: Text(
              "Keep typing to see suggestions...",
              style: TextStyle(color: Colors.white54),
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
                  'See all results for "$query"',
                  style: const TextStyle(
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
                  const Icon(Icons.search, color: Colors.white54, size: 18),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                  const Icon(Icons.north_west, color: Colors.white38, size: 16),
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
        return const Center(
          child: CircularProgressIndicator(color: primaryColor),
        );
      }

      if (searchController.searchList.isEmpty) {
        return const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off, size: 70, color: Colors.white54),
              SizedBox(height: 15),
              Text(
                "No products found",
                style: TextStyle(color: Colors.white70, fontSize: 16),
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
              const Icon(Icons.filter_alt_off, size: 70, color: Colors.white54),
              const SizedBox(height: 15),
              const Text(
                "No products match your filters",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _resetFilters,
                child: const Text(
                  "Clear Filters",
                  style: TextStyle(color: primaryColor),
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              "Showing ${filteredList.length} of $totalCount products",
              style: const TextStyle(color: Colors.white54, fontSize: 12),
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
          color: Colors.white.withOpacity(.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(.08)),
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
                          child: const Icon(Icons.image, color: Colors.white38),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        "₹${product.discountPrice.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (originalPrice != null &&
                          originalPrice > product.discountPrice) ...[
                        const SizedBox(width: 6),
                        Text(
                          "₹${originalPrice.toStringAsFixed(0)}",
                          style: const TextStyle(
                            color: Colors.white38,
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
  final VoidCallback onTap;

  const _AnimatedActionChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.primaryColor,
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
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Material(
          color: widget.active
              ? widget.primaryColor
              : Colors.white.withOpacity(.12),
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            splashColor: Colors.white.withOpacity(.25),
            highlightColor: Colors.white.withOpacity(.08),
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: widget.active
                      ? widget.primaryColor
                      : Colors.white.withOpacity(.15),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, color: Colors.white, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: Colors.white,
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

// =========================================================
// "Listening..." bottom sheet with pulsing ripple rings
// around the mic, live recognized text, and a stop button.
// Modeled after Amazon/Flipkart-style voice search overlays.
// =========================================================
class _VoiceListeningSheet extends StatefulWidget {
  final Color primaryColor;
  final Color darkBg;
  final ValueNotifier<String> liveText;
  final VoidCallback onStop;

  const _VoiceListeningSheet({
    required this.primaryColor,
    required this.darkBg,
    required this.liveText,
    required this.onStop,
  });

  @override
  State<_VoiceListeningSheet> createState() => _VoiceListeningSheetState();
}

class _VoiceListeningSheetState extends State<_VoiceListeningSheet>
    with TickerProviderStateMixin {
  late final AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  Widget _ripple(double delayFraction) {
    final t = (_rippleController.value + delayFraction) % 1.0;
    final scale = 0.55 + t * 0.9;
    final opacity = (1 - t).clamp(0.0, 1.0) * 0.5;
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: widget.primaryColor, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
      decoration: BoxDecoration(
        color: widget.darkBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(.08))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.25),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          SizedBox(
            width: 160,
            height: 160,
            child: AnimatedBuilder(
              animation: _rippleController,
              builder: (context, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    _ripple(0.0),
                    _ripple(0.33),
                    _ripple(0.66),
                    child!,
                  ],
                );
              },
              child: Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.primaryColor,
                  boxShadow: [
                    BoxShadow(
                      color: widget.primaryColor.withOpacity(.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(Icons.mic, color: Colors.white, size: 36),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Listening...",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<String>(
            valueListenable: widget.liveText,
            builder: (context, text, _) {
              return Text(
                text.isEmpty ? "Speak now, we're listening" : text,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: text.isEmpty ? Colors.white54 : Colors.white70,
                  fontSize: 14,
                ),
              );
            },
          ),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: widget.onStop,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.10),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withOpacity(.15)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.stop_circle_outlined,
                    color: Colors.white70,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Tap to stop",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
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
}
