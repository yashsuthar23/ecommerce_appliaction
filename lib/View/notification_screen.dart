import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/notification_controller.dart';
import '../Model/notification_model.dart';



class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static const Color primary = Color(0xFF1CC7B8);
  static const Color darkBg = Color(0xFF071B2F);
  static const Color secondaryBg = Color(0xFF0F7A72);

  @override
  Widget build(BuildContext context) {
    final notificationController = Get.find<NotificationController>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              darkBg,
              secondaryBg,
              Color(0xFF15746D),
            ],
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
                    color: Colors.white.withOpacity(.05),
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
                    color: Colors.white.withOpacity(.04),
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
                              color: Colors.white.withOpacity(.10),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(.15),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              "Notifications",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        // Bell icon with live unread-count badge
                        Obx(() {
                          final count = notificationController.unreadCount;
                          return Stack(
                            children: [
                              Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(.10),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(.15),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              if (count > 0)
                                Positioned(
                                  right: 6,
                                  top: 6,
                                  child: Container(
                                    height: 10,
                                    width: 10,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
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
                                color: Colors.white.withOpacity(.08),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withOpacity(.08),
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
                                        const Text(
                                          "Recent Updates",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${notifications.length} notifications available",
                                          style: TextStyle(
                                            color: Colors.white
                                                .withOpacity(.70),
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
                                  color:
                                  Colors.white.withOpacity(.6),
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

                                return Container(
                                  margin: const EdgeInsets.only(
                                    bottom: 16,
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white
                                        .withOpacity(.08),
                                    borderRadius:
                                    BorderRadius.circular(24),
                                    border: Border.all(
                                      color: Colors.white
                                          .withOpacity(.08),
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
                                                    style:
                                                    const TextStyle(
                                                      color: Colors
                                                          .white,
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
                                                    color: Colors
                                                        .white
                                                        .withOpacity(
                                                      .60,
                                                    ),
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
                                                color: Colors.white
                                                    .withOpacity(
                                                  .75,
                                                ),
                                                fontSize: 13,
                                                height: 1.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
}