import 'package:flutter/material.dart';

class NotificationModel {
  final String title;
  final String subtitle;
  final DateTime time;
  final String iconKey;

  /// Read/unread state, shown as a dot next to the title (Amazon/
  /// Flipkart-style). Mutable on purpose — the controller flips this in
  /// place and calls `_notifications.refresh()` rather than rebuilding a
  /// whole new model instance every time something is marked read.
  bool isRead;

  /// Sequential per-user order display number (same number OrderScreen
  /// shows as "Order #N"), so the card can show it directly instead of it
  /// being buried inside the subtitle text. Null for non-order
  /// notifications (offers, wallet credit, etc.)
  final int? orderNumber;

  NotificationModel({
    required this.title,
    required this.subtitle,
    required this.time,
    this.iconKey = "info",
    this.isRead = false,
    this.orderNumber,
  });

  Map<String, dynamic> toJson() => {
    "title": title,
    "subtitle": subtitle,
    "time": time.toIso8601String(),
    "iconKey": iconKey,
    "isRead": isRead,
    "orderNumber": orderNumber,
  };

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      title: json["title"] ?? "",
      subtitle: json["subtitle"] ?? "",
      time: DateTime.tryParse(json["time"] ?? "") ?? DateTime.now(),
      iconKey: json["iconKey"] ?? "info",
      // FIX: default to `true` (read) for any notification saved by an
      // older app version that predates this field, so nothing old
      // suddenly shows up as "new" after an update.
      isRead: json["isRead"] ?? true,
      orderNumber: json["orderNumber"] is int ? json["orderNumber"] : null,
    );
  }

  IconData get icon {
    switch (iconKey) {
      case "order_confirmed":
        return Icons.check_circle_outline;
      case "order_cancelled":
        return Icons.cancel_outlined;
      case "payment":
        return Icons.payment;
      case "shipped":
        return Icons.local_shipping_outlined;
      case "offer":
        return Icons.local_offer_outlined;
      case "wallet":
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  /// Per-category tint used for the small icon chip, the way Amazon
  /// colors its order/payment/offer icons differently instead of using one
  /// flat brand-gradient for every row.
  Color get iconColor {
    switch (iconKey) {
      case "order_confirmed":
        return const Color(0xFF2E9B57);
      case "order_cancelled":
        return const Color(0xFFE0483F);
      case "payment":
        return const Color(0xFF5B6DF0);
      case "shipped":
        return const Color(0xFFE8912C);
      case "offer":
        return const Color(0xFFE0459B);
      case "wallet":
        return const Color(0xFF13A89B);
      default:
        return const Color(0xFF8892A6);
    }
  }

  /// Returns a human readable relative time like "2 min ago", "1 hour ago"
  String get timeAgo {
    final diff = DateTime.now().difference(time);

    if (diff.inSeconds < 60) {
      return "Just now";
    } else if (diff.inMinutes < 60) {
      return "${diff.inMinutes} min ago";
    } else if (diff.inHours < 24) {
      return "${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago";
    } else if (diff.inDays < 7) {
      return "${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago";
    } else {
      return "${time.day}/${time.month}/${time.year}";
    }
  }
}