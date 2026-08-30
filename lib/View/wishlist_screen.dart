import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/wishlist_controller.dart';
import '../Model/wishlist_model.dart';
import 'product_details_screen.dart';

import '../Controller/app_colors.dart';
import '../Controller/theme_controller.dart';
/// Small immutable bundle of the colors that change between light/dark mode.
/// Computed fresh on every build() instead of being stored as mutable
/// fields on a StatelessWidget (which is unsafe: a single widget instance
/// can be reused across rebuilds/hot reloads, so mutable instance fields
/// on a StatelessWidget lead to stale or inconsistent theme state).
class _WishlistTheme {
  final bool isDark;
  final Color scaffoldBg;
  final Color onBg;
  final Color onBgMuted;
  final Color cardBg;
  final Color cardBorder;
  final List<Color> bgGradient;

  const _WishlistTheme({
    required this.isDark,
    required this.scaffoldBg,
    required this.onBg,
    required this.onBgMuted,
    required this.cardBg,
    required this.cardBorder,
    required this.bgGradient,
  });

  factory _WishlistTheme.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDark) {
      return const _WishlistTheme(
        isDark: true,
        scaffoldBg: WishlistScreen.darkBg,
        onBg: Colors.white,
        onBgMuted: Colors.white70,
        cardBg: Color(0x1AFFFFFF),
        // white @ 10%
        cardBorder: Color(0x14FFFFFF),
        // white @ 8%
        bgGradient: [Color(0xFF071B2D), Color(0xFF0B3D3B), Color(0xFF15756B)],
      );
    }

    return const _WishlistTheme(
      isDark: false,
      scaffoldBg: Color(0xFFEFFBF9),
      onBg: Color(0xFF0B2530),
      onBgMuted: Color(0xFF4B6B70),
      cardBg: Colors.white,
      cardBorder: Color(0xFFD8EDEA),
      bgGradient: [Color(0xFFEFFBF9), Color(0xFFE3F5F2), Color(0xFFD7EFEA)],
    );
  }
}

class WishlistScreen extends StatelessWidget {
  WishlistScreen({super.key});

  final WishlistController controller = Get.find<WishlistController>();

  static Color get primary => ThemeController.to.accentColor.value;
  static const Color darkBg = Color(0xFF071B2D);

  @override
  Widget build(BuildContext context) {
    final theme = _WishlistTheme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBg,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.bgGradient,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(theme),

              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return Center(
                      child: CircularProgressIndicator(color: primary),
                    );
                  }

                  if (controller.wishlist.isEmpty) {
                    return _buildEmptyState(theme);
                  }

                  return RefreshIndicator(
                    color: primary,
                    onRefresh: controller.refreshWishlist,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                      itemCount: controller.wishlist.length,
                      itemBuilder: (context, index) {
                        return _wishlistCard(controller.wishlist[index], theme);
                      },
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(_WishlistTheme theme) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: theme.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.cardBorder),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: theme.onBg,
                size: 18,
              ),
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Text(
              'my_wishlist'.tr,
              style: TextStyle(
                color: theme.onBg,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Obx(
            () => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${controller.wishlist.length} ${'items_count'.tr}",
                style: TextStyle(
                  color: primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _wishlistCard(WishlistItem item, _WishlistTheme theme) {
    return GestureDetector(
      onTap: () {
        Get.to(() => ProductDetailsScreen(productId: item.id));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: theme.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.2),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  item.photo,
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) {
                    return Container(
                      width: 110,
                      height: 110,
                      color: theme.cardBg,
                      child: Icon(
                        Icons.image_not_supported,
                        color: theme.onBgMuted,
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(width: 15),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: theme.onBg,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "\$${item.discountPrice.toStringAsFixed(0)}",
                    style: TextStyle(
                      color: primary,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: item.stock > 0
                          ? Colors.green.withOpacity(0.15)
                          : Colors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.stock > 0
                          ? "${'in_stock_count'.tr} (${item.stock})"
                          : 'out_of_stock'.tr,
                      style: TextStyle(
                        color: item.stock > 0
                            ? Colors.greenAccent
                            : Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Get.to(() => ProductDetailsScreen(productId: item.id));
                      },
                      child: Text(
                        'view_product'.tr,
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(_WishlistTheme theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: theme.cardBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border,
                color: primary,
                size: 70,
              ),
            ),

            const SizedBox(height: 25),

            Text(
              'wishlist_empty'.tr,
              style: TextStyle(
                color: theme.onBg,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              'wishlist_empty_desc'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.onBgMuted, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
