import '../models/food_model.dart';
import 'api_client.dart';

class FoodApi {
  final ApiClient _client = ApiClient();
  Future<List<FoodModel>> list() async {
    final result = await _client.request('GET', '/foods');
    final rows = result is List ? result : (result is Map ? (result['foods'] as List? ?? []) : []);
    return rows.map((e) => FoodModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }
}
