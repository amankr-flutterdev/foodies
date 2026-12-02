import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../cart/cart_controller/cart_controller.dart';
import '../../../core/api/food_api.dart';
import '../../../core/service/app_notification_service.dart';

class HomeController extends GetxController {
  final selectedIndex = 0.obs;

  final PageController bannerController =
  PageController(initialPage: 1000);

  final currentBanner = 0.obs;
  final isLoadingFoods = false.obs;
  final foodError = ''.obs;

  Timer? bannerTimer;

  final banners = [
    {
      'title': 'Hungry?',
      'subtitle': 'Get your favourite\nfood delivered fast',
      'image': 'assets/images/noodles.png',
    },
    {
      'title': 'Pizza Time!',
      'subtitle': 'Hot & cheesy pizza\njust for you',
      'image': 'assets/images/french.png',
    },
    {
      'title': 'Tasty Bites!',
      'subtitle': 'Fresh & delicious\nfood at your door',
      'image': 'assets/images/pizza.png',
    },
  ];

  final categories = [
    {'name': 'Burger', 'image': 'assets/images/burger.png'},
    {'name': 'Pizza', 'image': 'assets/images/pizza.png'},
    {'name': 'Chicken', 'image': 'assets/images/chiken.png'},
    {'name': 'Drinks', 'image': 'assets/images/drinks.png'},
    {'name': 'Dessert', 'image': 'assets/images/dessert.png'},
    {'name': 'More', 'image': 'assets/images/more.png'},
  ];

  final popularItems = <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    startBannerAutoScroll();
    loadFoods();
  }

Future<void> loadFoods() async {
    if (isLoadingFoods.value) return;
    isLoadingFoods.value = true;
    foodError.value = '';
    try {
      final foods = await FoodApi().list();
      popularItems.assignAll(foods.map((food) => <String, String>{
        'id': food.id.toString(),
        'foodId': food.id.toString(),
        'name': food.name,
        'restaurant': 'Foodies Kitchen',
        'price': '₹${food.price}',
        'rating': food.rating.toStringAsFixed(1),
        'image': food.image.isEmpty ? 'assets/images/burger.png' : food.image,
        'description': food.description,
      }));
    } catch (e) {
      foodError.value = e.toString().replaceFirst('Exception: ', '');
      popularItems.clear();
    } finally {
      isLoadingFoods.value = false;
    }
  }

  void startBannerAutoScroll() {
    bannerTimer?.cancel();

    bannerTimer = Timer.periodic(
      const Duration(seconds: 3),
          (_) {
        if (bannerController.hasClients) {
          bannerController.nextPage(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOut,
          );
        }
      },
    );
  }

  void changeBanner(int index) {
    currentBanner.value = index % banners.length;
  }

  void changeBottomIndex(int index) {
    selectedIndex.value = index;
  }

  void addToCart(Map<String, String> item) {
    Get.find<CartController>().addItem({
      'foodId': item['id'],
      'name': item['name'],
      'price': item['price'],
      'image': item['image'],
    });

    AppNotificationService.show(
      title: 'Added to Cart',
      message: '${item['name']} added to your cart.',
    );

    Get.snackbar(
      'Added to Cart',
      '${item['name']} added to cart',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      margin: const EdgeInsets.all(12),
    );
  }

  void openNotifications() {
    Get.toNamed('/notifications');
  }

  void openLocation() {
    Get.snackbar(
      'Location',
      'Home',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 1),
      margin: const EdgeInsets.all(12),
    );
  }

  void searchFood() {
    selectedIndex.value = 1;
  }

  @override
  void onClose() {
    bannerTimer?.cancel();
    bannerController.dispose();
    super.onClose();
  }
}