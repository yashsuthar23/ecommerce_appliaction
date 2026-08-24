import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/notification_model.dart';

class NotificationController extends GetxController {
  static const _prefKey = 'stored_notifications';

  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;

  List<NotificationModel> get notifications => _notifications.reversed.toList();

  int get unreadCount => _notifications.length;

  @override
  void onInit() {
    super.onInit();
    _loadFromPrefs();
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null) return;
    final List decoded = jsonDecode(raw);
    _notifications.value = decoded
        .map((e) => NotificationModel.fromJson(e))
        .toList();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_notifications.map((e) => e.toJson()).toList());
    await prefs.setString(_prefKey, encoded);
  }

  void addNotification({
    required String title,
    required String subtitle,
    String iconKey = "info",
  }) {
    _notifications.add(
      NotificationModel(
        title: title,
        subtitle: subtitle,
        time: DateTime.now(),
        iconKey: iconKey,
      ),
    );
    _saveToPrefs();
  }

  void removeNotification(NotificationModel item) {
    _notifications.remove(item);
    _saveToPrefs();
  }

  void removeAt(int displayedIndex) {
    final item = notifications[displayedIndex];
    _notifications.remove(item);
    _saveToPrefs();
  }

  void clearAll() {
    _notifications.clear();
    _saveToPrefs();
  }
}
