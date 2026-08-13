import 'dart:async';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Controls the countdown timer for the Flash Sale banner.
///
/// The end time is persisted in SharedPreferences so the countdown
/// survives app restarts. Once the timer hits zero, the sale window
/// automatically restarts for another [saleDuration].
class FlashSaleController extends GetxController {
  static const String _flashSaleKey = "flash_sale_end_time";

  /// How long each flash-sale window lasts.
  static const Duration saleDuration = Duration(
    hours: 2,
    minutes: 45,
    seconds: 12,
  );

  final Rx<Duration> remainingTime = Duration.zero.obs;

  Timer? _timer;
  DateTime endTime = DateTime.now();

  @override
  void onInit() {
    super.onInit();
    _initializeTimer();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  // ---------------------------------------------------------------------
  // Setup
  // ---------------------------------------------------------------------

  Future<void> _initializeTimer() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTime = prefs.getString(_flashSaleKey);

    if (savedTime != null) {
      endTime =
          DateTime.tryParse(savedTime) ?? DateTime.now().add(saleDuration);
    } else {
      endTime = DateTime.now().add(saleDuration);
      await prefs.setString(_flashSaleKey, endTime.toIso8601String());
    }

    if (endTime.isBefore(DateTime.now())) {
      await restartFlashSale();
    }

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _updateTime();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
  }

  // ---------------------------------------------------------------------
  // Tick / restart
  // ---------------------------------------------------------------------

  Future<void> _updateTime() async {
    final diff = endTime.difference(DateTime.now());

    if (diff.isNegative) {
      await restartFlashSale();
      return;
    }

    remainingTime.value = diff;
  }

  /// Starts a brand-new sale window and persists the new end time.
  Future<void> restartFlashSale() async {
    final prefs = await SharedPreferences.getInstance();

    endTime = DateTime.now().add(saleDuration);
    await prefs.setString(_flashSaleKey, endTime.toIso8601String());

    remainingTime.value = saleDuration;
  }

  // ---------------------------------------------------------------------
  // Derived values
  // ---------------------------------------------------------------------

  /// Formatted as HH:MM:SS for display in the countdown row.
  String get formattedTime {
    final duration = remainingTime.value;

    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');

    return "$hours:$minutes:$seconds";
  }

  bool get isFlashSaleRunning => remainingTime.value.inSeconds > 0;
}
