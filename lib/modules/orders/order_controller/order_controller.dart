import 'package:get/get.dart';

import '../../../core/api/order_api.dart';
import '../../../core/models/order_model.dart';
import '../../../routes/app_routes.dart';

class OrderController extends GetxController {
  final orders = <OrderModel>[].obs;

  final isLoading = true.obs;

  final error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = '';

    try {
      final result = await OrderApi().list();

      orders.assignAll(result);
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> openDetail(OrderModel order) async {
    await Get.toNamed(AppRoutes.orderDetail, arguments: {'orderId': order.orderId});
  }
}
