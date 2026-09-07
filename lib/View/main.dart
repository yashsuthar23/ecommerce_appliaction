import 'package:emart/Controller/notification_controller.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../firebase_options.dart';
import '../Controller/local_order_wallet_store.dart';

import '../Controller/address_controller.dart';
import 'splash_screen.dart';
import '../Controller/cart_controller.dart';
import '../Controller/order_controller.dart';
import '../Controller/profile_controller.dart';
import '../Controller/wishlist_controller.dart';
import '../Controller/theme_controller.dart';
import '../Controller/language_controller.dart';
import '../Controller/app_translations.dart';

// Used by CategoryScreen (and any other screen that needs to know when it
// becomes visible again after a pushed screen is popped, e.g. to refresh
// Recently Viewed) — see RouteAware/didPopNext in category_screen.dart.
final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Needed for the Firestore-backed referral system (referral_remote_store.dart)
  // to work — both sides of a referral get credited via Firestore.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // So Order Details/PDF/OrderScreen's existing wallet-vs-paid display
  // (order.walletAmount) can be overridden with the real, local
  // wallet-at-checkout amount — see local_order_wallet_store.dart.
  await LocalOrderWalletStore.preload();

  // Register controllers
  Get.put(CartController(), permanent: true);
  Get.put(ProfileController(), permanent: true);
  Get.put(WishlistController(), permanent: true);
  Get.put(OrderController(), permanent: true);
  Get.put(AddressController(), permanent: true);
  Get.put(ThemeController(), permanent: true);
  Get.put(NotificationController(), permanent: true);
  Get.put(LanguageController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorObservers: [routeObserver],

        themeMode: ThemeController.to.themeMode.value,

        theme: ThemeController.to.lightTheme,

        darkTheme: ThemeController.to.darkTheme,

        translations: AppTranslations(),
        locale: LanguageController.to.locale.value,
        fallbackLocale: LanguageController.defaultLocale,

        home: const SplashScreen(),
      ),
    );
  }
}