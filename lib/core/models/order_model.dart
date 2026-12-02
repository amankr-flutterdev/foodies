class OrderModel {
  final String orderId;
  final num amount;
  final String paymentStatus;
  final String orderStatus;
  final String? createdAt;

  OrderModel({
    required this.orderId,
    required this.amount,
    required this.paymentStatus,
    required this.orderStatus,
    this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    orderId: '${j['orderId']}',
    amount: j['amount'] is num
        ? j['amount']
        : num.tryParse('${j['amount']}') ?? 0,
    paymentStatus: '${j['paymentStatus']}',
    orderStatus: '${j['orderStatus']}',
    createdAt: j['createdAt']?.toString(),
  );
}
