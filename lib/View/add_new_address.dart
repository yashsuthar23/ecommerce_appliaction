import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:geolocator/geolocator.dart';

import '../Controller/address_controller.dart';
import '../Model/address_model.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class AddNewAddressScreen extends StatefulWidget {
  const AddNewAddressScreen({super.key});

  @override
  State<AddNewAddressScreen> createState() => _AddNewAddressScreenState();
}

class _AddNewAddressScreenState extends State<AddNewAddressScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final AddressController controller = Get.find<AddressController>();

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF071C2F);

  bool _isDark = true;
  Color _onBg = Colors.white;
  Color _onBgMuted = Colors.white.withOpacity(.75);
  Color _onBgFaint = Colors.white60;
  Color _onBgFainter = Colors.white38;
  Color _cardBg = Colors.white.withOpacity(.10);
  Color _cardBorder = Colors.white.withOpacity(.08);
  Color _fieldBg = Colors.white.withOpacity(.08);
  List<Color> _bgGradient = const [darkBg, Color(0xFF0D6A62)];

  void _refreshTheme(BuildContext context) {
    _isDark = Theme.of(context).brightness == Brightness.dark;
    if (_isDark) {
      _onBg = Colors.white;
      _onBgMuted = Colors.white.withOpacity(.75);
      _onBgFaint = Colors.white60;
      _onBgFainter = Colors.white38;
      _cardBg = Colors.white.withOpacity(.10);
      _cardBorder = Colors.white.withOpacity(.08);
      _fieldBg = Colors.white.withOpacity(.08);
      _bgGradient = const [darkBg, Color(0xFF0D6A62)];
    } else {
      _onBg = const Color(0xFF0B2530);
      _onBgMuted = const Color(0xFF4B6B70);
      _onBgFaint = const Color(0xFF6B8A8E);
      _onBgFainter = const Color(0xFF8FA8AB);
      _cardBg = Colors.white;
      _cardBorder = const Color(0xFFD8EDEA);
      _fieldBg = const Color(0xFFF1FAF8);
      _bgGradient = const [Color(0xFFEFFBF9), Color(0xFFD7EFEA)];
    }
  }

  final shipAddress1 = TextEditingController();
  final shipAddress2 = TextEditingController();
  final city = TextEditingController();
  final zip = TextEditingController();

  bool _isSaving = false;

  /// ---------------- Entrance / micro-interaction animations ----------------

  // Drives every "on-screen appear" animation (header, map, staggered
  // fields). A single controller keeps everything in sync instead of
  // juggling one AnimationController per widget.
  late final AnimationController _entranceCtrl;

  // Continuous, subtle idle bounce for the fixed center pin — draws the
  // eye to the drop point the way Google Maps' pin does.
  late final AnimationController _pinBounceCtrl;
  late final Animation<double> _pinBounceAnim;

  /// ---------------- Drag-to-pin map (Amazon / Flipkart style) ----------------

  final MapController _mapController = MapController();

  // Default center (India) until we know better.
  static const latlong.LatLng _defaultCenter = latlong.LatLng(22.9734, 78.6569);

  latlong.LatLng _pinCenter = _defaultCenter;
  double _mapZoom = 5;

  bool _resolvingPin = false; // reverse-geocoding while dragging
  bool _fetchingGps = false; // "use current location" in progress
  String? _mapError;

  // True when the last GPS fix came back flagged as mocked/simulated
  // (e.g. an emulator with no location set, or a spoofing app). We still
  // use the location — useful during development — but warn the user so
  // a fake location doesn't get saved as a real delivery address.
  bool _locationMocked = false;

  // Live label shown under the map — mirrors what's already been written
  // into the form fields below (auto-applied, Google Maps style).
  String? _previewLine;
  String? _previewArea; // e.g. "District, State"
  bool _hasPreview = false;
  bool _justUpdated = false;
  Timer? _justUpdatedTimer;

  // While true, reverse-geocode results are written into the form fields
  // (live drag behaviour). While false, only the map label updates — used
  // for the initial silent locate on Edit, so we don't clobber the address
  // the user actually saved with an approximate nearby address.
  bool _autoFillFields = true;

  // The landmark (Address Line 2) is never auto-filled from reverse-geocode
  // results — Nominatim can't infer it. But when editing a saved address
  // and the user then actively moves the pin to a genuinely different spot,
  // the OLD landmark ("Near high school") becomes stale and misleading next
  // to the newly-detected street/city. We clear it exactly once, on the
  // first real user-initiated relocation, so it doesn't look like it's
  // "stuck". After that single clear, further small drags won't keep
  // wiping whatever new landmark the user has started typing.
  bool _landmarkClearedOnce = false;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pinBounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pinBounceAnim = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _pinBounceCtrl, curve: Curves.easeInOut),
    );

    final address = controller.address.value;

    if (address != null) {
      shipAddress1.text = address.shipAddress1 ?? '';
      // Address Line 2 (landmark/area) — loaded so editing an existing
      // address doesn't silently drop it on the next save.
      shipAddress2.text = address.shipAddress2 ?? '';
      city.text = address.shipCity ?? '';
      zip.text = address.shipZip ?? '';
    }

    // Kick the entrance animation off right away — header/map/fields fade
    // and slide in together while the (possibly async) location work below
    // happens in the background.
    _entranceCtrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final hasExisting =
          (address?.shipZip ?? '').isNotEmpty ||
              (address?.shipCity ?? '').isNotEmpty;

      if (hasExisting) {
        // Editing a saved address: only position the map pin near the
        // saved city/pincode for reference — don't let the reverse-geocode
        // result overwrite the address text that was actually saved.
        _autoFillFields = false;
        await _locateFromTypedAddress(silent: true);
        if (mounted) setState(() => _autoFillFields = true);
      } else {
        await _useCurrentLocation();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _justUpdatedTimer?.cancel();
    _entranceCtrl.dispose();
    _pinBounceCtrl.dispose();
    shipAddress1.dispose();
    shipAddress2.dispose();
    city.dispose();
    zip.dispose();
    super.dispose();
  }

  // ---- entrance-animation helpers -----------------------------------

  Animation<double> _interval(double start, double end) {
    return CurvedAnimation(
      parent: _entranceCtrl,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
  }

  /// Fade + slide DOWN into place (used for the header).
  Widget _fadeSlideDown({
    required double start,
    required double end,
    required Widget child,
  }) {
    final anim = _interval(start, end);
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, child) => Opacity(
        opacity: anim.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - anim.value) * -18),
          child: child,
        ),
      ),
    );
  }

  /// Fade + slide UP into place (used for staggered form fields).
  Widget _fadeSlideUp({
    required double start,
    required double end,
    required Widget child,
    double distance = 20,
  }) {
    final anim = _interval(start, end);
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, child) => Opacity(
        opacity: anim.value.clamp(0.0, 1.0),
        child: Transform.translate(
          offset: Offset(0, (1 - anim.value) * distance),
          child: child,
        ),
      ),
    );
  }

  /// Fade + scale into place (used for the map card).
  Widget _fadeScale({
    required double start,
    required double end,
    required Widget child,
  }) {
    final anim = _interval(start, end);
    return AnimatedBuilder(
      animation: anim,
      child: child,
      builder: (context, child) => Opacity(
        opacity: anim.value.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: 0.94 + (0.06 * anim.value),
          child: child,
        ),
      ),
    );
  }

  void _moveMap(latlong.LatLng point, double zoom) {
    _mapZoom = zoom;
    _pinCenter = point;
    try {
      _mapController.move(point, zoom);
    } catch (_) {
      // Map not ready yet — initialCenter below will place it correctly.
    }
  }

  /// Reverse-geocode a lat/lng and write the result straight into the form
  /// fields — this is what makes it feel "live" like Google Maps, where the
  /// address label at the bottom updates automatically as you drag the pin,
  /// no extra "confirm" tap needed. User-typed edits below remain fully
  /// editable afterward.
  Future<void> _reverseGeocodePin(latlong.LatLng point) async {
    setState(() {
      _resolvingPin = true;
      _mapError = null;
    });

    try {
      final res = await http.get(
        Uri.parse(
          "https://nominatim.openstreetmap.org/reverse?format=json&lat=${point.latitude}&lon=${point.longitude}&zoom=18&addressdetails=1",
        ),
        headers: {"User-Agent": "eMartApp/1.0"},
      );

      if (res.statusCode != 200) throw Exception("Reverse geocode failed");

      final data = jsonDecode(res.body);
      final address = data['address'] ?? {};

      final detectedZip = (address['postcode'] ?? '').toString();
      final stateDistrict = (address['state_district'] ?? '').toString();
      final cityLevel =
      (address['city'] ??
          address['town'] ??
          address['municipality'] ??
          address['village'] ??
          '')
          .toString();
      final detectedCity = cityLevel.isNotEmpty ? cityLevel : stateDistrict;
      final road = (address['road'] ?? '').toString();
      final suburb = (address['suburb'] ?? address['neighbourhood'] ?? '')
          .toString();
      final houseNumber = (address['house_number'] ?? '').toString();
      final state = (address['state'] ?? '').toString();
      final district = stateDistrict.isNotEmpty ? stateDistrict : detectedCity;

      final line = [
        houseNumber,
        road,
        suburb,
      ].where((e) => e.isNotEmpty).join(", ");

      if (!mounted) return;

      final resolved =
          line.isNotEmpty || detectedCity.isNotEmpty || detectedZip.isNotEmpty;

      setState(() {
        _resolvingPin = false;

        if (!_autoFillFields) {
          // This was the silent initial pin placement on Edit — it's only
          // an approximate area, and showing it as a label would look like
          // it contradicts the real saved address in the fields below.
          // Just park the pin quietly; say nothing.
          return;
        }

        _previewLine = line;
        _previewArea = [district, state].where((e) => e.isNotEmpty).join(", ");
        _hasPreview = resolved;

        if (resolved) {
          // Auto-fill — live, like Google Maps' address bar.
          if (line.isNotEmpty) shipAddress1.text = line;
          if (detectedCity.isNotEmpty) city.text = detectedCity;
          if (detectedZip.isNotEmpty) zip.text = detectedZip;

          // See _landmarkClearedOnce doc comment: the old landmark no
          // longer applies once the pin has actually been moved, so clear
          // it a single time rather than leaving stale text sitting next
          // to a now-different address.
          if (!_landmarkClearedOnce) {
            shipAddress2.text = '';
            _landmarkClearedOnce = true;
          }

          _justUpdated = true;
          _justUpdatedTimer?.cancel();
          _justUpdatedTimer = Timer(const Duration(seconds: 2), () {
            if (mounted) setState(() => _justUpdated = false);
          });
        } else {
          _mapError = "Couldn't identify this location, try a nearby spot";
        }
      });
    } catch (e) {
      debugPrint("REVERSE GEOCODE ERROR: $e");
      if (!mounted) return;
      setState(() {
        _resolvingPin = false;
        _mapError = "Couldn't resolve this location";
      });
    }
  }

  void _onMapPositionChanged(MapCamera camera, bool hasGesture) {
    _pinCenter = camera.center;
    if (!hasGesture) return;

    // Debounce so we don't hammer the API on every frame of the drag —
    // fires shortly after the user stops moving the map.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      _reverseGeocodePin(_pinCenter);
    });
  }

  /// GPS -> move map -> reverse geocode.
  Future<void> _useCurrentLocation() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _fetchingGps = true;
      _mapError = null;
      _locationMocked = false;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _fetchingGps = false;
          _mapError = "Please enable location services";
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _fetchingGps = false;
            _mapError = "Location permission denied";
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _fetchingGps = false;
          _mapError =
          "Location permission permanently denied. Enable it from app settings.";
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final point = latlong.LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        _fetchingGps = false;
        // isMocked is reliably reported on Android (emulator default
        // location, or a spoofing app); iOS doesn't expose this and will
        // always report false, so this is a best-effort check, not a
        // guarantee.
        _locationMocked = position.isMocked;
      });

      _moveMap(point, 16);
      await _reverseGeocodePin(point);
    } catch (e) {
      debugPrint("CURRENT LOCATION ERROR: $e");
      if (!mounted) return;
      setState(() {
        _fetchingGps = false;
        _mapError = "Could not fetch current location";
      });
    }
  }

  /// Forward-geocode whatever address is currently in the form (street +
  /// city + pincode, using whichever parts are filled in) and move the map
  /// pin there. Using the full address — not just city/pincode — is what
  /// makes the pin land near the actual saved address on Edit instead of a
  /// generic point somewhere else in the same pincode.
  Future<void> _locateFromTypedAddress({bool silent = false}) async {
    final enteredAddress1 = shipAddress1.text.trim();
    final enteredZip = zip.text.trim();
    final enteredCity = city.text.trim();

    if (enteredAddress1.isEmpty && enteredZip.isEmpty && enteredCity.isEmpty) {
      if (!silent) {
        setState(() => _mapError = "Enter an address, pincode, or city first");
      }
      return;
    }

    if (enteredZip.isNotEmpty) {
      final pincodeRegex = RegExp(r'^[1-9][0-9]{5}$');
      if (!pincodeRegex.hasMatch(enteredZip)) {
        if (!silent) {
          setState(() => _mapError = "Enter a valid 6-digit pincode");
        }
        return;
      }
    }

    if (!silent) {
      FocusScope.of(context).unfocus();
      setState(() {
        _resolvingPin = true;
        _mapError = null;
        // Typed-address lookup, so any earlier GPS-mocked warning no
        // longer applies.
        _locationMocked = false;
      });
    }

    try {
      // Try the most specific query first (full address), then fall back to
      // progressively broader ones if Nominatim can't match it exactly.
      final candidateQueries = <String>[
        if (enteredAddress1.isNotEmpty)
          [
            enteredAddress1,
            enteredCity,
            enteredZip,
            "India",
          ].where((e) => e.isNotEmpty).join(", "),
        if (enteredZip.isNotEmpty) "$enteredZip, India",
        if (enteredCity.isNotEmpty) "$enteredCity, India",
      ];

      double? lat;
      double? lng;

      for (final q in candidateQueries) {
        final geoRes = await http.get(
          Uri.parse(
            "https://nominatim.openstreetmap.org/search?format=json&limit=1&q=${Uri.encodeComponent(q)}",
          ),
          headers: {"User-Agent": "eMartApp/1.0"},
        );

        if (geoRes.statusCode == 200) {
          final geoData = jsonDecode(geoRes.body);
          if (geoData is List && geoData.isNotEmpty) {
            lat = double.tryParse(geoData[0]['lat'].toString());
            lng = double.tryParse(geoData[0]['lon'].toString());
          }
        }

        if (lat != null && lng != null) break; // good match, stop here
      }

      if (!mounted) return;

      if (lat == null || lng == null) {
        setState(() {
          _resolvingPin = false;
          if (!silent) _mapError = "Could not locate this address on map";
        });
        return;
      }

      final point = latlong.LatLng(lat, lng);
      _moveMap(point, 17);
      await _reverseGeocodePin(point);
    } catch (e) {
      debugPrint("FORWARD GEOCODE ERROR: $e");
      if (!mounted) return;
      setState(() {
        _resolvingPin = false;
        if (!silent) _mapError = "Could not locate this address. Try again.";
      });
    }
  }

  Future<void> saveAddress() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    _isSaving = true;

    final success = await controller.saveAddress(
      AddressData(
        shipAddress1: shipAddress1.text.trim(),
        shipAddress2: shipAddress2.text.trim(),
        shipCity: city.text.trim(),
        shipZip: zip.text.trim(),
        shipCountry: "India",
        // Amazon/Flipkart-style: a single address is shown and used to the
        // user, so billing is always mirrored from shipping. There's no
        // separate billing UI in this screen.
        billAddress1: shipAddress1.text.trim(),
        billAddress2: shipAddress2.text.trim(),
        billCity: city.text.trim(),
        billZip: zip.text.trim(),
        billCountry: "India",
      ),
    );

    if (success) {
      await controller.fetchAddress();

      if (mounted) {
        Get.back(result: true, closeOverlays: true);
      }
    }

    _isSaving = false;
  }

  @override
  Widget build(BuildContext context) {
    _refreshTheme(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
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
          child: GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header — fade + slide down.
                    _fadeSlideDown(
                      start: 0.0,
                      end: 0.45,
                      child: _buildHeader(),
                    ),
                    const SizedBox(height: 6),
                    // 2. Map — fade + scale.
                    _fadeScale(
                      start: 0.10,
                      end: 0.60,
                      child: _mapPicker(),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      child: Column(
                        children: [
                          // 5. Form fields — staggered fade + slide up.
                          _fadeSlideUp(
                            start: 0.35,
                            end: 0.75,
                            child: _field(
                              shipAddress1,
                              "Address (House no, Street, Landmark)",
                              Icons.home_outlined,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _fadeSlideUp(
                            start: 0.42,
                            end: 0.82,
                            child: _field(
                              shipAddress2,
                              "Landmark / Area (optional)",
                              Icons.flag_outlined,
                              TextInputType.text,
                              null,
                              false,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _fadeSlideUp(
                            start: 0.49,
                            end: 0.89,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _field(
                                    city,
                                    "City",
                                    Icons.location_on_outlined,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: _field(
                                    zip,
                                    "Pincode",
                                    Icons.pin_drop_outlined,
                                    TextInputType.number,
                                        (_) => _locateFromTypedAddress(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          _fadeSlideUp(
                            start: 0.55,
                            end: 0.92,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: _PressScale(
                                child: TextButton.icon(
                                  onPressed: _resolvingPin
                                      ? null
                                      : () => _locateFromTypedAddress(),
                                  style: TextButton.styleFrom(
                                    foregroundColor: primary,
                                    padding: EdgeInsets.zero,
                                  ),
                                  icon:
                                  const Icon(Icons.map_outlined, size: 16),
                                  label: const Text(
                                    "Locate this on map",
                                    style:
                                    TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          _fadeSlideUp(
                            start: 0.62,
                            end: 1.0,
                            child: Obx(
                                  () => SizedBox(
                                width: double.infinity,
                                height: 58,
                                // 7. Save button — scale on press +
                                // AnimatedSwitcher between text/spinner.
                                // NOTE: this button always sits on the fixed
                                // `primary` teal background, in both themes,
                                // so its content stays white in both themes
                                // too (not tied to _onBg).
                                child: _PressScale(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primary,
                                      disabledBackgroundColor:
                                      primary.withOpacity(0.4),
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(18),
                                      ),
                                    ),
                                    onPressed: controller.isLoading.value
                                        ? null
                                        : saveAddress,
                                    child: AnimatedSwitcher(
                                      duration:
                                      const Duration(milliseconds: 250),
                                      transitionBuilder: (child, anim) =>
                                          FadeTransition(
                                            opacity: anim,
                                            child: ScaleTransition(
                                              scale: anim,
                                              child: child,
                                            ),
                                          ),
                                      child: controller.isLoading.value
                                          ? const SizedBox(
                                        key: ValueKey('save_loading'),
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                          : const Text(
                                        "Save Address",
                                        key: ValueKey('save_text'),
                                        style: TextStyle(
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
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 6),
      child: Row(
        children: [
          // 8. Back button — scale + ripple.
          _PressScale(
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _cardBorder,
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
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "Set delivery location",
              style: TextStyle(
                color: _onBg,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Amazon / Flipkart style picker:
  /// - the pin is fixed at the screen center
  /// - the map moves underneath it as the user drags
  /// - a floating GPS button re-centers on the device location
  /// - a preview strip + confirm button sits right below the map
  Widget _mapPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            SizedBox(
              height: 260,
              width: double.infinity,
              child: FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _pinCenter,
                  initialZoom: _mapZoom,
                  onPositionChanged: _onMapPositionChanged,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: "com.emart.app",
                  ),
                ],
              ),
            ),

            // Fixed center pin — does NOT move with the map, the map moves
            // underneath it. This is the core Flipkart/Amazon interaction.
            // 3. Subtle continuous bounce keeps it feeling "alive".
            IgnorePointer(
              child: Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 30),
                  child: AnimatedBuilder(
                    animation: _pinBounceAnim,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(0, _pinBounceAnim.value),
                      child: child,
                    ),
                    child: Icon(
                      Icons.location_pin,
                      color: primary,
                      size: 42,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(.4),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Small shadow dot under the pin to sell the "pin touching the
            // ground" illusion while the map pans. It subtly squashes in
            // sync with the pin's bounce for a grounded feel.
            IgnorePointer(
              child: Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: AnimatedBuilder(
                    animation: _pinBounceAnim,
                    builder: (context, child) {
                      // Pin is highest (most negative offset) at the peak
                      // of the bounce, so shrink the shadow then.
                      final t = (-_pinBounceAnim.value / 6).clamp(0.0, 1.0);
                      return Transform.scale(
                        scale: 1.0 - (t * 0.35),
                        child: child,
                      );
                    },
                    child: Container(
                      width: 8,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            if (_resolvingPin)
              Positioned(
                top: 12,
                left: 12,
                child: _pillBadge(
                  child: SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primary,
                    ),
                  ),
                  label: "Locating...",
                ),
              ),

            Positioned(
              right: 12,
              bottom: 12,
              // 6. GPS button — scale + ripple.
              child: _PressScale(
                child: _roundIconButton(
                  icon: _fetchingGps ? null : Icons.my_location,
                  loading: _fetchingGps,
                  onTap: _fetchingGps ? null : _useCurrentLocation,
                ),
              ),
            ),
          ],
        ),

        // Live address label — updates automatically as the pin moves,
        // no confirm tap needed (Google Maps style).
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          color: _justUpdated
              ? primary.withOpacity(.10)
              : _onBg.withOpacity(.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_locationMocked)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orangeAccent,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "This looks like a simulated location, not your real GPS. "
                              "Please verify or type your address manually.",
                          style: const TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_mapError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    _mapError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              // 4. Address preview — AnimatedSwitcher cross-fades/slides
              // between the placeholder hint and each new resolved address.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: Row(
                  key: ValueKey(
                    _hasPreview ? '$_previewLine|$_previewArea' : 'placeholder',
                  ),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _justUpdated ? Icons.check_circle : Icons.place_outlined,
                      color: primary,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _hasPreview
                            ? [
                          if ((_previewLine ?? '').isNotEmpty) _previewLine,
                          if ((_previewArea ?? '').isNotEmpty) _previewArea,
                        ].whereType<String>().join(" · ")
                            : "Drag the map — the address below updates automatically",
                        style: TextStyle(
                          color: _onBgMuted,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // NOTE: this badge always floats over the map tiles (a fixed-color
  // surface, not the themed page background), so its colors are
  // intentionally hardcoded in both themes rather than driven by _onBg.
  Widget _pillBadge({required Widget child, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: darkBg.withOpacity(.85),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  // NOTE: this is a floating FAB over the map (fixed white circle with a
  // dark icon), not part of the themed page background, so it stays the
  // same in both themes rather than following _onBg/darkBg.
  Widget _roundIconButton({
    IconData? icon,
    bool loading = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: loading
            ? Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: primary,
          ),
        )
            : Icon(icon, color: darkBg, size: 22),
      ),
    );
  }

  /// [required] controls whether the field must be non-empty to submit.
  /// Address Line 2 (landmark) is the only optional field on this form —
  /// everything else stays required as before.
  Widget _field(
      TextEditingController controller,
      String hint,
      IconData icon, [
        TextInputType keyboard = TextInputType.text,
        void Function(String)? onSubmitted,
        bool required = true,
      ]) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      onFieldSubmitted: onSubmitted,
      style: TextStyle(color: _onBg),
      validator: required
          ? (value) {
        if (value == null || value.trim().isEmpty) {
          return "Required";
        }
        return null;
      }
          : null,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: _onBgMuted),
        hintText: hint,
        hintStyle: TextStyle(color: _onBgFaint),
        filled: true,
        fillColor: _fieldBg,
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
          borderSide: BorderSide(color: _cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: const TextStyle(
          color: Colors.redAccent,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Lightweight "press to shrink slightly" wrapper used for every tappable
/// control on this screen (back button, GPS button, locate-on-map button,
/// save button). It only adds a visual scale on press/release — it uses a
/// [Listener] rather than a [GestureDetector], so it never competes with
/// the child's own [InkWell]/[ElevatedButton] for the tap, and the child's
/// native ripple keeps working exactly as before.
class _PressScale extends StatefulWidget {
  final Widget child;

  const _PressScale({required this.child});

  @override
  State<_PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<_PressScale> {
  double _scale = 1.0;

  void _setPressed(bool pressed) {
    if (!mounted) return;
    setState(() => _scale = pressed ? 0.94 : 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}