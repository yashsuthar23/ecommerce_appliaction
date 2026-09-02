import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Model/notification_model.dart';

class NotificationController extends GetxController {
  static const _prefKey = 'stored_notifications';

  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;

  List<NotificationModel> get notifications => _notifications.reversed.toList();

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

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
    int? orderNumber,
  }) {
    _notifications.add(
      NotificationModel(
        title: title,
        subtitle: subtitle,
        time: DateTime.now(),
        iconKey: iconKey,
        isRead: false,
        orderNumber: orderNumber,
      ),
    );
    _saveToPrefs();
  }

  /// Mark a single notification read (called on tap).
  void markAsRead(NotificationModel item) {
    if (item.isRead) return;
    item.isRead = true;
    _notifications.refresh();
    _saveToPrefs();
  }

  /// Mark a single notification back to unread (per-row menu).
  void markAsUnread(NotificationModel item) {
    if (!item.isRead) return;
    item.isRead = false;
    _notifications.refresh();
    _saveToPrefs();
  }

  /// Mark everything read in one shot (the "Mark all read" action).
  void markAllAsRead() {
    for (final item in _notifications) {
      item.isRead = true;
    }
    _notifications.refresh();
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

  /// Completely reset local notifications for the current session.
  Future<void> resetForLogout() async {
    _notifications.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
  }
}
