import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    final orderId = args is Map ? '${args['orderId'] ?? ''}' : '';
    final rawAmount = args is Map ? args['amount'] : null;
    final amountValue = rawAmount == null ? null : double.tryParse('$rawAmount');
    final amount = amountValue == null ? '' : (amountValue % 1 == 0 ? amountValue.toStringAsFixed(0) : amountValue.toStringAsFixed(2));
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 48,
                  backgroundColor: Color(0xFFE7F7ED),
                  child: Icon(Icons.check_rounded, size: 58, color: Color(0xFF16834A)),
                ),
                const SizedBox(height: 22),
                const Text('Order Confirmed!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                const Text('Your payment was verified by the server.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 22),
                if (orderId.isNotEmpty) Text('Order ID: $orderId', style: const TextStyle(fontWeight: FontWeight.w700)),
                if (amount.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('Paid: ₹$amount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Get.offAllNamed(AppRoutes.orders),
                    child: const Text('View My Orders'),
                  ),
                ),
                TextButton(onPressed: () => Get.offAllNamed(AppRoutes.home), child: const Text('Continue Shopping')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
