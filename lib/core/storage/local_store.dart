import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'session_storage.dart';

/// Offline demo storage. Accounts and orders stay on this device only.
class LocalStore {
  static const _usersKey = 'foodies_local_users_v1';
  static const _ordersKey = 'foodies_local_orders_v1';

  static Future<List<Map<String, dynamic>>> _readList(String key) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) { return []; }
  }
  static Future<void> _writeList(String key, List<Map<String, dynamic>> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(list));
  }

  static Future<void> register(Map<String, dynamic> data) async {
    final users = await _readList(_usersKey);
    final email = '${data['email']}'.trim().toLowerCase();
    final mobile = '${data['mobile']}'.trim();
    if (users.any((u) => '${u['email']}'.toLowerCase() == email || '${u['mobile']}' == mobile)) {
      throw Exception('An account with this email or mobile number already exists. Please log in.');
    }
    users.add({'name': '${data['name']}', 'email': email, 'mobile': mobile, 'password': '${data['password']}'});
    await _writeList(_usersKey, users);
  }

  static Future<void> login(String identifier, String password) async {
    final users = await _readList(_usersKey);
    final id = identifier.trim().toLowerCase();
    final found = users.where((u) => ('${u['email']}'.toLowerCase() == id || '${u['mobile']}' == id) && '${u['password']}' == password);
    if (found.isEmpty) throw Exception('Account not found or password is incorrect. Please sign up first.');
    await _loginUser(found.first);
  }

  static Future<void> _loginUser(Map<String, dynamic> user) async {
    await SessionStorage.save(newToken: 'local-${DateTime.now().microsecondsSinceEpoch}', newUser: {
      'name': user['name'], 'email': user['email'], 'mobile': user['mobile'],
    });
  }

  static Future<Map<String, dynamic>> createOrder({required String name, required String mobile, required String address, required String pincode, required List<Map<String, dynamic>> items}) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    final detailed = <Map<String, dynamic>>[];
    double total = 0;
    for (final item in items) {
      final idText = '${item['foodId']}';
      final foodId = int.tryParse(idText) ?? 0;
      final quantity = int.tryParse('${item['quantity']}') ?? 1;
      final food = _foods.firstWhere((f) => f['id'] == foodId, orElse: () => _foods.first);
      final price = (food['price'] as num).toDouble();
      total += price * quantity;
      detailed.add({'foodId': foodId, 'name': food['name'], 'price': price, 'quantity': quantity});
    }
    if (detailed.isEmpty) throw Exception('Your cart is empty.');
    final order = {'orderId': 'FD${id.toString().substring(id.toString().length - 8)}', 'dbOrderId': id, 'amount': total, 'paymentStatus': 'PENDING', 'orderStatus': 'PENDING', 'createdAt': DateTime.now().toIso8601String(), 'name': name, 'mobile': mobile, 'address': address, 'pincode': pincode, 'items': detailed};
    final orders = await _readList(_ordersKey);
    orders.insert(0, order);
    await _writeList(_ordersKey, orders);
    return {'orderId': order['orderId'], 'dbOrderId': id, 'amount': total};
  }

  static Future<void> markPaid(int id) async {
    final orders = await _readList(_ordersKey);
    final index = orders.indexWhere((o) => '${o['dbOrderId']}' == '$id');
    if (index < 0) throw Exception('Order not found.');
    orders[index]['paymentStatus'] = 'PAID (DEMO)';
    orders[index]['orderStatus'] = 'CONFIRMED (DEMO)';
    await _writeList(_ordersKey, orders);
  }
  static Future<List<Map<String, dynamic>>> orders() => _readList(_ordersKey);

  static final List<Map<String, dynamic>> _foods = [
    {'id': 1, 'name': 'Paneer Burger', 'price': 149, 'image_url': 'assets/images/burger.png', 'description': 'Paneer patty burger with fresh vegetables and sauce.', 'rating': 4.7},
    {'id': 2, 'name': 'Veg Pizza', 'price': 249, 'image_url': 'assets/images/pizza.png', 'description': 'Hot cheesy vegetarian pizza with fresh toppings.', 'rating': 4.8},
    {'id': 3, 'name': 'Paneer Roll', 'price': 129, 'image_url': 'assets/images/sandwich.png', 'description': 'Soft roll filled with spicy paneer and vegetables.', 'rating': 4.6},
    {'id': 4, 'name': 'Veg Thali', 'price': 199, 'image_url': 'assets/images/foodie_splash.png', 'description': 'Complete vegetarian thali with wholesome dishes.', 'rating': 4.7},
  ];
  static List<Map<String, dynamic>> foods() => _foods.map((e) => Map<String, dynamic>.from(e)).toList();
}
