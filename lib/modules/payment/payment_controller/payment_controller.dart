import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../../core/api/order_api.dart';
import '../../../core/service/app_notification_service.dart';
import '../../cart/cart_controller/cart_controller.dart';
import '../../../routes/app_routes.dart';

class PaymentController extends GetxController {
  final amount = 0.0.obs;
  final isLoading = false.obs;
  final selectedPaymentMethod = 'razorpay'.obs;
  late int dbOrderId;
  late String orderCode;
  late Razorpay _razorpay;
  Map<String, dynamic>? _gatewayOrder;

  @override
  void onInit() {
    super.onInit();
    dbOrderId = 0; orderCode = '';
    final args = Get.arguments;
    if (args is Map) {
      amount.value = double.tryParse('${args['total'] ?? 0}') ?? 0;
      dbOrderId = int.tryParse('${args['dbOrderId'] ?? 0}') ?? 0;
      orderCode = '${args['orderId'] ?? ''}';
    }
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleFailure);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleWallet);
  }

  void selectPaymentMethod(String method) => selectedPaymentMethod.value = method;

  Future<void> payNow() async {
    if (isLoading.value) return;
    if (selectedPaymentMethod.value != 'razorpay') { _error('Cash on Delivery is not enabled in this version. Please select Razorpay Test Mode.'); return; }
    if (amount.value <= 0 || dbOrderId <= 0 || orderCode.isEmpty) {
      _error('Order details are invalid. Please return to checkout.'); return;
    }
    isLoading.value = true;
    try {
      _gatewayOrder = await OrderApi().paymentCreate(dbOrderId);
      final key = '${_gatewayOrder?['keyId'] ?? ''}';
      final gatewayId = '${_gatewayOrder?['razorpayOrderId'] ?? ''}';
      if (key.isEmpty || gatewayId.isEmpty) throw Exception('Razorpay is not configured. Add Test Mode keys to backend/.env.');
      _razorpay.open({
        'key': key,
        'amount': (_gatewayOrder?['amountPaise'] as num?)?.toInt() ?? (amount.value * 100).round(),
        'name': 'Foodies',
        'description': 'Order $orderCode',
        'order_id': gatewayId,
        'prefill': {'email': '${_gatewayOrder?['email'] ?? ''}', 'contact': '${_gatewayOrder?['mobile'] ?? ''}'},
        'theme': {'color': '#FF4B18'},
      });
    } catch (e) {
      _error(e.toString().replaceFirst('Exception: ', ''));
    } finally { isLoading.value = false; }
  }

  Future<void> _handleSuccess(PaymentSuccessResponse response) async {
    isLoading.value = true;
    try {
      final result = await OrderApi().paymentVerify({
        'orderId': dbOrderId,
        'razorpayOrderId': response.orderId ?? _gatewayOrder?['razorpayOrderId'],
        'razorpayPaymentId': response.paymentId,
        'razorpaySignature': response.signature,
      });
      if (result['verified'] != true) throw Exception('Payment could not be verified.');
      await AppNotificationService.show(title: 'Order Confirmed', message: 'Order $orderCode payment successful. Confirmation email will be sent if SMTP is configured.');
      Get.find<CartController>().clearCart();
      Get.offAllNamed(AppRoutes.success, arguments: {'orderId': orderCode, 'amount': amount.value, 'demo': false});
    } catch (e) { _error('Payment received but verification failed: ${e.toString()}'); }
    finally { isLoading.value = false; }
  }

  void _handleFailure(PaymentFailureResponse response) => _error('Payment failed/cancelled: ${response.message ?? 'Please try again.'}');
  void _handleWallet(ExternalWalletResponse response) => Get.snackbar('Payment', 'External wallet selected: ${response.walletName ?? ''}');
  void _error(String message) => Get.snackbar('Payment Error', message, snackPosition: SnackPosition.BOTTOM, margin: const EdgeInsets.all(12));

  @override
  void onClose() { _razorpay.clear(); super.onClose(); }
}
