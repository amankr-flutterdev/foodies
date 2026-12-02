import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/api/order_api.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<Map<String, dynamic>> _future;
  late String _orderId;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    _orderId = args is Map ? '${args['orderId'] ?? ''}' : '';
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() {
    if (_orderId.isEmpty) return Future.error(Exception('Order ID is missing.'));
    return OrderApi().detail(_orderId);
  }

  void _retry() => setState(() => _future = _load());

  String _money(dynamic value) {
    final amount = double.tryParse('$value') ?? 0;
    return amount % 1 == 0 ? amount.toStringAsFixed(0) : amount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text('${snapshot.error ?? 'Order details unavailable'}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(onPressed: _retry, child: const Text('Retry')),
                ]),
              ),
            );
          }

          final order = snapshot.data!;
          final items = order['items'] is List ? List<dynamic>.from(order['items'] as List) : <dynamic>[];
          return RefreshIndicator(
            onRefresh: () async => _retry(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('#${order['orderId'] ?? _orderId}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    _line('Order total', '₹${_money(order['amount'])}'),
                    _line('Payment status', '${order['paymentStatus'] ?? '-'}'),
                    _line('Order status', '${order['orderStatus'] ?? '-'}'),
                    _line('Order date', '${order['createdAt'] ?? '-'}'),
                  ]),
                )),
                const SizedBox(height: 12),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Delivery details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    Text('${order['name'] ?? '-'}'),
                    Text('${order['mobile'] ?? '-'}'),
                    const SizedBox(height: 4),
                    Text('${order['address'] ?? '-'}'),
                    Text('Pincode: ${order['pincode'] ?? '-'}'),
                  ]),
                )),
                const SizedBox(height: 12),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Items', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    if (items.isEmpty) const Text('No item details found.'),
                    ...items.map((item) {
                      final row = Map<String, dynamic>.from(item as Map);
                      final quantity = int.tryParse('${row['quantity'] ?? 0}') ?? 0;
                      final price = double.tryParse('${row['price'] ?? 0}') ?? 0;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${row['name'] ?? 'Food'}'),
                        subtitle: Text('$quantity × ₹${_money(price)}'),
                        trailing: Text('₹${_money(quantity * price)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      );
                    }),
                  ]),
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.black54))),
          const SizedBox(width: 12),
          Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
