import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../../../core/api/order_api.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/service/app_notification_service.dart';
import '../../cart/cart_controller/cart_controller.dart';

class CheckoutController extends GetxController {
  final fullNameController = TextEditingController();
  final mobileController = TextEditingController();
  final pincodeController = TextEditingController();
  final addressController = TextEditingController();

  final address = ''.obs;
  final subtotal = 0.obs;
  final total = 0.obs;

  final isLoadingLocation = false.obs;
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();

    final arguments = Get.arguments;

    if (arguments is Map) {
      subtotal.value = int.tryParse('${arguments['subtotal'] ?? 0}') ?? 0;

      total.value = int.tryParse('${arguments['total'] ?? 0}') ?? 0;
    }

    fullNameController.text = '${SessionStorage.user['name'] ?? ''}';

    mobileController.text = '${SessionStorage.user['mobile'] ?? ''}';

    address.value = addressController.text;
  }

  void updateAddress(String value) {
    if (value.trim().isEmpty) {
      return;
    }

    address.value = value.trim();
    addressController.text = value.trim();
  }

  void changeAddress() {
    final controller = TextEditingController(text: address.value);

    Get.bottomSheet(
      SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Delivery Address',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: controller,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter your complete address',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    if (controller.text.trim().isEmpty) {
                      return;
                    }

                    updateAddress(controller.text);
                    Get.back();
                  },
                  child: const Text('Save Address'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> getCurrentLocation() async {
    if (isLoadingLocation.value) return;
    isLoadingLocation.value = true;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Please enable location services on your device.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission is permanently denied. Enable it in app settings.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isEmpty) throw Exception('Could not resolve your current address. Please type it manually.');
      final p = placemarks.first;
      final parts = <String?>[p.name, p.subLocality, p.locality, p.subAdministrativeArea, p.administrativeArea, p.postalCode, p.country]
          .where((part) => part != null && part.trim().isNotEmpty)
          .map((part) => part!.trim())
          .toSet()
          .toList();
      if (parts.isEmpty) throw Exception('Could not resolve your current address. Please type it manually.');
      updateAddress(parts.join(', '));
      if (p.postalCode != null && RegExp(r'^\d{6}$').hasMatch(p.postalCode!.trim())) {
        pincodeController.text = p.postalCode!.trim();
      }
      Get.snackbar('Location Added', 'Your current address has been filled in. Please verify it before placing the order.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Location Error', e.toString().replaceFirst('Exception: ', ''), snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoadingLocation.value = false;
    }
  }

  Future<void> proceedToPayment() async {
    if (isSubmitting.value) {
      return;
    }

    final name = fullNameController.text.trim();
    final mobile = mobileController.text.trim();
    final addressText = addressController.text.trim();
    final pin = pincodeController.text.trim();

    // Name validation
    if (name.isEmpty) {
      _error('Please enter your name');
      return;
    }

    // Mobile validation
    if (!RegExp(r'^\d{10}$').hasMatch(mobile)) {
      _error('Please enter a valid 10 digit mobile number');
      return;
    }

    // Address validation
    if (addressText.length < 8) {
      _error('Please enter your complete address');
      return;
    }

    // Pincode validation
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      _error('Please enter a valid 6 digit pincode');
      return;
    }

    final cartController = Get.find<CartController>();

    final items = cartController.cartItems.map((item) {
      return {'foodId': item['foodId'], 'quantity': item['quantity']};
    }).toList();

    // Validate cart items
    if (items.isEmpty) {
      _error('Your cart is empty');
      return;
    }

    if (items.any((item) => item['foodId'] == null)) {
      _error(
        'Cart contains an invalid food item. '
        'Please add it again.',
      );
      return;
    }

    isSubmitting.value = true;

    try {
      final response = await OrderApi().create(
        name: name,
        mobile: mobile,
        address: addressText,
        pincode: pin,
        items: items,
      );

      await AppNotificationService.show(
        title: 'Order Created',
        message: 'Order ${response['orderId']} created. Complete payment to confirm it.',
      );
      Get.toNamed(
        '/payment',
        arguments: {
          'total': response['amount'],
          'dbOrderId': response['dbOrderId'],
          'orderId': response['orderId'],
        },
      );
    } catch (e) {
      _error(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isSubmitting.value = false;
    }
  }

  void _error(String message) {
    Get.snackbar(
      'Checkout Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
    );
  }

  @override
  void onClose() {
    fullNameController.dispose();
    mobileController.dispose();
    pincodeController.dispose();
    addressController.dispose();

    super.onClose();
  }
}
