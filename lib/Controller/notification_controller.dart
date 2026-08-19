import 'package:get/get.dart';
import '../Model/notification_model.dart';

/// GetX-based notification store.
/// Registered once (e.g. in main.dart via Get.put(NotificationController())),
/// then call Get.find<NotificationController>().addNotification(...)
/// from anywhere - every screen using Obx/GetX will update automatically.
class NotificationController extends GetxController {
  final RxList<NotificationModel> _notifications = <NotificationModel>[].obs;

  /// Newest first
  List<NotificationModel> get notifications =>
      _notifications.reversed.toList();

  int get unreadCount => _notifications.length;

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
  }

  void clearAll() {
    _notifications.clear();
  }
}