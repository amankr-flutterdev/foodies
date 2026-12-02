import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:foodies/routes/app_pages.dart';
import 'package:foodies/routes/app_routes.dart';

import 'modules/cart/cart_controller/cart_controller.dart';
import 'core/service/app_notification_service.dart';
import 'core/storage/session_storage.dart';
import 'core/api/order_api.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackground(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase configuration is supplied by the platform project.
  }
}

Future<void> _registerToken(String token) async {
  if (SessionStorage.token == null || SessionStorage.token!.isEmpty) return;
  try {
    await OrderApi().updateFcm(token);
  } catch (e) {
    debugPrint('FCM token registration failed: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStorage.load();
  Get.put<CartController>(CartController(), permanent: true);
  await AppNotificationService.initialize();
  // Firebase Messaging requires FirebaseOptions on Web. This project currently
  // has native Firebase configuration only, so skip Firebase initialization in
  // Edge/Chrome instead of triggering FirebaseOptions == null assertions.
  if (!kIsWeb) {
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackground);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token != null) await _registerToken(token);
      messaging.onTokenRefresh.listen(_registerToken);
      FirebaseMessaging.onMessage.listen((message) {
        final notification = message.notification;
        if (notification != null) {
          AppNotificationService.show(
            title: notification.title ?? 'Foodies',
            message: notification.body ?? '',
          );
        }
      });
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        Get.toNamed(AppRoutes.orders);
      });
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.toNamed(AppRoutes.orders);
        });
      }
    } catch (e) {
      debugPrint('Firebase not configured for this platform: $e');
    }
  } else {
    debugPrint('Firebase Messaging skipped on Web: add web FirebaseOptions to enable it.');
  }
  runApp(const FoodieApp());
}

class FoodieApp extends StatelessWidget {
  const FoodieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: Get.find<CartController>().provider,
      child: GetMaterialApp(
        title: 'Foodies',
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.splash,
        getPages: AppPages.routes,
        theme: ThemeData(useMaterial3: true, fontFamily: 'Poppins'),
      ),
    );
  }
}
