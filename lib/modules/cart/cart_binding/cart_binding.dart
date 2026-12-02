import 'package:get/get.dart';

import '../cart_controller/cart_controller.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<CartController>())
      Get.put<CartController>(CartController(), permanent: true);
  }
}
