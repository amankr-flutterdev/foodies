import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  bool isRead;

  AppNotification({required this.id, required this.title, required this.body, required this.time, this.isRead = false});

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'body': body, 'time': time.toIso8601String(), 'isRead': isRead};

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
    id: '${json['id'] ?? DateTime.now().millisecondsSinceEpoch}',
    title: '${json['title'] ?? ''}',
    body: '${json['body'] ?? ''}',
    time: DateTime.tryParse('${json['time']}') ?? DateTime.now(),
    isRead: json['isRead'] == true,
  );
}

class AppNotificationService {
  AppNotificationService._();
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static const String _storageKey = 'app_notifications';
  static const String _channelId = 'foodies_notifications';
  static const String _channelName = 'Foodies Notifications';
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(const AndroidNotificationChannel(_channelId, _channelName, description: 'Foodies app notifications', importance: Importance.high));
    await androidPlugin?.requestNotificationsPermission();
    _initialized = true;
  }

  static Future<void> show({required String title, required String message}) async {
    // Never let notifications block login, signup, payment or order navigation.
    try {
      await _save(title, message);
    } catch (e) {
      debugPrint('Notification storage error: $e');
    }
    try {
      if (!_initialized) await initialize();
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
        title,
        message,
        const NotificationDetails(
          android: AndroidNotificationDetails(_channelId, _channelName, channelDescription: 'Foodies app notifications', importance: Importance.high, priority: Priority.high, playSound: true, enableVibration: true, icon: '@mipmap/ic_launcher'),
        ),
      );
    } catch (e) {
      debugPrint('Outside notification error: $e');
    }
    try {
      Get.snackbar(title, message, snackPosition: SnackPosition.TOP, backgroundColor: Colors.white, colorText: Colors.black, margin: const EdgeInsets.all(12), borderRadius: 14, duration: const Duration(seconds: 3), icon: const Icon(Icons.notifications_active, color: Colors.orange));
    } catch (e) {
      debugPrint('In-app notification error: $e');
    }
  }

  static Future<void> _save(String title, String message) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getAll();
    list.insert(0, AppNotification(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title, body: message, time: DateTime.now()));
    if (list.length > 100) list.removeRange(100, list.length);
    await prefs.setString(_storageKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  static Future<List<AppNotification>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<Map>().map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {}
    return [];
  }

  static Future<void> markAllRead() async {
    final list = await getAll();
    for (final n in list) n.isRead = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(list.map((e) => e.toJson()).toList()));
  }
}

