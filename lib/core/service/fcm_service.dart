import 'package:firebase_messaging/firebase_messaging.dart';
import '../api/order_api.dart';
class FcmService { static Future<void> registerCurrentToken() async { try { final token=await FirebaseMessaging.instance.getToken(); if(token!=null) await OrderApi().updateFcm(token); } catch (_) {} } }
