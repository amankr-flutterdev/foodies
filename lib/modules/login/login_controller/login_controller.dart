import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/auth_api.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/service/fcm_service.dart';
import '../../../core/service/app_notification_service.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final isPasswordVisible = false.obs;
  final isLoading = false.obs;

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  Future<void> login() async {
    if (isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final identifier = emailController.text.trim();
    final password = passwordController.text;
    if (identifier.isEmpty) return _error('Please enter your email or mobile number');
    if (password.isEmpty) return _error('Please enter your password');
    if (identifier.contains('@') && !GetUtils.isEmail(identifier)) {
      return _error('Please enter a valid email address');
    }
    if (!identifier.contains('@') && !RegExp(r'^\d{10}$').hasMatch(identifier)) {
      return _error('Enter a valid email address or 10 digit mobile number');
    }

    isLoading.value = true;
    try {
      final result = await AuthApi().login(identifier, password);
      final token = '${result['token'] ?? ''}';
      final user = Map<String, dynamic>.from(result['user'] as Map? ?? {});
      if (token.isEmpty || user.isEmpty) throw Exception('The server returned an invalid login response.');
      await SessionStorage.save(newToken: token, newUser: user);
      await FcmService.registerCurrentToken();
      await AppNotificationService.show(
        title: 'Login Successful',
        message: 'You have successfully logged in to Foodies.',
      );
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      _error(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  void signUp() => Get.toNamed(AppRoutes.signup);

  Future<void> forgotPassword() async {
    final identifier = emailController.text.trim();
    if (!GetUtils.isEmail(identifier)) {
      _error('Enter your registered email address in the email field first.');
      return;
    }
    try {
      await AuthApi().requestPasswordReset(identifier);
      Get.snackbar('Password Reset', 'If an account exists and email is configured, a reset link will be sent.', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      _error(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _error(String message) => Get.snackbar(
        'Login Failed', message,
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

  @override
  void onClose() {
    // GetX can close a route's controller before Flutter has finished removing
    // the old TextFields from the widget tree. Dispose after this frame so the
    // TextField can detach its listeners safely during route transitions.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      emailController.dispose();
      passwordController.dispose();
      emailFocus.dispose();
      passwordFocus.dispose();
    });
    super.onClose();
  }
}
