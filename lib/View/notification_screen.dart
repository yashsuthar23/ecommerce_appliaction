import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/notification_controller.dart';
import '../Model/notification_model.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
class NotificationScreen extends StatelessWidget {
  // FIX: kept as a plain, const-constructible StatelessWidget. The
  // previous version added mutable instance fields (_isDark, _onBg, ...)
  // that got reassigned inside build() — that breaks the "stateless"
  // contract (and forced dropping `const`). Theme colors are now computed
  // as local variables inside build() instead, which is the correct
  // pattern and keeps the const constructor.
  const NotificationScreen({super.key});

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF071B2F);
  static const Color secondaryBg = Color(0xFF0F7A72);

  void _confirmClearAll(
      BuildContext context, NotificationController controller, Color cardBg, Color onBg, Color onBgMuted) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Clear all notifications?",
            style: TextStyle(color: onBg, fontWeight: FontWeight.bold),
          ),
          content: Text(
            "This will remove all notifications. This action cannot be undone.",
            style: TextStyle(color: onBgMuted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text("Cancel", style: TextStyle(color: onBgMuted)),
            ),
            TextButton(
              onPressed: () {
                controller.clearAll();
                Navigator.pop(ctx);
              },
              child: const Text("Clear All", style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final notificationController = Get.find<NotificationController>();

    // FIX: theme colors computed locally instead of mutating widget fields.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color onBg = isDark ? Colors.white : const Color(0xFF0B2530);
    final Color onBgMuted =
    isDark ? Colors.white.withOpacity(.75) : const Color(0xFF4B6B70);
    final Color onBgFaint =
    isDark ? Colors.white60 : const Color(0xFF6B8A8E);
    final Color cardBg = isDark ? const Color(0xFF0F2A3D) : Colors.white;
    final Color cardBorder =
    isDark ? Colors.white.withOpacity(.08) : const Color(0xFFD8EDEA);
    final Color fieldBg =
    isDark ? Colors.white.withOpacity(.10) : const Color(0xFFF1FAF8);
    final List<Color> bgGradient = isDark
        ? const [darkBg, secondaryBg, Color(0xFF15746D)]
        : const [Color(0xFFEFFBF9), Color(0xFFE3F5F2), Color(0xFFD7EFEA)];

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          // FIX: now actually uses the computed theme gradient instead of
          // ignoring it and hardcoding the dark colors.
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgGradient,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// Background Circles
              Positioned(
                top: -120,
                right: -80,
                child: Container(
                  height: 250,
                  width: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onBg.withOpacity(.05),
                  ),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -70,
                child: Container(
                  height: 220,
                  width: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: onBg.withOpacity(.04),
                  ),
                ),
              ),

              Column(
                children: [
                  /// AppBar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: fieldBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: onBg.withOpacity(.15),
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_back_ios_new,
                              color: onBg,
                              size: 18,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              "Notifications",
                              style: TextStyle(
                                color: onBg,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        // FIX: restored "Clear All" (dropped in the
                        // previous version in favor of an unrelated unread
                        // bell badge referencing a controller property that
                        // isn't used anywhere else) — only enabled when
                        // there's something to clear.
                        Obx(() {
                          final hasItems =
                              notificationController.notifications.isNotEmpty;
                          return GestureDetector(
                            onTap: hasItems
                                ? () => _confirmClearAll(context,
                                notificationController, cardBg, onBg, onBgMuted)
                                : null,
                            child: Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: fieldBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: onBg.withOpacity(.15),
                                ),
                              ),
                              child: Icon(
                                Icons.delete_sweep_outlined,
                                color: hasItems
                                    ? onBg
                                    : onBg.withOpacity(.3),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),

                  /// List, live-updating from NotificationController
                  Expanded(
                    child: Obx(() {
                      final notifications =
                          notificationController.notifications;

                      return Column(
                        children: [
                          /// Header Banner
                          Padding(
                            padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: cardBorder,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: cardBorder,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 65,
                                    width: 65,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF1CC7B8),
                                          Color(0xFF13A89B),
                                        ],
                                      ),
                                      borderRadius:
                                      BorderRadius.circular(18),
                                    ),
                                    // FIX: fixed white — this icon always
                                    // sits on the solid teal gradient
                                    // circle, so it must not follow the
                                    // theme text color (which turns dark
                                    // navy in light mode and loses
                                    // contrast against the teal fill).
                                    child: const Icon(
                                      Icons.notifications_active_outlined,
                                      color: Colors.white,
                                      size: 34,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Recent Updates",
                                          style: TextStyle(
                                            color: onBg,
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${notifications.length} notifications available",
                                          style: TextStyle(
                                            color: onBgMuted,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Expanded(
                            child: notifications.isEmpty
                                ? Center(
                              child: Text(
                                "No notifications yet",
                                style: TextStyle(
                                  color: onBgFaint,
                                  fontSize: 15,
                                ),
                              ),
                            )
                                : ListView.builder(
                              physics:
                              const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: notifications.length,
                              itemBuilder: (context, index) {
                                final NotificationModel item =
                                notifications[index];

                                // FIX: restored swipe-to-dismiss (dropped
                                // in the previous version). Keyed by
                                // identity (title + exact timestamp +
                                // hashCode) so Dismissible tracks each
                                // card correctly across rebuilds.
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
                                    notificationController
                                        .removeNotification(item);
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(
                                      bottom: 16,
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: cardBorder,
                                      borderRadius:
                                      BorderRadius.circular(24),
                                      border: Border.all(
                                        color: cardBorder,
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          height: 60,
                                          width: 60,
                                          decoration: BoxDecoration(
                                            gradient:
                                            const LinearGradient(
                                              colors: [
                                                Color(0xFF1CC7B8),
                                                Color(0xFF13A89B),
                                              ],
                                            ),
                                            borderRadius:
                                            BorderRadius.circular(
                                              18,
                                            ),
                                          ),
                                          // FIX: fixed white — same solid
                                          // teal circle contrast issue as
                                          // the header banner icon above.
                                          child: Icon(
                                            item.icon,
                                            color: Colors.white,
                                            size: 30,
                                          ),
                                        ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment
                                                    .spaceBetween,
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.title,
                                                      maxLines: 1,
                                                      overflow:
                                                      TextOverflow
                                                          .ellipsis,
                                                      // FIX: follow theme
                                                      // instead of fixed
                                                      // white — this text
                                                      // sits on the card
                                                      // background, which
                                                      // is now light in
                                                      // light mode.
                                                      style:
                                                      TextStyle(
                                                        color: onBg,
                                                        fontSize: 16,
                                                        fontWeight:
                                                        FontWeight
                                                            .bold,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    width: 8,
                                                  ),
                                                  Text(
                                                    item.timeAgo,
                                                    style: TextStyle(
                                                      color: onBgFaint,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(
                                                height: 6,
                                              ),
                                              Text(
                                                item.subtitle,
                                                style: TextStyle(
                                                  color: onBgMuted,
                                                  fontSize: 13,
                                                  height: 1.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // FIX: restored the explicit
                                        // delete button (dropped in the
                                        // previous version) for users who
                                        // don't discover swipe.
                                        GestureDetector(
                                          onTap: () => notificationController
                                              .removeNotification(item),
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                              left: 8,
                                            ),
                                            child: Icon(
                                              Icons.close_rounded,
                                              color: onBg.withOpacity(.45),
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Red "delete" background revealed while swiping a card.
  Widget _dismissBackground({required Alignment alignment}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      alignment: alignment,
      decoration: BoxDecoration(
        color: Colors.redAccent.withOpacity(.85),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Icon(Icons.delete_outline, color: Colors.white),
    );
  }
}