import 'package:flutter/material.dart';

class NotificationModel {
  final String title;
  final String subtitle;
  final DateTime time;
  final String iconKey;

  NotificationModel({
    required this.title,
    required this.subtitle,
    required this.time,
    this.iconKey = "info",
  });

  Map<String, dynamic> toJson() => {
    "title": title,
    "subtitle": subtitle,
    "time": time.toIso8601String(),
    "iconKey": iconKey,
  };

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      title: json["title"] ?? "",
      subtitle: json["subtitle"] ?? "",
      time: DateTime.tryParse(json["time"] ?? "") ?? DateTime.now(),
      iconKey: json["iconKey"] ?? "info",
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