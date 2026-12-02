import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:foodies/modules/cart/cart_binding/cart_binding.dart';
import 'package:foodies/modules/cart/cart_screen/cart_screen.dart';
import 'package:foodies/modules/checkout/checkout_binding/checkout_binding.dart';
import 'package:foodies/modules/checkout/checkout_screen/checkout_screen.dart';
import 'package:foodies/modules/food_details/food_details_binding/food_details_binding.dart';
import 'package:foodies/modules/food_details/food_details_screen/food_details_screen.dart';
import 'package:foodies/modules/home/home_binding/home_binding.dart';
import 'package:foodies/modules/home/home_screen/home_screen.dart';
import 'package:foodies/modules/login/login_binding/login_binding.dart';
import 'package:foodies/modules/login/login_screen/login_screen.dart';
import 'package:foodies/modules/payment/payment_binding/payment_binding.dart';
import 'package:foodies/modules/payment/payment_screen/payment_screen.dart';
import 'package:foodies/modules/signup/signup_binding/signup_binding.dart';
import 'package:foodies/modules/signup/signup_screen/signup_screen.dart';
import 'package:foodies/modules/splash/splash_binding/splash_binding.dart';
import 'package:foodies/modules/splash/splash_screen/splash_screen.dart';
import 'package:foodies/modules/notification/notification_binding/notification_binding.dart';
import 'package:foodies/modules/notification/notification_screen/notification_screen.dart';
import 'package:foodies/modules/orders/order_binding/order_binding.dart';
import 'package:foodies/modules/orders/order_screen/order_screen.dart';
import 'package:foodies/modules/orders/order_screen/order_detail_screen.dart';
import 'package:foodies/modules/success/success_screen/success_screen.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();
  static final List<GetPage> routes = [
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen(), binding: SplashBinding()),
    GetPage(name: AppRoutes.login, page: () => const LoginScreen(), binding: LoginBinding()),
    GetPage(name: AppRoutes.signup, page: () => const SignupScreen(), binding: SignupBinding()),
    GetPage(name: AppRoutes.home, page: () => const HomeScreen(), binding: HomeBinding()),
    GetPage(name: AppRoutes.details, page: () => const FoodDetailsScreen(), binding: FoodDetailsBinding()),
    GetPage(name: AppRoutes.cart, page: () => const CartScreen(), binding: CartBinding()),
    GetPage(name: AppRoutes.checkout, page: () => const CheckoutScreen(), binding: CheckoutBinding()),
    GetPage(name: AppRoutes.payment, page: () => const PaymentScreen(), binding: PaymentBinding()),
    GetPage(name: AppRoutes.success, page: () => const SuccessScreen()),
    GetPage(name: AppRoutes.notifications, page: () => const NotificationScreen(), binding: NotificationBinding()),
    GetPage(name: AppRoutes.orders, page: () => const OrderScreen(), binding: OrderBinding()),
    GetPage(name: AppRoutes.orderDetail, page: () => const OrderDetailScreen()),
  ];
}
