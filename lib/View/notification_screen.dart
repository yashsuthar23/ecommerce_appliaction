import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/notification_controller.dart';
import '../Model/notification_model.dart';
import '../Controller/theme_controller.dart';
import '../Controller/order_controller.dart';
import 'order_details_screen.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static Color get primary => ThemeController.to.accentColor.value;

  static const Color darkBgTop = Color(0xff071B34);
  static const Color darkBgMid = Color(0xff0B4F4A);
  static const Color darkBgBottom = Color(0xff169B8F);

  static const Color infoStripColor = Color(0x14000000);

  // ------------------------------------------------------------
  // CLEAR ALL CONFIRMATION
  // ------------------------------------------------------------

  void _confirmClearAll(
      BuildContext context,
      NotificationController controller,
      Color cardBg,
      Color onBg,
      Color onBgMuted,
      ) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'clear_all_notifications_q'.tr,
            style: TextStyle(
              color: onBg,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'clear_notifications_warning'.tr,
            style: TextStyle(color: onBgMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'cancel'.tr,
                style: TextStyle(color: onBgMuted),
              ),
            ),
            TextButton(
              onPressed: () {
                controller.clearAll();
                Navigator.pop(ctx);
              },
              child: const Text(
                'Clear All',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------
  // NOTIFICATION TYPE
  // ------------------------------------------------------------

  String _typeLabel(String iconKey) {
    switch (iconKey) {
      case "order_confirmed":
      case "order_cancelled":
        return "ORDER";

      case "payment":
        return "PAYMENT";

      case "shipped":
        return "SHIPPING";

      case "offer":
        return "OFFER";

      case "wallet":
        return "WALLET";

      default:
        return "GENERAL";
    }
  }

  // ------------------------------------------------------------
  // CLEAN SUBTITLE
  //
  // Your order #7 has been cancelled.
  //             ↓
  // Your order has been cancelled.
  // ------------------------------------------------------------

  String _cleanSubtitle(String subtitle) {
    return subtitle.replaceFirst(
      RegExp(
        r'\s*#\d+',
        caseSensitive: false,
      ),
      '',
    );
  }

  // ------------------------------------------------------------
  // GROUP BY DATE
  // ------------------------------------------------------------

  Map<String, List<NotificationModel>> _groupByDate(
      List<NotificationModel> items,
      ) {
    final Map<String, List<NotificationModel>> grouped = {};

    final now = DateTime.now();

    bool sameDay(DateTime a, DateTime b) {
      return a.year == b.year &&
          a.month == b.month &&
          a.day == b.day;
    }

    for (final item in items) {
      final String label;

      if (sameDay(item.time, now)) {
        label = 'today'.tr;
      } else if (
      sameDay(
        item.time,
        now.subtract(const Duration(days: 1)),
      )) {
        label = 'yesterday'.tr;
      } else if (now.difference(item.time).inDays < 7) {
        label = 'this_week'.tr;
      } else {
        label = 'earlier'.tr;
      }

      grouped.putIfAbsent(label, () => []).add(item);
    }

    return grouped;
  }

  // ------------------------------------------------------------
  // OPEN ORDER DETAILS
  // ------------------------------------------------------------

  void _openOrderDetails(
      BuildContext context,
      int displayOrderNumber,
      ) {
    if (!Get.isRegistered<OrderController>()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Order details aren't available right now.",
          ),
        ),
      );
      return;
    }

    final orderController = Get.find<OrderController>();

    final sorted = List.of(orderController.myOrderList)
      ..sort((a, b) {
        final aDate = a.createdAt ?? DateTime(2000);
        final bDate = b.createdAt ?? DateTime(2000);

        return aDate.compareTo(bDate);
      });

    final index = displayOrderNumber - 1;

    if (index < 0 || index >= sorted.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't find that order."),
        ),
      );
      return;
    }

    Get.to(
          () => OrderDetailScreen(
        order: sorted[index],
        displayOrderNumber: displayOrderNumber,
      ),
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final notificationController =
    Get.find<NotificationController>();

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final Color onBg = isDark
        ? Colors.white
        : const Color(0xFF0B2530);

    final Color onBgMuted = isDark
        ? Colors.white70
        : const Color(0xFF4B6B70);

    final Color onBgFaint = isDark
        ? Colors.white60
        : const Color(0xFF6B8A8E);

    final Color onBgFainter = isDark
        ? Colors.white38
        : const Color(0xFF8FA8AB);

    // Notification card background
    final Color cardBg = isDark
        ? Colors.white.withOpacity(.07)
        : Colors.white;

    final Color cardBorder = isDark
        ? Colors.white.withOpacity(.12)
        : const Color(0xFFD8EDEA);

    // IMPORTANT:
    // Popup is NOT transparent anymore.
    final Color popupBg = isDark
        ? const Color(0xFF163B3C)
        : Colors.white;

    final List<Color> bgGradient = isDark
        ? const [
      darkBgTop,
      darkBgMid,
      darkBgBottom,
    ]
        : const [
      Color(0xFFEFFBF9),
      Color(0xFFE3F5F2),
      Color(0xFFD7EFEA),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        iconTheme: IconThemeData(
          color: onBg,
        ),

        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: onBg,
            size: 18,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: Text(
          'notifications'.tr,
          style: TextStyle(
            color: onBg,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),

        actions: [
          Obx(() {
            final hasItems =
                notificationController.notifications.isNotEmpty;

            final hasUnread =
                notificationController.unreadCount > 0;

            return PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: onBg,
              ),

              // FIXED POPUP BACKGROUND
              color: popupBg,

              elevation: 10,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),

              onSelected: (value) {
                if (value == 'mark_all_read') {
                  notificationController.markAllAsRead();
                }

                if (value == 'clear_all') {
                  _confirmClearAll(
                    context,
                    notificationController,
                    popupBg,
                    onBg,
                    onBgMuted,
                  );
                }
              },

              itemBuilder: (ctx) => [
                PopupMenuItem<String>(
                  value: 'mark_all_read',
                  enabled: hasUnread,
                  child: Text(
                    'mark_all_read'.tr,
                    style: TextStyle(
                      color: hasUnread
                          ? onBg
                          : onBg.withOpacity(.45),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                PopupMenuItem<String>(
                  value: 'clear_all',
                  enabled: hasItems,
                  child: Text(
                    'Clear All',
                    style: TextStyle(
                      color: hasItems
                          ? Colors.redAccent
                          : Colors.redAccent.withOpacity(.4),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          }),

          const SizedBox(width: 6),
        ],
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: SafeArea(
          child: Obx(() {
            final notifications =
                notificationController.notifications;

            // ==================================================
            // EMPTY
            // ==================================================

            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 90,
                      width: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark
                            ? Colors.white.withOpacity(.06)
                            : const Color(0xFFF1FAF8),
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        size: 40,
                        color: onBgFainter,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Text(
                      'no_notifications_yet'.tr,
                      style: TextStyle(
                        color: onBgFaint,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              );
            }

            // ==================================================
            // GROUP
            // ==================================================

            final grouped =
            _groupByDate(notifications);

            int cardIndex = 0;

            return ListView(
              physics: const BouncingScrollPhysics(),

              padding: const EdgeInsets.fromLTRB(
                14,
                8,
                14,
                20,
              ),

              children: [
                for (final entry in grouped.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      4,
                      16,
                      4,
                      8,
                    ),
                    child: Text(
                      entry.key.toUpperCase(),
                      style: TextStyle(
                        color: onBgFainter,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .6,
                      ),
                    ),
                  ),

                  for (final item in entry.value)
                    _FadeSlideIn(
                      index: cardIndex++,

                      child: _NotificationCard(
                        item: item,

                        onBg: onBg,
                        onBgMuted: onBgMuted,
                        onBgFaint: onBgFaint,
                        onBgFainter: onBgFainter,

                        cardBg: cardBg,
                        cardBorder: cardBorder,

                        popupBg: popupBg,

                        accent: primary,

                        typeLabel:
                        _typeLabel(item.iconKey),

                        subtitle:
                        _cleanSubtitle(item.subtitle),

                        onTap: () {
                          notificationController
                              .markAsRead(item);

                          if (
                          (item.iconKey ==
                              "order_confirmed" ||
                              item.iconKey ==
                                  "order_cancelled") &&
                              item.orderNumber != null) {
                            _openOrderDetails(
                              context,
                              item.orderNumber!,
                            );
                          }
                        },

                        onDismiss: () {
                          notificationController
                              .removeNotification(item);
                        },

                        onMarkRead: () {
                          notificationController
                              .markAsRead(item);
                        },

                        onMarkUnread: () {
                          notificationController
                              .markAsUnread(item);
                        },
                      ),
                    ),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }
}

// ============================================================================
// NOTIFICATION CARD
// ============================================================================

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.onBg,
    required this.onBgMuted,
    required this.onBgFaint,
    required this.onBgFainter,
    required this.cardBg,
    required this.cardBorder,
    required this.popupBg,
    required this.accent,
    required this.typeLabel,
    required this.subtitle,
    required this.onTap,
    required this.onDismiss,
    required this.onMarkRead,
    required this.onMarkUnread,
  });

  final NotificationModel item;

  final Color onBg;
  final Color onBgMuted;
  final Color onBgFaint;
  final Color onBgFainter;

  final Color cardBg;
  final Color cardBorder;

  final Color popupBg;

  final Color accent;

  final String typeLabel;
  final String subtitle;

  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final VoidCallback onMarkRead;
  final VoidCallback onMarkUnread;

  // ------------------------------------------------------------
  // INFO CELL
  // ------------------------------------------------------------

  Widget _infoCell(
      String label,
      String value, {
        bool alignEnd = false,
      }) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: onBgFainter,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: .5,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          value,
          style: TextStyle(
            color: onBg,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(
        '${item.title}_${item.time.microsecondsSinceEpoch}_${item.hashCode}',
      ),

      direction: DismissDirection.horizontal,

      background: _dismissBackground(
        alignment: Alignment.centerLeft,
      ),

      secondaryBackground: _dismissBackground(
        alignment: Alignment.centerRight,
      ),

      onDismissed: (_) {
        onDismiss();
      },

      child: Container(
        width: double.infinity,

        margin: const EdgeInsets.only(
          bottom: 14,
        ),

        decoration: BoxDecoration(
          color: cardBg,

          borderRadius: BorderRadius.circular(18),

          border: Border.all(
            color: cardBorder,
          ),

          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.12),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,

            children: [
              // ==================================================
              // INFO STRIP
              // ==================================================

              InkWell(
                onTap: onTap,

                child: Container(
                  color:
                  NotificationScreen.infoStripColor,

                  padding: const EdgeInsets.fromLTRB(
                    14,
                    12,
                    4,
                    12,
                  ),

                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      // Unread dot
                      if (!item.isRead)
                        Padding(
                          padding:
                          const EdgeInsets.only(
                            top: 3,
                            right: 7,
                          ),
                          child: Container(
                            height: 7,
                            width: 7,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),

                      // TYPE + TITLE
                      Expanded(
                        child: _infoCell(
                          typeLabel,
                          item.title,
                        ),
                      ),

                      // ORDER NUMBER
                      if (item.orderNumber != null) ...[
                        const SizedBox(width: 8),

                        _infoCell(
                          "ORDER",
                          "${item.orderNumber}",
                        ),
                      ],

                      const SizedBox(width: 8),

                      // TIME
                      _infoCell(
                        "TIME",
                        item.timeAgo,
                        alignEnd: true,
                      ),

                      // ==================================================
                      // CARD POPUP
                      // ==================================================

                      PopupMenuButton<String>(
                        padding: EdgeInsets.zero,

                        icon: Icon(
                          Icons.more_vert,
                          color: onBgFainter,
                          size: 18,
                        ),

                        // IMPORTANT:
                        // Solid popup instead of transparent cardBg
                        color: popupBg,

                        elevation: 10,

                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),

                        onSelected: (value) {
                          if (value == 'mark_read') {
                            onMarkRead();
                          }

                          if (value == 'mark_unread') {
                            onMarkUnread();
                          }

                          if (value == 'delete') {
                            onDismiss();
                          }
                        },

                        itemBuilder: (ctx) {
                          return [
                            PopupMenuItem<String>(
                              value: item.isRead
                                  ? 'mark_unread'
                                  : 'mark_read',

                              child: Text(
                                item.isRead
                                    ? 'mark_as_unread'.tr
                                    : 'mark_as_read'.tr,

                                style: TextStyle(
                                  color: onBg,
                                  fontWeight:
                                  FontWeight.w500,
                                ),
                              ),
                            ),

                            PopupMenuItem<String>(
                              value: 'delete',

                              child: const Text(
                                'Delete',
                                style: TextStyle(
                                  color:
                                  Colors.redAccent,
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                            ),
                          ];
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // ==================================================
              // DIVIDER
              // ==================================================

              Divider(
                color: cardBorder,
                height: 1,
              ),

              // ==================================================
              // BODY
              // ==================================================

              InkWell(
                onTap: onTap,

                child: Padding(
                  padding:
                  const EdgeInsets.fromLTRB(
                    16,
                    12,
                    16,
                    14,
                  ),

                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      // ICON
                      Container(
                        height: 44,
                        width: 44,

                        decoration: BoxDecoration(
                          color: item.iconColor
                              .withOpacity(.15),

                          borderRadius:
                          BorderRadius.circular(12),
                        ),

                        child: Icon(
                          item.icon,
                          color: item.iconColor,
                          size: 22,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // SUBTITLE
                      Expanded(
                        child: Text(
                          subtitle,

                          style: TextStyle(
                            color: onBgMuted,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // DISMISS BACKGROUND
  // ------------------------------------------------------------

  Widget _dismissBackground({
    required Alignment alignment,
  }) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),

      padding: const EdgeInsets.symmetric(
        horizontal: 22,
      ),

      alignment: alignment,

      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(.85),

        borderRadius: BorderRadius.circular(18),
      ),

      child: const Icon(
        Icons.delete_outline,
        color: Colors.white,
      ),
    );
  }
}

// ============================================================================
// FADE + SLIDE ANIMATION
// ============================================================================

class _FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;

  const _FadeSlideIn({
    required this.child,
    required this.index,
  });

  @override
  State<_FadeSlideIn> createState() =>
      _FadeSlideInState();
}

class _FadeSlideInState
    extends State<_FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 420,
      ),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, .06),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    final delayMs =
    (widget.index * 55).clamp(0, 400);

    Future.delayed(
      Duration(milliseconds: delayMs),
          () {
        if (mounted) {
          _controller.forward();
        }
      },
    );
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

      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}