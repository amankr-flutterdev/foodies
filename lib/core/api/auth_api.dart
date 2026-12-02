import 'api_client.dart';

class AuthApi {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final result = await _client.request('POST', '/auth/register', body: data);
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> login(String identifier, String password) async {
    final result = await _client.request('POST', '/auth/login', body: {
      'identifier': identifier,
      'password': password,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<void> requestPasswordReset(String email) async {
    await _client.request('POST', '/auth/forgot-password', body: {'email': email});
  }

  Future<void> resetPassword({required String email, required String token, required String password}) async {
    await _client.request('POST', '/auth/reset-password', body: {
      'email': email,
      'token': token,
      'password': password,
    });
  }
}
