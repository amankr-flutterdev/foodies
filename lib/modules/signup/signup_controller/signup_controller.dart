import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/api/auth_api.dart';
import '../../../core/storage/session_storage.dart';
import '../../../core/service/fcm_service.dart';
import '../../../core/service/app_notification_service.dart';
import '../../../routes/app_routes.dart';

class SignupController extends GetxController {
  final fullNameController = TextEditingController(),
      emailController = TextEditingController(),
      mobileController = TextEditingController(),
      passwordController = TextEditingController(),
      confirmPasswordController = TextEditingController();
  final fullNameFocus = FocusNode(),
      emailFocus = FocusNode(),
      mobileFocus = FocusNode(),
      passwordFocus = FocusNode(),
      confirmPasswordFocus = FocusNode();
  final isPasswordVisible = false.obs,
      isConfirmPasswordVisible = false.obs,
      isLoading = false.obs;
  final profileImage = Rxn<File>();
  final ImagePicker _picker = ImagePicker();

  Future<void> pickProfileImage() async {
    try {
      final f = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (f != null) profileImage.value = File(f.path);
    } catch (_) {
      Get.snackbar('Error', 'Unable to select image');
    }
  }

  void togglePasswordVisibility() => isPasswordVisible.toggle();

  void toggleConfirmPasswordVisibility() => isConfirmPasswordVisible.toggle();

  Future<void> createAccount() async {
    if (isLoading.value) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final name = fullNameController.text.trim(),
        email = emailController.text.trim().toLowerCase(),
        mobile = mobileController.text.trim(),
        password = passwordController.text,
        confirm = confirmPasswordController.text;
    if (name.isEmpty) return _error('Please enter your full name');
    if (!GetUtils.isEmail(email))
      return _error('Please enter a valid email address');
    if (!RegExp(r'^\d{10}$').hasMatch(mobile))
      return _error('Please enter a valid 10 digit mobile number');
    if (password.length < 8)
      return _error('Password must be at least 8 characters');
    if (password != confirm) return _error('Passwords do not match');
    isLoading.value = true;
    try {
      final result = await AuthApi().register({
        'name': name,
        'email': email,
        'mobile': mobile,
        'password': password,
      });
      final token = '${result['token'] ?? ''}';
      final user = Map<String, dynamic>.from(result['user'] as Map? ?? {});
      if (token.isEmpty || user.isEmpty) throw Exception('The server returned an invalid signup response.');
      await SessionStorage.save(newToken: token, newUser: user);
      await FcmService.registerCurrentToken();
      await AppNotificationService.show(
        title: 'Signup Successful',
        message: 'Your account has been created successfully.',
      );
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      _error(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _error(String m) => Get.snackbar(
    'Signup Failed',
    m,
    backgroundColor: Colors.red,
    colorText: Colors.white,
    snackPosition: SnackPosition.BOTTOM,
  );

  // Signup is opened from Login. Pop back to the existing Login route rather
  // than destroying/recreating its controller while its TextFields are mounted.
  void login() {
    // Signup is opened from Login; pop to the existing Login route whenever
    // possible, preserving its form state and avoiding controller replacement.
    if (Get.previousRoute == AppRoutes.login) {
      Get.back();
      return;
    }
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    // Dispose form resources only after the outgoing route's TextFields detach.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fullNameController.dispose();
      emailController.dispose();
      mobileController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
      fullNameFocus.dispose();
      emailFocus.dispose();
      mobileFocus.dispose();
      passwordFocus.dispose();
      confirmPasswordFocus.dispose();
    });
    super.onClose();
  }
}
