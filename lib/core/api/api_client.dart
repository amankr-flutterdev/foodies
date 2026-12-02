import 'dart:convert';
import 'package:http/http.dart' as http;
import '../storage/session_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiClient {
  // Physical Android phone: use the development computer's Wi-Fi IPv4.
  // Override this value for your current network with --dart-define=API_BASE_URL=...
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://192.168.29.33:3000');

  Future<dynamic> request(String method, String path,
      {Map<String, dynamic>? body, bool auth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = SessionStorage.token;
      if (token == null || token.isEmpty) {
        throw ApiException('Please log in to continue.');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    final normalizedBase = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.parse('$normalizedBase$path');
    late http.Response response;
    try {
      if (method == 'GET') {
        response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 20));
      } else if (method == 'POST') {
        response = await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 20));
      } else {
        throw ApiException('Unsupported HTTP method: $method');
      }
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Unable to connect to $normalizedBase. Check that the backend is running and the configured address is reachable from this device.');
    }
    dynamic data;
    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = <String, dynamic>{};
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        data is Map && data['message'] != null ? data['message'].toString() : 'Request failed (${response.statusCode})',
        response.statusCode,
      );
    }
    return data;
  }
}
