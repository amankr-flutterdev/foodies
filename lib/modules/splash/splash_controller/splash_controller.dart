import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/storage/session_storage.dart';
import '../../../routes/app_routes.dart';

class SplashController extends GetxController {
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFFFF4D00),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    _timer = Timer(const Duration(seconds: 2), () {
      Get.offNamed(
        SessionStorage.token != null ? AppRoutes.home : AppRoutes.login,
      );
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
