import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../cart/cart_controller/cart_controller.dart';
import '../../../core/service/app_notification_service.dart';

class FoodDetailsController extends GetxController {
  final quantity = 1.obs;

  late String foodName;
  late String restaurant;
  late String price;
  late String rating;
  late String foodImage;
  late String description;
  late String foodId;

  @override
  void onInit() {
    super.onInit();

    final Map<String, dynamic> item = Map<String, dynamic>.from(
      Get.arguments ?? {},
    );

    foodName = item['name']?.toString() ?? 'Food';
    foodId = item['foodId']?.toString() ?? item['id']?.toString() ?? '';
    restaurant = item['restaurant']?.toString() ?? '';
    price = item['price']?.toString() ?? '₹0';
    rating = item['rating']?.toString() ?? '0.0';
    foodImage = item['image']?.toString() ?? 'assets/images/burger.png';

    description =
        item['description']?.toString() ??
        'Delicious food prepared with fresh ingredients and special sauce.';
  }

  void increaseQuantity() {
    quantity.value++;
  }

  void decreaseQuantity() {
    if (quantity.value > 1) {
      quantity.value--;
    }
  }

  void addToCart() {
    Get.find<CartController>().addItem({'foodId': foodId, 'name': foodName, 'price': price, 'image': foodImage}, quantity: quantity.value);
    AppNotificationService.show(title: 'Added to Cart', message: '$foodName x${quantity.value} added to cart.');
    Get.snackbar(
      'Added to Cart',
      '$foodName x${quantity.value} added to cart',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 1),
    );
  }

  void shareFood() {
    Get.snackbar(
      'Share',
      'Share $foodName',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 1),
    );
  }

  void toggleFavorite() {
    Get.snackbar(
      'Favorite',
      '$foodName added to favorites',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 1),
    );
  }
}
