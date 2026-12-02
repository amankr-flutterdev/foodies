import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionStorage {
  static const _tokenKey = 'foodies_api_token';
  static const _userKey = 'foodies_api_user';
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static String? token;
  static Map<String, dynamic> user = {};

  static Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    token = await _secureStorage.read(key: _tokenKey);
    // Migrate the token from older app versions that stored it in preferences.
    if ((token == null || token!.isEmpty) && preferences.containsKey(_tokenKey)) {
      final legacyToken = preferences.getString(_tokenKey);
      if (legacyToken != null && legacyToken.isNotEmpty) {
        token = legacyToken;
        await _secureStorage.write(key: _tokenKey, value: legacyToken);
      }
      await preferences.remove(_tokenKey);
    }
    // Clear demo-only sessions from older app builds; they are not valid server JWTs.
    if (token != null && token!.startsWith('local-')) {
      await _secureStorage.delete(key: _tokenKey);
      token = null;
      await preferences.remove(_userKey);
    }
    user = {};
    final rawUser = preferences.getString(_userKey);
    if (rawUser != null) {
      try {
        user = Map<String, dynamic>.from(jsonDecode(Uri.decodeComponent(rawUser)));
      } catch (_) {
        user = {};
      }
    }
  }

  static Future<void> save({required String newToken, required Map<String, dynamic> newUser}) async {
    final preferences = await SharedPreferences.getInstance();
    token = newToken;
    user = newUser;
    await _secureStorage.write(key: _tokenKey, value: newToken);
    await preferences.remove(_tokenKey);
    await preferences.setString(_userKey, Uri.encodeComponent(jsonEncode(newUser)));
  }

  static Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    token = null;
    user = {};
    await _secureStorage.delete(key: _tokenKey);
    await preferences.remove(_tokenKey);
    await preferences.remove(_userKey);
  }
}
