import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../order_controller/order_controller.dart';

class OrderScreen extends GetView<OrderController> {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Orders',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        // Loading
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        // Error
        if (controller.error.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(controller.error.value, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      controller.load();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        // Empty
        if (controller.orders.isEmpty) {
          return const Center(child: Text('No orders yet'));
        }

        // Orders
        return RefreshIndicator(
          onRefresh: () => controller.load(),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: controller.orders.length,
            separatorBuilder: (_, __) {
              return const SizedBox(height: 10);
            },
            itemBuilder: (context, index) {
              final order = controller.orders[index];

              return Card(
                child: ListTile(
                  onTap: () {
                    controller.openDetail(order);
                  },
                  title: Text(
                    '#${order.orderId}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Payment: ${order.paymentStatus}\n'
                    'Status: ${order.orderStatus}\n'
                    'Date: ${order.createdAt ?? '-'}',
                  ),
                  trailing: Text(
                    '₹${order.amount}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
