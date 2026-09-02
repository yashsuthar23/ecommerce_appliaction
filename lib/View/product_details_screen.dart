import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:emart/Model/product_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

// NOTE: youtube_player_flutter is intentionally NOT used/imported.
// It only supports Android/iOS/Web and breaks Windows/macOS/Linux
// desktop builds. YouTube links are opened externally instead — see
// _openVideoFullScreen below.

import '../Controller/cart_controller.dart';
import '../Controller/product_detail_controller.dart';
import '../Controller/related_product_controller.dart';
import '../Controller/wishlist_controller.dart';
import '../Model/cart_model.dart' as cart;
import '../Model/product_detail_model.dart';
import '../Model/wishlist_model.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'emi_options_sheet.dart';
import 'cart_screen.dart';
import '../Controller/theme_controller.dart';
import 'category_screen.dart'; // for CategoryScreenHelpers.trackRecentlyViewed

/// Small state machine used to morph the Add To Cart / Buy Now buttons
/// through idle -> loading -> success, instead of a static label.
enum _CartButtonState { idle, loading, success }

class ProductDetailsScreen extends StatefulWidget {
  final int productId;

  const ProductDetailsScreen({
    super.key,
    required this.productId,
    Data? dummyProduct,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF081C2D);

  bool _isDark = true;
  bool _fbtAddedToCart = false;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white70;
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.12);
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.10);
  List<Color> _bgGradient = const [
    Color(0xFF081C2D),
    Color(0xFF0F4C5C),
    Color(0xFF19C5B8),
  ];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white70;
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.12);
      _cardBorder = Colors.white.withOpacity(.08);
      _fieldBg = Colors.white.withOpacity(.10);
      _bgGradient = const [
        Color(0xFF081C2D),
        Color(0xFF0F4C5C),
        Color(0xFF19C5B8),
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

  // Store / warehouse location — update with your actual store coordinates
  static const double _storeLat = 23.0225; // apna actual store lat
  static const double _storeLng = 72.5714; // apna actual store lng

  // ---------------------------------------------------------------------
  // Minimum order amount required for EMI to be offered at all.
  // Amazon/Flipkart-style — below this, "No Cost EMI" and "View EMI Plans"
  // show greyed out with an "Available on orders above \$X" note, and
  // tapping shows a snackbar instead of opening the EMI widget.
  // Change this ONE value (e.g. 500 or 1500) to update the threshold
  // everywhere it's used.
  // ---------------------------------------------------------------------
  static const double _emiMinAmount = 1000;

  late ProductDetailController controller;
  late RelatedProductController relatedController;
  late WishlistController wishlistController;
  late CartController cartController;

  bool isReadMore = false;
  bool isHowItWorksExpanded = false;
  int selectedImage = 0;
  int selectedTab = 0;
  Timer? autoImageTimer;
  String? _deliveryAreaText;
  double? _deliveryLat;
  double? _deliveryLng;
  double? _deliveryDistanceKm;
  Map<String, String> selectedAttributes = {};

  // Local "pre-add" quantity — only relevant BEFORE the product exists in
  // the cart. Once the currently-selected variant is in the cart, the
  // quantity selector reads/writes cartController directly instead (see
  // buildQuantitySelector / _findCartIndexForCurrentSelection below), so
  // Product Details and Cart/Payment always show the exact same number.
  int quantity = 1;

  // Bumped every time the wishlist heart is tapped, purely to drive the
  // pop animation below (see _PopOnChange).
  int _wishlistPulseTick = 0;

  // 🆕 Key so the AppBar share icon can trigger its own bounce animation
  // from the onPressed handler below (see _BounceIcon).
  final GlobalKey<_BounceIconState> _shareIconKey =
      GlobalKey<_BounceIconState>();

  // Add To Cart / Buy Now button morph state (idle -> loading -> success).
  _CartButtonState _addToCartState = _CartButtonState.idle;
  _CartButtonState _buyNowState = _CartButtonState.idle;

  /// ---------------------------------------------------------------------
  /// Delivery Check state
  /// ---------------------------------------------------------------------

  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _newsletterEmailController =
      TextEditingController();

  bool _checkingDelivery = false;
  String? _deliveryError;
  DateTime? _estimatedDeliveryDate;
  bool? _codAvailableForPincode;
  String _reviewRatingFilter = 'All'; // 'All', '5', '4', '3', '2', '1'

  /// ---------------------------------------------------------------------
  /// Frequently Bought Together state
  /// ---------------------------------------------------------------------
  final Set<int> _frequentlyBoughtSelected = {};
  bool _fbtInitialized = false;

  /// ---------------------------------------------------------------------
  /// Compare Products state
  /// ---------------------------------------------------------------------
  final Set<int> _compareSelected =
      {}; // indexes into relatedController.relatedProducts

  /// ---------------------------------------------------------------------
  /// Notify Me (out-of-stock) state
  /// ---------------------------------------------------------------------
  bool _notifyMeRequested = false;

  /// ---------------------------------------------------------------------
  /// Offers & EMI section state
  /// ---------------------------------------------------------------------
  bool _showAllOffers = false;
  bool _emiPlansLoading = false;

  static const Map<String, String> _bankCodeNames = {
    'HDFC': 'HDFC Bank',
    'ICIC': 'ICICI Bank',
    'UTIB': 'Axis Bank',
    'SBIN': 'SBI Card',
    'KKBK': 'Kotak Mahindra Bank',
    'INDB': 'IndusInd Bank',
    'YESB': 'Yes Bank',
    'RATN': 'RBL Bank',
    'IDFB': 'IDFC First Bank',
    'STANC': 'Standard Chartered',
    'HSBC': 'HSBC Bank',
    'CITI': 'Citibank',
  };

  static const Set<int> _noCostTenures = {3, 6};

  static final RegExp _youtubeRegExp = RegExp(
    r'^.*(?:youtu\.be\/|youtube\.com\/(?:embed\/|v\/|watch\?v=|watch\?.+&v=))([^#&?\/\s]{11}).*$',
  );

  @override
  void initState() {
    super.initState();

    // Track this product as recently viewed regardless of entry point
    // (search, category, related products, wishlist, etc.)
    CategoryScreenHelpers.trackRecentlyViewed(widget.productId);

    controller = Get.isRegistered<ProductDetailController>()
        ? Get.find<ProductDetailController>()
        : Get.put(ProductDetailController());

    relatedController = Get.isRegistered<RelatedProductController>()
        ? Get.find<RelatedProductController>()
        : Get.put(RelatedProductController());

    wishlistController = Get.isRegistered<WishlistController>()
        ? Get.find<WishlistController>()
        : Get.put(WishlistController());

    cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      controller.reset();
      await controller.fetchProductDetail(widget.productId);
      await relatedController.fetchRelatedProducts(widget.productId);
      _startAutoImageSlider();

      // 🆕 If this product is already in the cart, pre-select its attributes
      // so the quantity selector reflects the real cart qty instead of
      // resetting to 1 on every fresh screen instance.
      _syncSelectedAttributesFromCart();
    });
  }

  void _startAutoImageSlider() {
    autoImageTimer?.cancel();
    autoImageTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final detail = controller.productDetail.value;
      if (detail == null) return;

      final images = [
        detail.data.product.photo,
        ...detail.data.gallery.map((e) => e.photo),
      ];

      if (images.isEmpty) return;

      setState(() {
        selectedImage = (selectedImage + 1) % images.length;
      });
    });
  }

  bool isWishlisted(int productId) {
    return wishlistController.wishlist.any((e) => e.id == productId);
  }

  @override
  void dispose() {
    autoImageTimer?.cancel();
    _pincodeController.dispose();
    _newsletterEmailController.dispose();
    super.dispose();
  }

  /// ---------------------------------------------------------------------
  /// Finds the index (in cartController.cartItems) of the cart line that
  /// matches this product + the currently selected attribute combination.
  /// Returns -1 if that exact combination isn't in the cart yet.
  ///
  /// This is what lets the on-screen quantity stepper act directly on the
  /// cart once the item is already there, instead of on a disconnected
  /// local `quantity` value — so Product Details, Cart, and Payment all
  /// stay in sync no matter which screen you change the qty from.
  /// ---------------------------------------------------------------------
  int _findCartIndexForCurrentSelection(Product product) {
    for (int i = 0; i < cartController.cartItems.length; i++) {
      final item = cartController.cartItems[i];
      if (item.itemId != product.id) continue;

      final itemAttrMap = <String, String>{
        for (final attr in item.attributes)
          if (attr.options.isNotEmpty) attr.name: attr.options.first.name,
      };

      if (itemAttrMap.length != selectedAttributes.length) continue;

      bool allMatch = true;
      itemAttrMap.forEach((key, value) {
        if (selectedAttributes[key] != value) allMatch = false;
      });

      if (allMatch) return i;
    }
    return -1;
  }

  bool _addToCart({bool requireAttributes = true}) {
    final detail = controller.productDetail.value;
    if (detail == null) return false;

    final product = detail.data.product;

    // Never allow adding an out-of-stock product to cart
    if (product.stock <= 0) {
      Get.snackbar(
        "Out of Stock",
        "This product is currently unavailable",
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    /// Only Buy Now will validate attributes
    if (requireAttributes) {
      for (final attr in detail.data.attributes) {
        if (attr.options.isEmpty) continue; // skip broken/empty attributes
        if (!selectedAttributes.containsKey(attr.name)) {
          Get.snackbar(
            "Select ${attr.name}",
            "Please select ${attr.name}",
            snackPosition: SnackPosition.BOTTOM,
          );
          return false;
        }
      }
    }

    // If this exact product + attribute combination is already in the
    // cart, bump its quantity instead of inserting a duplicate line.
    final existingIndex = _findCartIndexForCurrentSelection(product);
    if (existingIndex != -1) {
      final existingItem = cartController.cartItems[existingIndex];
      final newQty = existingItem.qty + quantity;
      if (newQty > product.stock) {
        Get.snackbar(
          "Limited Stock",
          "Only ${product.stock} left in stock",
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
      for (int i = 0; i < quantity; i++) {
        cartController.increaseQty(existingIndex);
      }
      return true;
    }

    cartController.addToCart(
      cart.CartItem(
        cartId: DateTime.now().millisecondsSinceEpoch,
        qty: quantity,
        itemId: product.id,
        name: product.name,
        slug: product.slug,
        photo: product.photo,
        discountPrice: product.discountPrice,
        previousPrice: 0,
        gstRate: detail.data.product.gstRate,

        // Empty attributes for Add To Cart
        attributes: requireAttributes
            ? detail.data.attributes.where((attr) => attr.options.isNotEmpty)
              /// skip empty-options attrs
              .map((attr) {
                final option = attr.options.firstWhere(
                  (o) => o.name == selectedAttributes[attr.name],
                );

                return cart.Attribute(
                  id: attr.id,
                  itemId: product.id,
                  name: attr.name,
                  keyword: attr.keyword,
                  options: [
                    cart.Option(
                      id: option.id,
                      attributeId: attr.id,
                      name: option.name,
                      price: option.price,
                      keyword: option.keyword,
                      stock: option.stock,
                    ),
                  ],
                );
              }).toList()
            : [],
      ),
    );

    return true;
  }

  /// ---------------------------------------------------------------------
  /// Add To Cart button tap handler — drives the idle -> loading ->
  /// success morph animation on the bottom bar button.
  /// ---------------------------------------------------------------------
  Future<void> _handleAddToCartTap() async {
    if (_addToCartState == _CartButtonState.loading) return;

    final added = _addToCart(requireAttributes: false);
    if (!added) return;

    setState(() => _addToCartState = _CartButtonState.loading);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    setState(
      () => _addToCartState = _CartButtonState.idle,
    ); // 🆕 back to idle — real state now comes from cart data
    Get.snackbar(
      "Success",
      "Product added to cart successfully",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  /// ---------------------------------------------------------------------
  /// Buy Now button tap handler — brief loading pulse before navigating
  /// to the cart screen.
  /// ---------------------------------------------------------------------
  Future<void> _handleBuyNowTap() async {
    if (_buyNowState != _CartButtonState.idle) return;

    final added = _addToCart(requireAttributes: true);
    if (!added) return;

    setState(() => _buyNowState = _CartButtonState.loading);
    await Future.delayed(const Duration(milliseconds: 380));
    if (!mounted) return;

    setState(() => _buyNowState = _CartButtonState.idle);
    Get.to(() => const CartScreen());
  }

  /// ---------------------------------------------------------------------
  /// Notify Me logic (out-of-stock alert subscription)
  /// ---------------------------------------------------------------------
  void _handleNotifyMe(Product product) {
    if (_notifyMeRequested) {
      Get.snackbar(
        "Already Subscribed",
        "We'll email you the moment this is back in stock",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _notifyMeRequested = true);

    Get.snackbar(
      "Notify Me",
      "We'll alert you when '${product.name}' is back in stock",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: primary,
      colorText: Colors.black,
    );

    // TODO: wire this up to a real notify-me/subscribe backend endpoint
    // once available, e.g. NotifyApi.subscribe(productId: product.id)
  }

  /// ---------------------------------------------------------------------
  /// Geocoding with fallback chain (OpenStreetMap Nominatim, free, no key)
  /// ---------------------------------------------------------------------
  Future<(double, double)?> _geocodeWithFallback({
    required String pincode,
    required String district,
    required String state,
  }) async {
    const headers = {"User-Agent": "eMartApp/1.0"};

    Future<(double, double)?> tryQuery(Uri uri) async {
      try {
        final res = await http.get(uri, headers: headers);
        if (res.statusCode != 200) return null;
        final data = jsonDecode(res.body);
        if (data is List && data.isNotEmpty) {
          final lat = double.tryParse(data[0]['lat'].toString());
          final lng = double.tryParse(data[0]['lon'].toString());
          if (lat != null && lng != null) return (lat, lng);
        }
      } catch (e) {
        debugPrint("GEOCODE ERROR: $e");
      }
      return null;
    }

    // 1. Postal-code level lookup
    final byPincode = await tryQuery(
      Uri.parse(
        "https://nominatim.openstreetmap.org/search?format=json&postalcode=$pincode&country=India",
      ),
    );
    if (byPincode != null) return byPincode;

    // 2. District + State free-text search
    if (district.trim().isNotEmpty) {
      final byDistrict = await tryQuery(
        Uri.parse(
          "https://nominatim.openstreetmap.org/search"
          "?format=json&q=${Uri.encodeComponent("$district, $state, India")}",
        ),
      );
      if (byDistrict != null) return byDistrict;
    }

    // 3. State-only search (last resort — still better than nothing)
    if (state.trim().isNotEmpty) {
      final byState = await tryQuery(
        Uri.parse(
          "https://nominatim.openstreetmap.org/search"
          "?format=json&q=${Uri.encodeComponent("$state, India")}",
        ),
      );
      if (byState != null) return byState;
    }

    return null;
  }

  /// ---------------------------------------------------------------------
  /// Delivery Check logic
  /// ---------------------------------------------------------------------
  Future<void> _checkDelivery() async {
    final pincode = _pincodeController.text.trim();
    FocusScope.of(context).unfocus();

    final pincodeRegex = RegExp(r'^[1-9][0-9]{5}$');
    if (!pincodeRegex.hasMatch(pincode)) {
      setState(() {
        _deliveryError = "Enter a valid 6-digit pincode";
        _estimatedDeliveryDate = null;
        _codAvailableForPincode = null;
        _deliveryAreaText = null;
        _deliveryLat = null;
        _deliveryLng = null;
      });
      return;
    }

    setState(() {
      _checkingDelivery = true;
      _deliveryError = null;
    });

    try {
      ///  Validate pincode + get real district/state (India Post API)
      final postRes = await http.get(
        Uri.parse("https://api.postalpincode.in/pincode/$pincode"),
      );

      if (postRes.statusCode != 200) throw Exception("Pincode lookup failed");

      final postData = jsonDecode(postRes.body);
      final result = (postData is List && postData.isNotEmpty)
          ? postData[0]
          : null;
      final offices = result?['PostOffice'] as List?;

      if (result == null ||
          result['Status'] != 'Success' ||
          offices == null ||
          offices.isEmpty) {
        if (!mounted) return;
        setState(() {
          _checkingDelivery = false;
          _deliveryError = "Delivery not available at this pincode";
          _estimatedDeliveryDate = null;
          _codAvailableForPincode = null;
          _deliveryAreaText = null;
          _deliveryLat = null;
          _deliveryLng = null;
        });
        return;
      }

      final office = offices[0];
      final district = (office['District'] ?? '').toString();
      final state = (office['State'] ?? '').toString();
      final areaText = "$district, $state";

      ///  Geocode pincode -> lat/lng, with a fallback chain since the
      ///  postal-code index alone misses a lot of villages/small towns —
      ///  see _geocodeWithFallback for the reasoning.
      double? lat;
      double? lng;
      final geo = await _geocodeWithFallback(
        pincode: pincode,
        district: district,
        state: state,
      );
      if (geo != null) {
        lat = geo.$1;
        lng = geo.$2;
      }

      /// Delivery estimate based on real distance from store
      int daysToDeliver;
      double? distanceKm;

      if (lat != null && lng != null) {
        distanceKm = _distanceInKm(_storeLat, _storeLng, lat, lng);

        if (distanceKm <= 15) {
          daysToDeliver = 1; // very near — next day
        } else if (distanceKm <= 100) {
          daysToDeliver = 2;
        } else if (distanceKm <= 400) {
          daysToDeliver = 4;
        } else if (distanceKm <= 1000) {
          daysToDeliver = 6;
        } else {
          daysToDeliver = 8;
        }
      } else {
        /// Fallback if geocoding failed entirely — use state check
        final bool sameState = state.toLowerCase().contains('gujarat');
        daysToDeliver = sameState ? 4 : 7;
      }

      const codAvailable =
          true; // update once backend gives real COD-by-pincode data

      if (!mounted) return;
      setState(() {
        _estimatedDeliveryDate = DateTime.now().add(
          Duration(days: daysToDeliver),
        );
        _codAvailableForPincode = codAvailable;
        _deliveryAreaText = areaText;
        _deliveryLat = lat;
        _deliveryLng = lng;
        _deliveryDistanceKm = distanceKm;
        _checkingDelivery = false;
      });
    } catch (e) {
      debugPrint("DELIVERY CHECK ERROR: $e");
      if (!mounted) return;
      setState(() {
        _checkingDelivery = false;
        _deliveryError = "Could not check delivery. Try again.";
        _estimatedDeliveryDate = null;
        _codAvailableForPincode = null;
        _deliveryAreaText = null;
        _deliveryLat = null;
        _deliveryLng = null;
      });
    }
  }

  String _formatEstimatedDate(DateTime date) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  /// Haversine formula — returns distance in KM between two lat/lng points
  double _distanceInKm(double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371; // km
    final dLat = _degToRad(lat2 - lat1);
    final dLng = _degToRad(lng2 - lng1);

    final a =
        (sin(dLat / 2) * sin(dLat / 2)) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLng / 2) *
            sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));

    return earthRadius * c;
  }

  double _degToRad(double deg) => deg * (pi / 180);

  /// ---------------------------------------------------------------------
  /// "View EMI Offers" / "No Cost EMI" fetch real bank-wise EMI plans from
  /// Razorpay's /v1/methods API and show them in EmiOptionsSheet. Below
  /// `_emiMinAmount` nothing happens; the user just gets an "EMI Not
  /// Available" snackbar.
  /// ---------------------------------------------------------------------
  Future<List<EmiBank>> _fetchRazorpayEmiBanks(double amount) async {
    final uri = Uri.parse('https://api.razorpay.com/v1/methods');
    final authHeader =
        'Basic ${base64Encode(utf8.encode('rzp_test_TGR1cLywHjk9Mf:'))}';

    final res = await http.get(uri, headers: {'Authorization': authHeader});

    // TEMP DEBUG — remove once EMI setup is confirmed working
    debugPrint("RAZORPAY STATUS: ${res.statusCode}");
    debugPrint("RAZORPAY BODY: ${res.body}");

    if (res.statusCode != 200) {
      throw Exception('Razorpay methods API failed: ${res.statusCode}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final emiOptionsRaw = data['emi_options'];
    final emiOptions = (emiOptionsRaw is Map<String, dynamic>)
        ? (emiOptionsRaw['credit_card'] as Map<String, dynamic>?) ?? {}
        : <String, dynamic>{};

    // TEMP DEBUG
    debugPrint("EMI OPTIONS FOUND: ${emiOptions.keys.toList()}");

    final banks = <EmiBank>[];

    emiOptions.forEach((bankCode, plansRaw) {
      final plans = plansRaw as Map<String, dynamic>;
      final bankName = _bankCodeNames[bankCode] ?? bankCode;

      final emiPlans = <EmiPlan>[];
      plans.forEach((tenureStr, planInfo) {
        final months = int.tryParse(tenureStr) ?? 0;
        if (months <= 0) return;

        final interest =
            (planInfo is Map
                ? (planInfo['interest'] as num?)?.toDouble()
                : null) ??
            0;
        final isNoCost = _noCostTenures.contains(months) && interest > 0;

        final emiAmount = isNoCost
            ? amount / months
            : _emiForMonths(amount, months, interest);

        emiPlans.add(
          EmiPlan(
            duration: "$months months",
            interestRate: isNoCost ? 0 : interest,
            emiAmount: emiAmount,
            noCost: isNoCost,
          ),
        );
      });

      if (emiPlans.isNotEmpty) {
        emiPlans.sort(
          (a, b) => int.parse(
            a.duration.split(' ')[0],
          ).compareTo(int.parse(b.duration.split(' ')[0])),
        );
        banks.add(EmiBank(name: bankName, logoAsset: '', plans: emiPlans));
      }
    });

    // TEMP DEBUG
    debugPrint("BANKS PARSED: ${banks.length}");

    return banks;
  }

  double _emiForMonths(double principal, int months, double annualRate) {
    if (annualRate == 0) return principal / months;
    final r = annualRate / 12 / 100;
    final factor = pow(1 + r, months);
    return principal * r * factor / (factor - 1);
  }

  /// Fallback sample EMI banks — used only when the Razorpay dashboard
  /// hasn't been configured with real EMI plans yet (emi_options comes
  /// back empty). Keeps the feature demoable/testable; swap out once
  /// dashboard EMI setup (Account & Settings → Payment Methods → EMI)
  /// is completed on the live key.
  List<EmiBank> _buildFallbackEmiBanks(double amount) {
    EmiPlan plan(int months, double rate, {bool noCost = false}) {
      final emi = noCost
          ? amount / months
          : _emiForMonths(amount, months, rate);
      return EmiPlan(
        duration: "$months months",
        interestRate: noCost ? 0 : rate,
        emiAmount: emi,
        noCost: noCost,
      );
    }

    return [
      EmiBank(
        name: "HDFC Bank Credit Card",
        logoAsset: '',
        plans: [
          plan(3, 0, noCost: true),
          plan(6, 0, noCost: true),
          plan(9, 13.5),
          plan(12, 14),
        ],
      ),
      EmiBank(
        name: "ICICI Bank Credit Card",
        logoAsset: '',
        plans: [
          plan(3, 0, noCost: true),
          plan(6, 0, noCost: true),
          plan(9, 13),
          plan(12, 13.5),
        ],
      ),
      EmiBank(
        name: "Axis Bank Credit Card",
        logoAsset: '',
        processingFee: 199,
        plans: [plan(3, 14), plan(6, 14), plan(9, 14.5), plan(12, 14.8)],
      ),
      EmiBank(
        name: "SBI Card",
        logoAsset: '',
        processingFee: 99,
        plans: [
          plan(3, 0, noCost: true),
          plan(6, 0, noCost: true),
          plan(9, 12.5),
          plan(12, 13),
        ],
      ),
    ];
  }

  void _toggleEmiWidget(Product product, {bool noCostOnly = false}) async {
    // ============================================================
    // EMI MINIMUM AMOUNT CHECK
    // ============================================================

    if (product.discountPrice < _emiMinAmount) {
      Get.snackbar(
        "EMI Not Available",
        "EMI options are available on orders above "
            "\$${_emiMinAmount.toStringAsFixed(0)}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    // ============================================================
    // SHOW LOADING
    // ============================================================

    if (mounted) {
      setState(() {
        _emiPlansLoading = true;
      });
    }

    List<EmiBank> banks;

    // ============================================================
    // FETCH RAZORPAY EMI PLANS
    // ============================================================

    try {
      banks = await _fetchRazorpayEmiBanks(product.discountPrice);

      if (banks.isEmpty) {
        throw Exception('No EMI plans configured on Razorpay dashboard');
      }
    } catch (e) {
      debugPrint("RAZORPAY EMI FETCH ERROR: $e");

      // ==========================================================
      // FALLBACK EMI PLANS
      // ==========================================================

      banks = _buildFallbackEmiBanks(product.discountPrice);
    }

    // ============================================================
    // STOP LOADING
    // ============================================================

    if (!mounted) return;

    setState(() {
      _emiPlansLoading = false;
    });

    // ============================================================
    // OPEN EMI SHEET
    // ============================================================

    final selection = await EmiOptionsSheet.show(
      context,
      productPrice: product.discountPrice,
      banks: banks,
      noCostOnly: noCostOnly,
    );

    // ============================================================
    // USER CONFIRMED EMI
    // ============================================================

    if (selection == null || !mounted) {
      return;
    }

    Get.snackbar(
      "EMI Selected",
      "${selection.plan.duration} · "
          "\$${selection.plan.emiAmount.toStringAsFixed(0)}/mo "
          "via ${selection.bank.name}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: primary,
      colorText: Colors.black,
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }

  /// ---------------------------------------------------------------------
  /// Delivery Check widget (pincode input + result)
  /// ---------------------------------------------------------------------
  Widget buildDeliveryCheck() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.local_shipping_outlined, color: primary, size: 20),
            SizedBox(width: 8),
            Text(
              "Check Delivery",
              style: TextStyle(
                color: _onBg,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _cardBorder,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _deliveryError != null
                        ? Colors.redAccent
                        : _onBgFainter,
                  ),
                ),
                child: TextField(
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  style: TextStyle(color: _onBg),
                  decoration: InputDecoration(
                    counterText: "",
                    hintText: 'enter_pincode'.tr,
                    hintStyle: TextStyle(color: _onBgFainter),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _checkDelivery(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _checkingDelivery ? null : _checkDelivery,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: _checkingDelivery
                    ? const SizedBox(
                        key: ValueKey("checking"),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Text(
                        "Check",
                        key: ValueKey("check_label"),
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
        if (_deliveryError != null) ...[
          const SizedBox(height: 10),
          Text(
            _deliveryError!,
            style: const TextStyle(color: Colors.redAccent, fontSize: 13),
          ),
        ],
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SizeTransition(
              sizeFactor: anim,
              axisAlignment: -1,
              child: child,
            ),
          ),
          child: _estimatedDeliveryDate == null
              ? const SizedBox.shrink(key: ValueKey("no_delivery"))
              : Column(
                  key: const ValueKey("delivery_result"),
                  children: [
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: primary.withOpacity(.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: primary.withOpacity(.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.event_available,
                                color: primary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "Delivery by ${_formatEstimatedDate(_estimatedDeliveryDate!)}",
                                  style: TextStyle(
                                    color: _onBg,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                _codAvailableForPincode == true
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: _codAvailableForPincode == true
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _codAvailableForPincode == true
                                    ? "Cash on Delivery available"
                                    : "Cash on Delivery not available",
                                style: TextStyle(
                                  color: _onBgMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          if (_deliveryAreaText != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  color: primary,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    "Delivering to: $_deliveryAreaText",
                                    style: TextStyle(
                                      color: _onBgMuted,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (_deliveryDistanceKm != null) ...[
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.only(left: 24),
                              child: Text(
                                "Distance from store: ${_deliveryDistanceKm!.toStringAsFixed(0)} km",
                                style: TextStyle(
                                  color: _onBgFaint,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                          if (_deliveryLat != null && _deliveryLng != null) ...[
                            const SizedBox(height: 12),
                            // 🆕 Map fades in once coordinates are ready.
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 420),
                              curve: Curves.easeOut,
                              builder: (context, opacity, child) =>
                                  Opacity(opacity: opacity, child: child),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  height: 160,
                                  child: FlutterMap(
                                    key: ValueKey(
                                      "map_${_deliveryLat}_${_deliveryLng}",
                                    ),
                                    options: MapOptions(
                                      initialCenter: latlong.LatLng(
                                        _deliveryLat!,
                                        _deliveryLng!,
                                      ),
                                      initialZoom: 11,
                                    ),
                                    children: [
                                      TileLayer(
                                        urlTemplate:
                                            "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                                        userAgentPackageName: "com.emart.app",
                                      ),
                                      MarkerLayer(
                                        markers: [
                                          Marker(
                                            point: latlong.LatLng(
                                              _deliveryLat!,
                                              _deliveryLng!,
                                            ),
                                            width: 40,
                                            height: 40,
                                            child: const Icon(
                                              Icons.location_pin,
                                              color: Colors.redAccent,
                                              size: 36,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget buildHighlights(Product product) {
    final List<String> highlights = [];

    /// Product Short Description
    if (product.shortDetails.trim().isNotEmpty) {
      highlights.add(product.shortDetails);
    }

    // Stock
    highlights.add(product.stock > 0 ? "In Stock" : "Out of Stock");

    return glassCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Highlights",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _onBg,
              ),
            ),
            const SizedBox(height: 18),

            ...highlights.asMap().entries.map((entry) {
              final item = entry.value;
              return _DelayedPop(
                delay: Duration(milliseconds: entry.key * 90),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        item == "Out of Stock"
                            ? Icons.cancel
                            : Icons.check_circle,
                        color: item == "Out of Stock"
                            ? Colors.redAccent
                            : primary,
                        size: 18,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            color: item == "Out of Stock"
                                ? Colors.redAccent
                                : _onBgMuted,
                            fontSize: 15,
                            fontWeight: item == "Out of Stock"
                                ? FontWeight.w600
                                : FontWeight.normal,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: primary,
      ),
    );
  }

  Widget buildAttributeChip({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primary : _cardBorder,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? primary : _onBgFainter,
              width: 1.3,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: primary.withOpacity(.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: isSelected
                    ? Padding(
                        key: ValueKey("check"),
                        padding: EdgeInsets.only(right: 6),
                        child: Icon(
                          Icons.check_circle,
                          size: 18,
                          color: Colors.black,
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey("no_check")),
              ),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  color: isSelected ? Colors.black : _onBg,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(text),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget glassCard({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _fieldBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget buildSpecificationRow(String key, String value, bool showBorder) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      decoration: BoxDecoration(
        border: showBorder
            ? Border(bottom: BorderSide(color: _cardBorder))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              key,
              style: TextStyle(
                color: _onBgMuted,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: TextStyle(
                color: _onBg,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  ///  specification_name & specification_description

  List<MapEntry<String, String>> _getSpecifications(Product product) {
    try {
      final specNameJson = product.specificationName;
      final specDescJson = product.specificationDescription;

      if (specNameJson == null || specDescJson == null) {
        return [];
      }

      final names = List<String>.from(jsonDecode(specNameJson));
      final values = List<String>.from(jsonDecode(specDescJson));

      final len = names.length < values.length ? names.length : values.length;

      return List.generate(len, (i) => MapEntry(names[i], values[i]));
    } catch (e) {
      debugPrint("SPEC PARSE ERROR: $e");
      return [];
    }
  }

  Widget networkImage(
    String url, {
    Key? key,
    double? height,
    double? width,
    BoxFit fit = BoxFit.cover,
  }) {
    if (url.isEmpty || !url.startsWith('http')) {
      return Container(
        key: key,
        height: height,
        width: width,
        color: _onBgFainter,
        child: Center(
          child: Icon(Icons.broken_image, color: _onBgFaint, size: 40),
        ),
      );
    }

    return Image.network(
      url,
      key: key,
      height: height,
      width: width,
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          height: height,
          width: width,
          child: Center(child: CircularProgressIndicator(color: primary)),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint("IMAGE ERROR => $url");
        return Container(
          height: height,
          width: width,
          color: _onBgFainter,
          child: Center(
            child: Icon(Icons.image_not_supported, color: _onBgFaint, size: 40),
          ),
        );
      },
    );
  }

  /// ---------------------------------------------------------------------
  /// Quantity selector (used before Add To Cart / Buy Now).
  ///
  /// If the currently selected variant of this product is ALREADY in the
  /// cart, +/- act directly on that cart line (via Obx, so it's reactive
  /// no matter which screen changes it). Otherwise it falls back to the
  /// local `quantity` field, which is what gets used the next time
  /// Add To Cart / Buy Now is tapped.
  ///
  /// Disabled/dimmed entirely when out of stock.
  /// ---------------------------------------------------------------------
  Widget buildQuantitySelector({required Product product}) {
    final outOfStock = product.stock <= 0;

    return Opacity(
      opacity: outOfStock ? 0.4 : 1,
      child: IgnorePointer(
        ignoring: outOfStock,
        child: Row(
          children: [
            Text(
              "Quantity",
              style: TextStyle(color: _onBg, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            Obx(() {
              final cartIndex = _findCartIndexForCurrentSelection(product);
              final inCart = cartIndex != -1;
              final displayQty = inCart
                  ? cartController.cartItems[cartIndex].qty
                  : quantity;

              void handleDecrease() {
                if (inCart) {
                  if (displayQty > 1) {
                    cartController.decreaseQty(cartIndex);
                  }
                } else if (quantity > 1) {
                  setState(() => quantity--);
                }
              }

              void handleIncrease() {
                if (product.stock <= 0) return;
                if (displayQty >= product.stock) {
                  Get.snackbar(
                    "Limited Stock",
                    "Only ${product.stock} left in stock",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }
                if (inCart) {
                  cartController.increaseQty(cartIndex);
                } else {
                  setState(() => quantity++);
                }
              }

              // 🆕 Amazon/Flipkart-style pill: teal filled circular +/-
              // buttons with the number in the middle, inside a rounded
              // outlined pill container.
              Widget circleButton({
                required IconData icon,
                required VoidCallback onTap,
              }) {
                return _PressScaleButton(
                  scaleDown: 0.85,
                  onTap: onTap,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: Colors.black, size: 18),
                  ),
                );
              }

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(
                  // 🆕 theme-aware pill background — was hardcoded darkBg,
                  // which made this pill unreadable/mismatched in light mode.
                  color: _isDark ? darkBg.withOpacity(.6) : _fieldBg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: primary.withOpacity(.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    circleButton(icon: Icons.remove, onTap: handleDecrease),
                    SizedBox(
                      width: 36,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Text(
                          "$displayQty",
                          key: ValueKey<int>(displayQty),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _onBg,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    circleButton(icon: Icons.add, onTap: handleIncrease),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String? _extractYoutubeId(String url) {
    final match = _youtubeRegExp.firstMatch(url);
    return match?.group(1);
  }

  void _openVideoFullScreen(String url) async {
    final youtubeId = _extractYoutubeId(url);

    // YouTube links are always opened in the system browser / YouTube
    // app. We deliberately don't embed a YouTube player in-app since
    // youtube_player_flutter has no working implementation on
    // Windows/macOS/Linux desktop and would break those builds.
    if (youtubeId != null) {
      final uri = Uri.parse(url);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        Get.snackbar(
          "Couldn't Open Video",
          "Unable to launch the video link",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
      return;
    }

    // Direct mp4/network video URLs still play in the in-app full-screen
    // player, since that only relies on video_player (works everywhere).
    autoImageTimer?.cancel();

    Navigator.of(context)
        .push(
          PageRouteBuilder(
            opaque: false,
            barrierColor: Colors.black.withOpacity(.97),
            transitionDuration: const Duration(milliseconds: 250),
            pageBuilder: (context, animation, secondaryAnimation) {
              return _FullScreenMp4Player(url: url);
            },
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
          ),
        )
        .then((_) {
          if (mounted) _startAutoImageSlider();
        });
  }

  /// ---------------------------------------------------------------------
  /// Amazon/Flipkart-style gallery: big main image + thumbnail strip below.
  /// Tap a thumbnail to switch the main image. Tap the main image (or the
  /// zoom icon) to open the full-screen pinch-to-zoom viewer. Video gets
  /// its own thumbnail at the end of the strip and opens the video player.
  /// The main image morphs with a fade + scale (AnimatedSwitcher) whenever
  /// selectedImage changes, instead of snapping instantly.
  /// ---------------------------------------------------------------------
  Widget buildAmazonStyleGallery(Product product, ProductDetailData data) {
    final images = [product.photo, ...data.gallery.map((g) => g.photo)];
    final hasVideo = product.video.trim().isNotEmpty;

    if (images.isEmpty) return const SizedBox();

    // Guard against a stale index if the gallery ever shrinks
    final mainIndex = selectedImage.clamp(0, images.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---- Main image ----
        GestureDetector(
          onTap: () => _openImageViewer(images, mainIndex),
          child: Hero(
            tag: 'product_image_hero_${widget.productId}',
            child: SizedBox(
              width: double.infinity,
              height: MediaQuery.of(context).size.width * 0.55,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: _cardBorder),

                    Positioned.fill(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 320),
                        switchInCurve: Curves.easeOut,
                        switchOutCurve: Curves.easeIn,
                        layoutBuilder: (currentChild, previousChildren) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              ...previousChildren,
                              if (currentChild != null) currentChild,
                            ],
                          );
                        },
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 0.96,
                                end: 1.0,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: networkImage(
                          images[mainIndex],
                          key: ValueKey<int>(mainIndex),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),

                    // zoom hint icon (bottom-right, like Amazon's magnifier)
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(.45),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.zoom_in,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),

                    // video play icon — top-right, only shown when the
                    // product has a video. Tapping opens the video player
                    // directly (YouTube -> external app/browser, direct
                    // mp4 -> in-app full-screen player).
                    if (hasVideo)
                      Positioned(
                        right: 10,
                        top: 10,
                        child: _PressScaleButton(
                          scaleDown: 0.9,
                          onTap: () => _openVideoFullScreen(product.video),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(.45),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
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

        // ---- Thumbnail strip (images only — video is accessed via the
        // play icon on the main image above) ----
        SizedBox(
          height: 72,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            itemBuilder: (context, index) {
              final selected = index == mainIndex;

              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () {
                    autoImageTimer?.cancel();
                    setState(() => selectedImage = index);
                    _startAutoImageSlider();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? primary : _onBgFainter,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8.5),
                      child: networkImage(
                        images[index],
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// ---------------------------------------------------------------------
  /// Full-screen pinch-to-zoom image gallery viewer
  /// ---------------------------------------------------------------------
  Future<void> _openImageViewer(List<String> images, int initialIndex) async {
    if (images.isEmpty) return;

    autoImageTimer?.cancel();

    final resultIndex = await Navigator.of(context).push<int>(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, animation, secondaryAnimation) {
          return _FullScreenImageViewer(
            images: images,
            initialIndex: initialIndex,
            heroTag: 'product_image_hero_${widget.productId}',
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );

    if (!mounted) return;
    if (resultIndex != null) {
      setState(() => selectedImage = resultIndex);
    }
    _startAutoImageSlider();
  }

  /// ---------------------------------------------------------------------
  /// Star row helper — stars pop in one after another (staggered) instead
  /// of appearing all at once. Reused by the header rating badge and by
  /// each review card.
  /// ---------------------------------------------------------------------
  Widget _buildStarRow({
    required double rating,
    double size = 18,
    bool staggered = true,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = Icon(
          i < rating.round() ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: size,
        );
        if (!staggered) return star;
        return _DelayedPop(
          delay: Duration(milliseconds: i * 70),
          child: star,
        );
      }),
    );
  }

  /// ---------------------------------------------------------------------
  /// Reviews list
  /// ---------------------------------------------------------------------
  /// ---------------------------------------------------------------------
  /// Rating breakdown bars (5★ → 1★), Amazon/Flipkart style
  /// ---------------------------------------------------------------------
  Widget buildRatingBreakdown(List<Review> reviews) {
    if (reviews.isEmpty) return const SizedBox();

    final counts = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
    for (final r in reviews) {
      final star = r.rating.round().clamp(1, 5);
      counts[star] = (counts[star] ?? 0) + 1;
    }
    final total = reviews.length;

    return Column(
      children: [5, 4, 3, 2, 1].map((star) {
        final count = counts[star] ?? 0;
        final fraction = total == 0 ? 0.0 : count / total;

        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  "$star★",
                  style: TextStyle(color: _onBgMuted, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: fraction),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: _cardBorder,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.amber,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 26,
                child: Text(
                  "$count",
                  textAlign: TextAlign.end,
                  style: TextStyle(color: _onBgFaint, fontSize: 12),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// Average rating computed live from a reviews list, rather than the
  /// server's `avg_rating` field — needed because locally-saved reviews
  /// (see LocalReviewStore) aren't known to the backend and would
  /// otherwise leave badges/headers showing a stale or zero average.
  double _avgRatingOf(List<Review> reviews) {
    if (reviews.isEmpty) return 0.0;
    return reviews.map((r) => r.rating).reduce((a, b) => a + b) /
        reviews.length;
  }

  Widget buildReviewsSection(ProductDetailData data) {
    final List<Review> reviews = data.reviews;

    if (reviews.isEmpty) {
      return glassCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('no_reviews_yet'.tr, style: TextStyle(color: _onBgMuted)),
              const SizedBox(height: 14),
              _buildWriteReviewButton(),
            ],
          ),
        ),
      );
    }

    // Recomputed from the visible reviews list (not data.avgRating) so
    // locally-added reviews — which the backend doesn't know about — are
    // reflected immediately instead of showing a stale/zero average.
    final double avgRating = _avgRatingOf(reviews);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        glassCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Customer Reviews",
                      style: TextStyle(
                        color: _onBg,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    _buildWriteReviewButton(compact: true),
                  ],
                ),

                const SizedBox(height: 10),

                /// ⭐ Rating Summary
                Row(
                  children: [
                    Text(
                      avgRating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStarRow(rating: avgRating, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      "(${reviews.length} reviews)",
                      style: TextStyle(color: _onBgMuted),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                /// Amazon/Flipkart-style rating breakdown (5★ ... 1★ bars)
                buildRatingBreakdown(reviews),

                const SizedBox(height: 16),

                /// Rating filter chips
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', '5', '4', '3', '2', '1'].map((f) {
                      final bool isSelected = _reviewRatingFilter == f;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () {
                              setState(() => _reviewRatingFilter = f);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? primary : _cardBorder,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected ? primary : _onBgFainter,
                                ),
                              ),
                              child: Text(
                                f == 'All' ? 'All' : '$f★',
                                style: TextStyle(
                                  color: isSelected ? Colors.black : _onBg,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                /// Reviews List (filtered by selected rating) — fades &
                /// slides between filters via AnimatedSwitcher.
                Builder(
                  builder: (context) {
                    final filteredReviews = _reviewRatingFilter == 'All'
                        ? reviews
                        : reviews
                              .where(
                                (r) =>
                                    r.rating.round() ==
                                    int.parse(_reviewRatingFilter),
                              )
                              .toList();

                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: filteredReviews.isEmpty
                          ? Padding(
                              key: ValueKey("no_reviews"),
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  "No reviews for this rating",
                                  style: TextStyle(color: _onBgFaint),
                                ),
                              ),
                            )
                          : Column(
                              key: ValueKey(_reviewRatingFilter),
                              children: List.generate(filteredReviews.length, (
                                i,
                              ) {
                                final Review review = filteredReviews[i];

                                final double rating = review.rating.toDouble();
                                final String comment = review.review;
                                final String subject = review.subject.isNotEmpty
                                    ? review.subject
                                    : "Review";

                                return _FadeSlideIn(
                                  delay: Duration(milliseconds: i * 70),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: _cardBorder,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: _onBgFainter),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          subject,
                                          style: TextStyle(
                                            color: _onBg,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _buildStarRow(rating: rating, size: 14),
                                        const SizedBox(height: 8),
                                        Text(
                                          comment.isEmpty
                                              ? "No comment provided"
                                              : comment,
                                          style: TextStyle(
                                            color: _onBgMuted,
                                            height: 1.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  /// Small pill button that opens the write-review bottom sheet.
  /// [compact] trims padding/label so it fits inline next to the
  /// "Customer Reviews" heading; the non-compact version is used in the
  /// empty state where there's more room.
  Widget _buildWriteReviewButton({bool compact = false}) {
    return OutlinedButton.icon(
      onPressed: _showWriteReviewSheet,
      icon: Icon(
        Icons.rate_review_outlined,
        size: compact ? 16 : 18,
        color: primary,
      ),
      label: Text(
        compact ? "write_a_review".tr : "write_a_review".tr,
        style: TextStyle(color: primary, fontWeight: FontWeight.w600),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: primary.withOpacity(.6)),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 20,
          vertical: compact ? 8 : 10,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// Opens the "Write a Review" bottom sheet: star selector + title +
  /// comment, then posts it via ProductDetailController.submitReview and
  /// silently refreshes the product detail data on success.
  void _showWriteReviewSheet() {
    int selectedRating = 0;
    final subjectController = TextEditingController();
    final reviewController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: darkBg,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border.all(color: _cardBorder),
                ),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: _onBgFainter,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "write_a_review".tr,
                        style: TextStyle(
                          color: _onBg,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      /// Interactive star selector
                      Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (i) {
                            final starIndex = i + 1;
                            return IconButton(
                              onPressed: () {
                                setSheetState(() => selectedRating = starIndex);
                              },
                              icon: Icon(
                                starIndex <= selectedRating
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                color: Colors.amber,
                                size: 34,
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 8),

                      TextFormField(
                        controller: subjectController,
                        style: TextStyle(color: _onBg),
                        maxLength: 60,
                        decoration: InputDecoration(
                          labelText: "review_title".tr,
                          labelStyle: TextStyle(color: _onBgMuted),
                          filled: true,
                          fillColor: _fieldBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "required_field".tr
                            : null,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: reviewController,
                        style: TextStyle(color: _onBg),
                        maxLines: 4,
                        maxLength: 500,
                        decoration: InputDecoration(
                          labelText: "your_review".tr,
                          labelStyle: TextStyle(color: _onBgMuted),
                          filled: true,
                          fillColor: _fieldBg,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? "required_field".tr
                            : null,
                      ),
                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: Obx(
                          () => ElevatedButton(
                            onPressed: controller.isSubmittingReview.value
                                ? null
                                : () async {
                                    if (selectedRating == 0) {
                                      Get.snackbar(
                                        "select_rating".tr,
                                        "select_rating_hint".tr,
                                        snackPosition: SnackPosition.BOTTOM,
                                      );
                                      return;
                                    }
                                    if (!formKey.currentState!.validate())
                                      return;

                                    final result = await controller
                                        .submitReview(
                                          productId: widget.productId,
                                          rating: selectedRating,
                                          subject: subjectController.text
                                              .trim(),
                                          review: reviewController.text.trim(),
                                        );

                                    if (!mounted) return;
                                    Navigator.of(sheetContext).pop();

                                    Get.snackbar(
                                      result.success
                                          ? "thank_you".tr
                                          : "error".tr,
                                      result.message,
                                      snackPosition: SnackPosition.BOTTOM,
                                      backgroundColor: result.success
                                          ? Colors.green.withOpacity(.9)
                                          : Colors.red.withOpacity(.9),
                                      colorText: Colors.white,
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: controller.isSubmittingReview.value
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    "submit_review".tr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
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
          },
        );
      },
    );
  }

  /// ---------------------------------------------------------------------
  /// Frequently Bought Together
  /// Disabled (dimmed + non-interactive) when main product is out of stock
  /// ---------------------------------------------------------------------
  Widget buildFrequentlyBoughtTogether(Product product) {
    final related = relatedController.relatedProducts.take(2).toList();
    if (related.isEmpty) return const SizedBox();

    final mainOutOfStock = product.stock <= 0;

    // Default: pre-select every related item the first time this builds.
    if (!_fbtInitialized) {
      _fbtInitialized = true;
      _frequentlyBoughtSelected.addAll(List.generate(related.length, (i) => i));
    }

    double total = product.discountPrice.roundToDouble();
    for (int i = 0; i < related.length; i++) {
      if (_frequentlyBoughtSelected.contains(i)) {
        total += related[i].discountPrice.roundToDouble();
      }
    }

    return Opacity(
      opacity: mainOutOfStock ? 0.45 : 1,
      child: IgnorePointer(
        ignoring: mainOutOfStock,
        child: glassCard(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.playlist_add_check, color: primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Frequently Bought Together",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _onBg,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (mainOutOfStock) ...[
                      const SizedBox(width: 8),
                      const Text(
                        "Unavailable",
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),

                // Fallback scroll view: on very narrow widths the row's
                // minimum intrinsic width can still exceed what's
                // available (long product names etc.) — scrolling
                // horizontally here means we degrade gracefully instead
                // of overflowing.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: MediaQuery.of(context).size.width - 72,
                    ),
                    child: IntrinsicWidth(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFbtItem(
                            photo: product.photo,
                            name: product.name,
                            price: product.discountPrice,
                            isMain: true,
                            selected: true,
                            onTap: null,
                          ),
                          for (int i = 0; i < related.length; i++) ...[
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 2),
                              child: Icon(
                                Icons.add,
                                color: _onBgFainter,
                                size: 18,
                              ),
                            ),
                            _buildFbtItem(
                              photo: related[i].photo,
                              name: related[i].name,
                              price: related[i].discountPrice,
                              isMain: false,
                              selected: _frequentlyBoughtSelected.contains(i),
                              onTap: () {
                                setState(() {
                                  if (_frequentlyBoughtSelected.contains(i)) {
                                    _frequentlyBoughtSelected.remove(i);
                                  } else {
                                    _frequentlyBoughtSelected.add(i);
                                  }
                                });
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, anim) =>
                          FadeTransition(opacity: anim, child: child),
                      child: Text(
                        "Total: \$${total.toStringAsFixed(0)}",
                        key: ValueKey<double>(total),
                        style: TextStyle(
                          color: primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _fbtAddedToCart
                            ? _cardBorder
                            : primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _fbtAddedToCart
                          ? null
                          : () {
                              _addToCart(requireAttributes: false);

                              for (int i = 0; i < related.length; i++) {
                                if (_frequentlyBoughtSelected.contains(i)) {
                                  final item = related[i];

                                  cartController.addToCart(
                                    cart.CartItem(
                                      cartId:
                                          DateTime.now()
                                              .millisecondsSinceEpoch +
                                          i +
                                          1,
                                      qty: 1,
                                      itemId: item.id,
                                      name: item.name,
                                      slug: item.slug,
                                      photo: item.photo,
                                      discountPrice: item.discountPrice,
                                      previousPrice: 0,
                                      gstRate: item.gstRate,
                                      attributes: [],
                                    ),
                                  );
                                }
                              }

                              setState(() {
                                _fbtAddedToCart = true;
                              });

                              Get.snackbar(
                                "Added",
                                "Selected items added to cart",
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: primary,
                                colorText: Colors.black,
                              );
                            },
                      child: Text(
                        _fbtAddedToCart
                            ? "Already Added to Cart"
                            : "Add Selected to Cart",
                        style: TextStyle(
                          color: _fbtAddedToCart ? _onBgFainter : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFbtItem({
    required String photo,
    required String name,
    required double price,
    required bool isMain,
    required bool selected,
    required VoidCallback? onTap,
  }) {
    const double slotWidth = 92;

    return SizedBox(
      width: slotWidth,
      // 🆕 Press-scale feedback when tapping a Frequently Bought item.
      child: _PressScaleButton(
        scaleDown: 0.93,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double size = constraints.maxWidth.clamp(0, 70).toDouble();

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isMain
                                ? primary
                                : (selected ? primary : _onBgFainter),
                            width: isMain ? 2 : 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10.5),
                          child: SizedBox(
                            height: size,
                            width: size,
                            child: networkImage(
                              photo,
                              height: size,
                              width: size,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // In _buildFbtItem, replace the Positioned badge:
                    if (!isMain)
                      Positioned(
                        top: -2, // pehla -6 hatu
                        right: -2, // pehla -6 hatu
                        child: _PopOnChange(
                          triggerKey: selected,
                          child: Container(
                            padding: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              color: _isDark ? darkBg : Colors.white,
                              // background so it doesn't blend/clip visually
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              selected
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: selected ? primary : _onBgFaint,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _onBgMuted, fontSize: 11),
                ),
                Text(
                  "\$${price.toStringAsFixed(0)}",
                  style: TextStyle(
                    color: _onBg,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// ---------------------------------------------------------------------
  /// Compare Products
  /// ---------------------------------------------------------------------
  Widget _compareColumn({
    required String photo,
    required String name,
    required double price,
    required bool inStock,
    required bool isMain,
    double? rating,
    bool isBestPrice = false,
    VoidCallback? onAddToCart,
    VoidCallback? onView,
  }) {
    return Container(
      width: 165,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _cardBorder,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMain ? primary : _onBgFainter,
          width: isMain ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: networkImage(
                  photo,
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              if (isMain)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      "This Item",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              if (isBestPrice)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withOpacity(.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      "Best Price",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _onBg,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),

          /// Rating row — only shown when a rating value is available
          if (rating != null) ...[
            Row(
              children: [
                _buildStarRow(rating: rating, size: 13),
                const SizedBox(width: 5),
                Text(
                  rating.toStringAsFixed(1),
                  style: TextStyle(color: _onBgMuted, fontSize: 11.5),
                ),
              ],
            ),
            const SizedBox(height: 6),
          ],

          Text(
            "\$${price.toStringAsFixed(0)}",
            style: TextStyle(
              color: isBestPrice ? Colors.greenAccent : primary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                inStock ? Icons.check_circle : Icons.cancel,
                color: inStock ? Colors.greenAccent : Colors.redAccent,
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                inStock ? "In Stock" : "Out of Stock",
                style: TextStyle(color: _onBgMuted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),

          /// Actions — Add to Cart (when in stock) + View details
          if (onAddToCart != null)
            SizedBox(
              width: double.infinity,
              height: 32,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: inStock ? primary : _cardBorder,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: inStock ? onAddToCart : null,
                child: Text(
                  "Add to Cart",
                  style: TextStyle(
                    color: inStock ? Colors.black : _onBgFainter,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (onView != null) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 30,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: primary.withOpacity(.6)),
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onView,
                child: Text(
                  "View Details",
                  style: TextStyle(
                    color: primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showCompareSheet(Product mainProduct) {
    final selectedItems = _compareSelected
        .map((i) => relatedController.relatedProducts[i])
        .toList();

    final mainRating = _avgRatingOf(
      controller.productDetail.value?.data.reviews ?? const [],
    );

    // Compute the lowest price among everything being compared so we can
    // flag it — a real Amazon/Flipkart-style "Best Price" callout.
    final allPrices = [
      mainProduct.discountPrice,
      ...selectedItems.map((e) => e.discountPrice),
    ];
    final lowestPrice = allPrices.reduce((a, b) => a < b ? a : b);

    showModalBottomSheet(
      context: context,
      // 🆕 theme-aware sheet background — was hardcoded darkBg, so the
      // sheet stayed dark even when the rest of the app was in light mode.
      backgroundColor: _isDark ? darkBg : Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return StatefulBuilder(
              builder: (context, setSheetState) {
                return SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.compare_arrows, color: primary),
                          const SizedBox(width: 8),
                          Text(
                            "Compare Products",
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _compareColumn(
                              photo: mainProduct.photo,
                              name: mainProduct.name,
                              price: mainProduct.discountPrice,
                              inStock: mainProduct.stock > 0,
                              isMain: true,
                              rating: mainRating,
                              isBestPrice:
                                  mainProduct.discountPrice == lowestPrice,
                              onAddToCart: () {
                                final added = _addToCart(
                                  requireAttributes: false,
                                );
                                if (added) {
                                  Get.snackbar(
                                    "Added",
                                    "${mainProduct.name} added to cart",
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.green,
                                    colorText: Colors.white,
                                  );
                                }
                              },
                            ),
                            for (final item in selectedItems)
                              _compareColumn(
                                photo: item.photo,
                                name: item.name,
                                price: item.discountPrice,
                                // TODO: swap to `item.stock > 0` once the
                                // related-product model exposes a stock field.
                                inStock: true,
                                isMain: false,
                                // TODO: related-product model doesn't expose
                                // a rating field yet — wire it up once it does.
                                rating: null,
                                isBestPrice: item.discountPrice == lowestPrice,
                                onAddToCart: () {
                                  cartController.addToCart(
                                    cart.CartItem(
                                      cartId:
                                          DateTime.now().millisecondsSinceEpoch,
                                      qty: 1,
                                      itemId: item.id,
                                      name: item.name,
                                      slug: item.slug,
                                      photo: item.photo,
                                      discountPrice: item.discountPrice,
                                      previousPrice: 0,
                                      gstRate: item.gstRate,
                                      attributes: [],
                                    ),
                                  );
                                  Get.snackbar(
                                    "Added",
                                    "${item.name} added to cart",
                                    snackPosition: SnackPosition.BOTTOM,
                                    backgroundColor: Colors.green,
                                    colorText: Colors.white,
                                  );
                                },
                                onView: () {
                                  Navigator.pop(context);
                                  Get.off(
                                    () => ProductDetailsScreen(
                                      productId: item.id,
                                    ),
                                    preventDuplicates: false,
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // 🆕 Press-scale feedback on Clear Selection.
                      SizedBox(
                        width: double.infinity,
                        child: _PressScaleButton(
                          scaleDown: 0.96,
                          onTap: () {
                            setState(() => _compareSelected.clear());
                            Navigator.pop(context);
                          },
                          child: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              "Clear Selection",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// ---------------------------------------------------------------------
  /// Trust badges (return policy / COD / genuine product / support)
  /// ---------------------------------------------------------------------
  Widget buildTrustBadges() {
    final badges = [
      {"icon": Icons.replay_circle_filled, "text": "7-Day\nReturn"},
      {"icon": Icons.local_atm, "text": "COD\nAvailable"},
      {"icon": Icons.verified_user_outlined, "text": "Genuine\nProduct"},
      {"icon": Icons.support_agent, "text": "24x7\nSupport"},
    ];

    return Row(
      children: badges.asMap().entries.map((entry) {
        final b = entry.value;
        return Expanded(
          child: _DelayedPop(
            delay: Duration(milliseconds: entry.key * 90),
            child: Column(
              children: [
                Icon(b["icon"] as IconData, color: primary, size: 26),
                const SizedBox(height: 6),
                Text(
                  b["text"] as String,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _onBgMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// ---------------------------------------------------------------------
  /// Amazon/Flipkart-style "Available Offers" + EMI card.
  /// The "View EMI Offers" header link and the "No Cost EMI" row both
  /// call `_toggleEmiWidget`, which expands the real Razorpay
  /// Affordability widget inline at the bottom of this card (see
  /// `buildRazorpayAffordabilityWidget`). Both rows grey out below
  /// `_emiMinAmount`; the "No Cost EMI" subtitle switches to an
  /// "Available on orders above \$X" note in that case, and tapping shows
  /// an "EMI Not Available" snackbar instead of expanding anything.
  /// ---------------------------------------------------------------------
  Widget buildOffersSection(Product product) {
    final bool emiUnavailable = product.discountPrice < _emiMinAmount;

    final allOffers = <Map<String, dynamic>>[
      {
        "icon": Icons.local_offer,
        "title": "Bank Offer",
        "subtitle":
            "10% instant discount up to \$${(product.discountPrice * 0.10).toStringAsFixed(0)} on Credit/Debit Card transactions",
        "emi": false,
      },
      {
        "icon": Icons.credit_card,
        "title": "No Cost EMI",
        "subtitle": emiUnavailable
            ? "Available on orders above \$${_emiMinAmount.toStringAsFixed(0)}"
            : "Starting from \$${(product.discountPrice / 3).toStringAsFixed(0)}/month",
        "emi": true,
      },
      {
        "icon": Icons.card_giftcard,
        "title": "Partner Offer",
        "subtitle": "Extra \$100 off on orders above \$999. Use code EXTRA100",
        "emi": false,
      },
      {
        "icon": Icons.swap_horiz,
        "title": "Exchange Offer",
        "subtitle": "Up to \$500 off on exchange of your old product",
        "emi": false,
      },
    ];

    final visibleOffers = _showAllOffers
        ? allOffers
        : allOffers.take(2).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // Light = clean white card
        // Dark = existing dark glass effect
        color: _isDark
            ? Colors.white.withOpacity(.06)
            : const Color(0xFFF7FBFA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _isDark
              ? Colors.white.withOpacity(.08)
              : const Color(0xFFD7E9E6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sell_outlined, color: primary, size: 18),
              const SizedBox(width: 8),

              Expanded(
                child: Text(
                  "Available Offers",
                  style: TextStyle(
                    color: _onBg,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),

              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => _toggleEmiWidget(product),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, anim) =>
                        FadeTransition(opacity: anim, child: child),
                    child: Text(
                      _emiPlansLoading ? "Loading..." : "View EMI Offers",
                      key: ValueKey<bool>(_emiPlansLoading),
                      style: TextStyle(
                        color: emiUnavailable ? _onBgFainter : primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: visibleOffers.map((offer) {
                final bool isEmiOffer = offer["emi"] == true;
                final bool dimThisRow = isEmiOffer && emiUnavailable;

                final row = AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: dimThisRow ? 0.45 : 1,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          offer["icon"] as IconData,
                          color: primary,
                          size: 16,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: "${offer["title"]}: ",
                                  style: TextStyle(
                                    color: _onBg,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                TextSpan(
                                  text: offer["subtitle"] as String,
                                  style: TextStyle(
                                    color: _onBgMuted,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        if (isEmiOffer) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.chevron_right, color: primary, size: 18),
                        ],
                      ],
                    ),
                  ),
                );

                if (!isEmiOffer) return row;

                return InkWell(
                  onTap: emiUnavailable
                      ? () => _toggleEmiWidget(product)
                      : () => _toggleEmiWidget(product, noCostOnly: true),
                  borderRadius: BorderRadius.circular(8),
                  child: row,
                );
              }).toList(),
            ),
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                _showAllOffers = !_showAllOffers;
              });
            },
            child: Text(
              _showAllOffers
                  ? "Show Less"
                  : "View ${allOffers.length - 2} More Offers",
              style: TextStyle(
                // ❌ Colors.tealAccent નહીં
                // ✅ Theme-aware
                color: primary,
                fontWeight: FontWeight.bold,
                fontSize: 12.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: _isDark ? darkBg : const Color(0xFFEFFBF9),
      appBar: AppBar(
        backgroundColor: _isDark ? darkBg : const Color(0xFFEFFBF9),
        elevation: 0,
        centerTitle: true,
        // 🆕 Press-scale feedback on the back button.
        leading: Center(
          child: _PressScaleButton(
            scaleDown: 0.85,
            onTap: () => Get.back(),
            child: Icon(Icons.arrow_back_ios_new, color: _onBg, size: 20),
          ),
        ),
        title: Text(
          "Product Details",
          style: TextStyle(
            color: _onBg,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          Obx(() {
            final product = controller.productDetail.value?.data.product;
            if (product == null) return const SizedBox();

            return IconButton(
              onPressed: () async {
                debugPrint("SHARE BUTTON TAPPED");
                _shareIconKey.currentState?.play(); // 🆕 icon bounce

                final shareText =
                    "${product.name}\n"
                    "\$${product.discountPrice.toStringAsFixed(0)}\n\n"
                    "https://anniecabs.com/emartnew/product/${product.slug}";

                try {
                  final result = await SharePlus.instance.share(
                    ShareParams(text: shareText),
                  );
                  debugPrint("SHARE RESULT: ${result.status}");
                } catch (e, st) {
                  debugPrint("SHARE ERROR: $e");
                  debugPrint("$st");
                }
              },
              icon: _BounceIcon(
                key: _shareIconKey,
                icon: Icons.share,
                color: _onBg,
              ),
            );
          }),
          Obx(() {
            final product = controller.productDetail.value?.data.product;
            if (product == null) return const SizedBox();

            final isFav = isWishlisted(product.id);
            return IconButton(
              onPressed: () {
                _wishlistPulseTick++; // drives the heart pop animation
                if (isFav) {
                  wishlistController.wishlist.removeWhere(
                    (e) => e.id == product.id,
                  );
                } else {
                  wishlistController.wishlist.add(
                    WishlistItem(
                      wishlistId: 0,
                      id: product.id,
                      categoryId: 0,
                      name: product.name,
                      slug: product.slug,
                      sku: product.sku,
                      tags: null,
                      video: null,
                      sortDetails: product.shortDetails,
                      details: product.details,
                      photo: product.photo,
                      discountPrice: product.discountPrice,
                      previousPrice: 0,
                      stock: product.stock,
                      thumbnail: product.thumbnail,
                    ),
                  );
                }
              },
              icon: _PopOnChange(
                triggerKey: _wishlistPulseTick,
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : _onBg,
                ),
              ),
            );
          }),
        ],
      ),
      // Bottom bar switches to a full-width "Notify Me" CTA when
      // the product is out of stock, matching Flipkart/Amazon behavior.
      // 🆕 Slides up + fades in once on first build.
      bottomNavigationBar: _FadeSlideIn(
        duration: const Duration(milliseconds: 420),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            // 🆕 theme-aware bottom bar background — was hardcoded darkBg,
            // so it stayed dark navy even in light mode, clashing with the
            // rest of the (light) UI.
            color: _isDark ? darkBg : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.25),
                blurRadius: 20,
                offset: const Offset(0, -6),
              ),
            ],
            border: Border(top: BorderSide(color: _cardBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Obx(() {
              final product = controller.productDetail.value?.data.product;
              final outOfStock = product != null && product.stock <= 0;

              if (product == null) {
                // Detail still loading — keep bottom bar empty/collapsed.
                return const SizedBox(height: 52);
              }

              if (outOfStock) {
                return SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: _PressScaleButton(
                    onTap: () => _handleNotifyMe(product),
                    child: Container(
                      decoration: BoxDecoration(
                        color: _cardBorder,
                        border: Border.all(
                          color: Colors.redAccent.withOpacity(.55),
                          width: 1.4,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) =>
                                ScaleTransition(scale: anim, child: child),
                            child: Icon(
                              _notifyMeRequested
                                  ? Icons.notifications_active
                                  : Icons.notifications_active_outlined,
                              key: ValueKey<bool>(_notifyMeRequested),
                              color: Colors.redAccent,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _notifyMeRequested
                                ? "We'll Notify You"
                                : "Notify Me When Available",
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return Row(
                children: [
                  /// Add To Cart — secondary, outlined style. Morphs through
                  /// idle -> loading -> success ("✓ Added") via AnimatedSwitcher.
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: Builder(
                        builder: (context) {
                          // 🆕 Real cart check instead of ephemeral animation state —
                          // this survives navigation back/forth since it reads directly
                          // from cartController (reactive via the parent Obx).
                          final bool inCart =
                              _findCartIndexForCurrentSelection(product) != -1;
                          final bool isLoading =
                              _addToCartState == _CartButtonState.loading;

                          return _PressScaleButton(
                            onTap: isLoading
                                ? null
                                : (inCart
                                      ? () => Get.to(() => const CartScreen())
                                      : _handleAddToCartTap),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _cardBorder,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: primary.withOpacity(.55),
                                  width: 1.4,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 250),
                                transitionBuilder: (child, anim) =>
                                    FadeTransition(
                                      opacity: anim,
                                      child: ScaleTransition(
                                        scale: anim,
                                        child: child,
                                      ),
                                    ),
                                child: isLoading
                                    ? SizedBox(
                                        key: ValueKey("atc_loading"),
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: primary,
                                        ),
                                      )
                                    : inCart
                                    ? Row(
                                        key: ValueKey("atc_success"),
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: primary,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            "Go to Cart",
                                            style: TextStyle(
                                              color: primary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        key: ValueKey("atc_idle"),
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.shopping_cart_outlined,
                                            color: primary,
                                            size: 18,
                                          ),
                                          SizedBox(width: 8),
                                          Text(
                                            "Add To Cart",
                                            style: TextStyle(
                                              color: primary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.2,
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
                  ),

                  const SizedBox(width: 14),

                  /// Buy Now — primary, filled with subtle gradient. Shows a
                  /// brief loading pulse before navigating to the cart.
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: _PressScaleButton(
                        onTap: _buyNowState == _CartButtonState.idle
                            ? _handleBuyNowTap
                            : null,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [Color(0xFF19C5B8), Color(0xFF12A99D)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: primary.withOpacity(.30),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: ScaleTransition(scale: anim, child: child),
                            ),
                            child: _buyNowState == _CartButtonState.loading
                                ? const SizedBox(
                                    key: ValueKey("buy_loading"),
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.black,
                                    ),
                                  )
                                : const Row(
                                    key: ValueKey("buy_idle"),
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.flash_on_rounded,
                                        color: Colors.black,
                                        size: 19,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        "Buy Now",
                                        style: TextStyle(
                                          color: Colors.black,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.2,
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
              );
            }),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _bgGradient,
          ),
        ),
        child: Obx(() {
          if (controller.isLoading.value ||
              controller.productDetail.value == null) {
            return Center(child: CircularProgressIndicator(color: primary));
          }

          final data = controller.productDetail.value!.data;
          final product = data.product;
          final outOfStock = product.stock <= 0;
          final specs = _getSpecifications(product);

          // Each top-level section below is wrapped in `_FadeSlideIn` with
          // an increasing delay, so the page reveals itself in a gentle
          // staggered cascade on first load instead of popping in at once.
          int sectionIndex = 0;
          Duration nextDelay() => Duration(milliseconds: (sectionIndex++) * 90);

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 110, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Amazon/Flipkart-style gallery — big main image + a
                // thumbnail strip below it (image + video thumbnails).
                _FadeSlideIn(
                  delay: nextDelay(),
                  child: glassCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Stack(
                        children: [
                          buildAmazonStyleGallery(product, data),

                          // "OUT OF STOCK" stamp over the main tile
                          if (outOfStock)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Align(
                                  alignment: Alignment.center,
                                  child: FractionallySizedBox(
                                    widthFactor: 0.7,
                                    child: Center(
                                      child: Transform.rotate(
                                        angle: -0.35,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(
                                              .75,
                                            ),
                                            border: Border.all(
                                              color: Colors.redAccent,
                                              width: 2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Text(
                                            "OUT OF STOCK",
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.2,
                                            ),
                                          ),
                                        ),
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
                ),
                const SizedBox(height: 20),

                /// Specs Configuration Card
                _FadeSlideIn(
                  delay: nextDelay(),
                  child: glassCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Flipkart Assured / Amazon's Choice style trust badge
                          if (!outOfStock &&
                              _avgRatingOf(data.reviews) >= 4.0 &&
                              data.reviews.length >= 3) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: primary.withOpacity(.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: primary.withOpacity(.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified,
                                    color: primary,
                                    size: 14,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    "Assured Quality",
                                    style: TextStyle(
                                      color: primary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Text(
                            product.name,
                            style: TextStyle(
                              color: _onBg,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    // 🆕 Fixed to Colors.black (not _onBg) —
                                    // this badge sits on solid amber, and
                                    // _onBg turns white in dark mode, which
                                    // is nearly unreadable on amber.
                                    const Icon(
                                      Icons.star,
                                      size: 16,
                                      color: Colors.black,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      _avgRatingOf(
                                        data.reviews,
                                      ).toStringAsFixed(1),
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "${data.reviews.length} Reviews",
                                style: TextStyle(
                                  color: _onBgMuted,
                                  fontSize: 14,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (outOfStock ? Colors.red : Colors.green)
                                          .withOpacity(.20),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  outOfStock ? "Out of Stock" : "In Stock",
                                  style: TextStyle(
                                    color: outOfStock
                                        ? (_isDark
                                              ? const Color(0xFFFF8A8A)
                                              : const Color(0xFFD64545))
                                        : (_isDark
                                              ? const Color(0xFF6FE7B0)
                                              : const Color(0xFF249653)),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Text(
                                "\$${product.discountPrice.toStringAsFixed(0)}",
                                style: TextStyle(
                                  color: outOfStock ? _onBgFainter : primary,
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                "Inclusive of all taxes",
                                style: TextStyle(
                                  color: _onBgFaint,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          /// Amazon/Flipkart-style Offers section — the
                          /// Razorpay Affordability widget (real EMI /
                          /// Cardless EMI / Pay Later options) is mounted
                          /// inline inside this card, expanding when
                          /// "View EMI Offers" is tapped.
                          buildOffersSection(product),

                          /// Stock urgency banner ("Only X left in stock")
                          if (product.stock > 0 && product.stock <= 5) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.deepOrange.withOpacity(.15),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.orangeAccent.withOpacity(.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.local_fire_department,
                                    color: Colors.orangeAccent,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Hurry! Only ${product.stock} left in stock",
                                    style: const TextStyle(
                                      color: Colors.orangeAccent,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          // Out-of-stock banner (replaces urgency banner
                          // when there is no stock at all)
                          if (outOfStock) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Colors.redAccent.withOpacity(.5),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    color: Colors.redAccent,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      "Currently unavailable — tap Notify Me below to get an alert",
                                      style: TextStyle(
                                        color: Colors.redAccent,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),
                          buildQuantitySelector(product: product),

                          // Attribute selection disabled/dimmed when out
                          // of stock — matches Flipkart/Amazon greyed variants.
                          Opacity(
                            opacity: outOfStock ? 0.4 : 1,
                            child: IgnorePointer(
                              ignoring: outOfStock,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (final attr in data.attributes) ...[
                                    const SizedBox(height: 15),
                                    Text(
                                      attr.name,
                                      style: TextStyle(
                                        color: _onBg,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: attr.options.map((option) {
                                        bool selected =
                                            selectedAttributes[attr.name] ==
                                            option.name;
                                        return buildAttributeChip(
                                          text: option.name,
                                          isSelected: selected,
                                          onTap: () {
                                            setState(() {
                                              selectedAttributes[attr.name] =
                                                  option.name;
                                            });
                                          },
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: _onBg.withOpacity(.05),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              "SKU : ${product.sku}",
                              style: TextStyle(color: _onBgMuted, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                /// Delivery Check + Trust Badges Card
                /// Delivery check disabled when out of stock — nothing
                /// to deliver, so we grey it out (trust badges stay active).
                _FadeSlideIn(
                  delay: nextDelay(),
                  child: glassCard(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Opacity(
                            opacity: outOfStock ? 0.4 : 1,
                            child: IgnorePointer(
                              ignoring: outOfStock,
                              child: buildDeliveryCheck(),
                            ),
                          ),
                          const SizedBox(height: 22),
                          Divider(color: _cardBorder),
                          const SizedBox(height: 10),
                          buildTrustBadges(),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Highlights
                _FadeSlideIn(
                  delay: nextDelay(),
                  child: buildHighlights(product),
                ),

                const SizedBox(height: 20),

                _FadeSlideIn(
                  delay: nextDelay(),
                  child: glassCard(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          /// Tabs
                          Container(
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: _onBgFainter,
                                  width: 1,
                                ),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedTab = 0;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: selectedTab == 0
                                                ? primary
                                                : Colors.transparent,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        "Description",
                                        style: TextStyle(
                                          color: selectedTab == 0
                                              ? _onBg
                                              : _onBgFaint,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        selectedTab = 1;
                                      });
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      height: 50,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        border: Border(
                                          bottom: BorderSide(
                                            color: selectedTab == 1
                                                ? primary
                                                : Colors.transparent,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        "Specifications",
                                        style: TextStyle(
                                          color: selectedTab == 1
                                              ? _onBg
                                              : _onBgFaint,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            transitionBuilder: (child, anim) => FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.05),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: selectedTab == 0
                                ? Container(
                                    key: const ValueKey("description"),
                                    alignment: Alignment.topLeft,
                                    // 🆕 Height morphs smoothly between the
                                    // collapsed/expanded description instead
                                    // of snapping instantly.
                                    child: AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      curve: Curves.easeInOut,
                                      alignment: Alignment.topLeft,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            product.details.isNotEmpty
                                                ? product.details
                                                : product.shortDetails,
                                            maxLines: isReadMore ? null : 6,
                                            overflow: isReadMore
                                                ? TextOverflow.visible
                                                : TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: _onBgMuted,
                                              height: 1.8,
                                              fontSize: 15,
                                            ),
                                          ),

                                          const SizedBox(height: 6),

                                          // Show button always (simple + stable UX)
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                isReadMore = !isReadMore;
                                              });
                                            },
                                            child: Text(
                                              isReadMore
                                                  ? "Read Less"
                                                  : "Read More",
                                              style: TextStyle(
                                                color: primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Container(
                                    key: const ValueKey("specifications"),
                                    child: Column(
                                      children: List.generate(specs.length, (
                                        index,
                                      ) {
                                        final spec = specs[index];

                                        // 🆕 Rows fade/scale in one after
                                        // another instead of all at once.
                                        return _DelayedPop(
                                          delay: Duration(
                                            milliseconds: index * 60,
                                          ),
                                          child: buildSpecificationRow(
                                            spec.key,
                                            spec.value,
                                            index != specs.length - 1,
                                          ),
                                        );
                                      }),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Reviews Section
                _FadeSlideIn(
                  delay: nextDelay(),
                  child: buildReviewsSection(data),
                ),

                const SizedBox(height: 20),

                /// Frequently Bought Together
                if (relatedController.relatedProducts.isNotEmpty)
                  _FadeSlideIn(
                    delay: nextDelay(),
                    child: buildFrequentlyBoughtTogether(product),
                  ),

                const SizedBox(height: 20),

                // Related Products Section — each card staggers in with a
                // slide + fade as the row builds.
                if (relatedController.relatedProducts.isNotEmpty)
                  _FadeSlideIn(
                    delay: nextDelay(),
                    child: glassCard(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  color: primary,
                                  size: 22,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Related Products",
                                  style: TextStyle(
                                    color: _onBg,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              height: 260,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    relatedController.relatedProducts.length,
                                itemBuilder: (context, index) {
                                  final item =
                                      relatedController.relatedProducts[index];
                                  final isCompareSelected = _compareSelected
                                      .contains(index);
                                  return _FadeSlideIn(
                                    delay: Duration(milliseconds: index * 90),
                                    horizontal: true,
                                    child: GestureDetector(
                                      onTap: () {
                                        Get.off(
                                          () => ProductDetailsScreen(
                                            productId: item.id,
                                          ),
                                          preventDuplicates: false,
                                        );
                                      },
                                      child: Container(
                                        width: 185,
                                        margin: const EdgeInsets.only(
                                          right: 14,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _cardBorder,
                                          borderRadius: BorderRadius.circular(
                                            22,
                                          ),
                                          border: Border.all(
                                            color: isCompareSelected
                                                ? primary
                                                : _onBgFainter,
                                            width: isCompareSelected ? 1.6 : 1,
                                          ),
                                        ),
                                        child: Stack(
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  flex: 6,
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        const BorderRadius.vertical(
                                                          top: Radius.circular(
                                                            22,
                                                          ),
                                                        ),
                                                    child: networkImage(
                                                      item.photo,
                                                      width: double.infinity,
                                                    ),
                                                  ),
                                                ),
                                                Expanded(
                                                  flex: 4,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          12,
                                                        ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item.name,
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          // 🆕 Was hardcoded
                                                          // Colors.white, which
                                                          // disappeared against
                                                          // the light-mode card
                                                          // background. Now
                                                          // theme-aware.
                                                          style: TextStyle(
                                                            color: _onBg,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                        const Spacer(),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 10,
                                                                vertical: 6,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color: primary,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  10,
                                                                ),
                                                          ),
                                                          child: Text(
                                                            "\$${item.discountPrice.toStringAsFixed(0)}",
                                                            // Stays white — this
                                                            // sits on solid
                                                            // `primary` teal in
                                                            // both themes, so
                                                            // contrast is fine.
                                                            style:
                                                                const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 13,
                                                                ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),

                                            // Compare checkbox — separate tap
                                            // zone, doesn't trigger navigation
                                            Positioned(
                                              top: 8,
                                              left: 8,
                                              child: GestureDetector(
                                                behavior:
                                                    HitTestBehavior.opaque,
                                                onTap: () {
                                                  setState(() {
                                                    if (isCompareSelected) {
                                                      _compareSelected.remove(
                                                        index,
                                                      );
                                                    } else {
                                                      if (_compareSelected
                                                              .length >=
                                                          3) {
                                                        Get.snackbar(
                                                          "Limit Reached",
                                                          "You can compare up to 3 products at a time",
                                                          snackPosition:
                                                              SnackPosition
                                                                  .BOTTOM,
                                                        );
                                                        return;
                                                      }
                                                      _compareSelected.add(
                                                        index,
                                                      );
                                                    }
                                                  });
                                                },
                                                child: _PopOnChange(
                                                  triggerKey: isCompareSelected,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(3),
                                                    decoration: BoxDecoration(
                                                      color: Colors.black
                                                          .withOpacity(.55),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      isCompareSelected
                                                          ? Icons.check_circle
                                                          : Icons
                                                                .radio_button_unchecked,
                                                      color: isCompareSelected
                                                          ? primary
                                                          : _onBgMuted,
                                                      size: 20,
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
                                },
                              ),
                            ),

                            // Compare CTA — shows once at least one related
                            // product is selected for comparison.
                            if (_compareSelected.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () => _showCompareSheet(product),
                                  icon: const Icon(
                                    Icons.compare_arrows,
                                    color: Colors.black,
                                  ),
                                  label: Text(
                                    "Compare (${_compareSelected.length + 1})",
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  /// ---------------------------------------------------------------------
  /// If this product already exists in the cart (in any attribute
  /// combination), pre-select those attributes so
  /// `_findCartIndexForCurrentSelection` matches it correctly on a fresh
  /// screen instance — otherwise the quantity selector falls back to the
  /// local `quantity` (always 1) instead of the real cart qty.
  /// ---------------------------------------------------------------------
  void _syncSelectedAttributesFromCart() {
    final detail = controller.productDetail.value;
    if (detail == null) return;
    final product = detail.data.product;

    cart.CartItem? match;
    for (final item in cartController.cartItems) {
      if (item.itemId == product.id) {
        match = item;
        break;
      }
    }
    if (match == null) return;

    final attrs = <String, String>{
      for (final attr in match.attributes)
        if (attr.options.isNotEmpty) attr.name: attr.options.first.name,
    };

    if (attrs.isNotEmpty && mounted) {
      setState(() => selectedAttributes = attrs);
    }
  }
}

/// ---------------------------------------------------------------------
/// Fades + slides a child in on first build, after an optional delay.
/// Used to give the page a gentle staggered-reveal feel instead of every
/// section popping in at once. Pass `horizontal: true` for items in a
/// horizontal list (slides in from the right instead of from below).
/// ---------------------------------------------------------------------
class _FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final bool horizontal;

  const _FadeSlideIn({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 480),
    this.horizontal = false,
  });

  @override
  State<_FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: widget.horizontal ? const Offset(0.08, 0) : const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// ---------------------------------------------------------------------
/// Plays a quick scale "pop" whenever `triggerKey` changes value — used
/// for the wishlist heart, quantity number, and small selection ticks.
/// ---------------------------------------------------------------------
class _PopOnChange extends StatefulWidget {
  final Widget child;
  final Object triggerKey;

  const _PopOnChange({required this.child, required this.triggerKey});

  @override
  State<_PopOnChange> createState() => _PopOnChangeState();
}

class _PopOnChangeState extends State<_PopOnChange>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant _PopOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.triggerKey != widget.triggerKey) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// ---------------------------------------------------------------------
/// Simple bounce/scale animation for an icon, triggered externally via
/// a GlobalKey<_BounceIconState> calling `.play()` — used for the
/// AppBar share icon's tap feedback.
/// ---------------------------------------------------------------------
class _BounceIcon extends StatefulWidget {
  final IconData icon;
  final Color color;
  final double size;

  const _BounceIcon({
    super.key,
    required this.icon,
    required this.color,
    this.size = 24,
  });

  @override
  State<_BounceIcon> createState() => _BounceIconState();
}

class _BounceIconState extends State<_BounceIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  /// Called externally via the GlobalKey (see `_shareIconKey.currentState?.play()`).
  void play() {
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Icon(widget.icon, color: widget.color, size: widget.size),
    );
  }
}

/// ---------------------------------------------------------------------
/// Fades + scales a child in once, after an optional delay — used to
/// stagger stars, trust badges, and highlight rows in sequence.
/// ---------------------------------------------------------------------
class _DelayedPop extends StatefulWidget {
  final Widget child;
  final Duration delay;

  const _DelayedPop({required this.child, this.delay = Duration.zero});

  @override
  State<_DelayedPop> createState() => _DelayedPopState();
}

class _DelayedPopState extends State<_DelayedPop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// ---------------------------------------------------------------------
/// Reusable press-scale animation wrapper for buttons
/// Scales down slightly on tap-down, springs back on tap-up/cancel.
/// When onTap is null (disabled state) it stays static — no press feedback.
/// ---------------------------------------------------------------------
class _PressScaleButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  const _PressScaleButton({
    required this.child,
    required this.onTap,
    this.scaleDown = 0.95,
  });

  @override
  State<_PressScaleButton> createState() => _PressScaleButtonState();
}

class _PressScaleButtonState extends State<_PressScaleButton> {
  double _scale = 1.0;

  void _setPressed(bool pressed) {
    if (widget.onTap == null) return; // disabled → no press feedback
    setState(() => _scale = pressed ? widget.scaleDown : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Full-screen pinch-to-zoom image gallery viewer
/// ---------------------------------------------------------------------
class _FullScreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;
  final String heroTag;

  const _FullScreenImageViewer({
    required this.images,
    required this.initialIndex,
    required this.heroTag,
  });

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer>
    with SingleTickerProviderStateMixin {
  static Color get primary => ThemeController.to.accentColor.value;

  late final PageController _pageController;
  late int _currentIndex;
  TapDownDetails? _doubleTapDetails;
  late final AnimationController _zoomAnimController;

  final Map<int, TransformationController> _transformControllers = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  TransformationController _controllerFor(int index) {
    return _transformControllers.putIfAbsent(
      index,
      () => TransformationController(),
    );
  }

  void _handleDoubleTap(int index) {
    final controller = _controllerFor(index);
    final isZoomedIn = controller.value != Matrix4.identity();

    if (isZoomedIn) {
      controller.value = Matrix4.identity();
      return;
    }

    final tapPos = _doubleTapDetails?.localPosition ?? Offset.zero;
    final zoomed = Matrix4.identity()
      ..translate(-tapPos.dx * 1.5, -tapPos.dy * 1.5)
      ..scale(2.5);
    controller.value = zoomed;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _zoomAnimController.dispose();
    for (final c in _transformControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              final url = widget.images[index];
              final child = url.startsWith('http')
                  ? Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.image_not_supported,
                        color: Colors.white54,
                        size: 48,
                      ),
                    )
                  : const Icon(
                      Icons.broken_image,
                      color: Colors.white54,
                      size: 48,
                    );

              return GestureDetector(
                onDoubleTapDown: (details) => _doubleTapDetails = details,
                onDoubleTap: () => _handleDoubleTap(index),
                child: InteractiveViewer(
                  transformationController: _controllerFor(index),
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: index == widget.initialIndex
                        ? Hero(tag: widget.heroTag, child: child)
                        : child,
                  ),
                ),
              );
            },
          ),

          // Close button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 8,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(_currentIndex),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, color: Colors.white),
              ),
            ),
          ),

          // Page counter
          if (widget.images.length > 1)
            Positioned(
              top: MediaQuery.of(context).padding.top + 14,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "${_currentIndex + 1} / ${widget.images.length}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),

          /// Dot indicator
          if (widget.images.length > 1)
            Positioned(
              bottom: MediaQuery.of(context).padding.bottom + 24,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.images.length, (index) {
                  final isActive = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isActive ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive ? primary : Colors.white38,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Full-screen mp4/direct-video player with Amazon/Flipkart-style
/// controls — play/pause, seek bar, timestamps, mute, auto-hiding
/// overlay, and a close button.
/// ---------------------------------------------------------------------
class _FullScreenMp4Player extends StatefulWidget {
  final String url;

  const _FullScreenMp4Player({required this.url});

  @override
  State<_FullScreenMp4Player> createState() => _FullScreenMp4PlayerState();
}

class _FullScreenMp4PlayerState extends State<_FullScreenMp4Player> {
  static Color get primary => ThemeController.to.accentColor.value;

  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;
  bool _muted = false;
  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.url),
      );
      await controller.initialize();
      await controller.play();
      controller.addListener(_onTick);

      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _ready = true;
      });
      _scheduleHide();
    } catch (e) {
      debugPrint("FULLSCREEN VIDEO INIT ERROR: $e");
      if (mounted) setState(() => _failed = true);
    }
  }

  void _onTick() {
    if (mounted) setState(() {});
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showControls = false);
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _scheduleHide();
  }

  void _togglePlay() {
    if (_controller == null) return;
    setState(() {
      _controller!.value.isPlaying ? _controller!.pause() : _controller!.play();
    });
    _scheduleHide();
  }

  void _toggleMute() {
    if (_controller == null) return;
    setState(() {
      _muted = !_muted;
      _controller!.setVolume(_muted ? 0 : 1);
    });
  }

  String _fmt(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return h > 0 ? "$h:${two(m)}:${two(s)}" : "${two(m)}:${two(s)}";
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTap: _toggleControls,
          behavior: HitTestBehavior.opaque,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Center(
                child: _failed
                    ? const Text(
                        "Could not play video",
                        style: TextStyle(color: Colors.white70),
                      )
                    : (_ready && _controller != null
                          ? AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: VideoPlayer(_controller!),
                            )
                          : CircularProgressIndicator(color: primary)),
              ),

              if (_showControls) ...[
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white),
                    ),
                  ),
                ),
                if (_ready && _controller != null)
                  Center(
                    child: IconButton(
                      iconSize: 60,
                      onPressed: _togglePlay,
                      icon: Icon(
                        _controller!.value.isPlaying
                            ? Icons.pause_circle_filled
                            : Icons.play_circle_filled,
                        color: Colors.white.withOpacity(.9),
                      ),
                    ),
                  ),
                if (_ready && _controller != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 16,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        VideoProgressIndicator(
                          _controller!,
                          allowScrubbing: true,
                          colors: VideoProgressColors(
                            playedColor: primary,
                            bufferedColor: Colors.white24,
                            backgroundColor: Colors.white10,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              _fmt(_controller!.value.position),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              onPressed: _toggleMute,
                              icon: Icon(
                                _muted ? Icons.volume_off : Icons.volume_up,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            Text(
                              _fmt(_controller!.value.duration),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
