import '../models/order_model.dart';
import 'api_client.dart';

class OrderApi {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> create({required String name, required String mobile, required String address, required String pincode, required List<Map<String, dynamic>> items}) async {
    final response = await _client.request('POST', '/orders', auth: true, body: {
      'name': name,
      'mobile': mobile,
      'address': address,
      'pincode': pincode,
      'items': items,
    });
    return Map<String, dynamic>.from(response as Map);
  }

  Future<Map<String, dynamic>> paymentCreate(int orderId) async => Map<String, dynamic>.from(await _client.request('POST', '/payment/create', body: {'orderId': orderId}, auth: true) as Map);

  Future<Map<String, dynamic>> paymentVerify(Map<String, dynamic> data) async => Map<String, dynamic>.from(await _client.request('POST', '/payment/verify', body: data, auth: true) as Map);

  Future<List<OrderModel>> list() async {
    final response = await _client.request('GET', '/orders', auth: true);
    final rows = response is List ? response : (response is Map ? (response['orders'] as List? ?? []) : []);
    return rows.map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<Map<String, dynamic>> detail(String id) async => Map<String, dynamic>.from(await _client.request('GET', '/orders/${Uri.encodeComponent(id)}', auth: true) as Map);

  Future<void> updateFcm(String token) async {
    await _client.request('POST', '/users/fcm-token', body: {'token': token}, auth: true);
  }
}
