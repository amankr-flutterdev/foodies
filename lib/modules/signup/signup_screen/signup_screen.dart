import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../signup_controller/signup_controller.dart';

class SignupScreen extends GetView<SignupController> {
  const SignupScreen({super.key});

  static const Color orange = Color(0xFFFF4B18);
  static const Color darkText = Color(0xFF171717);
  static const Color greyText = Color(0xFF718096);
  static const Color borderColor = Color(0xFFE1E5EA);
  static const Color iconColor = Color(0xFF526070);

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: GestureDetector(
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ===================================================
                          // BACK BUTTON
                          // ===================================================

                          const SizedBox(height: 5),

                          SizedBox(
                            width: 46,
                            height: 46,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(23),
                              onTap: () => Get.back(),
                              child: const Align(
                                alignment: Alignment.centerLeft,
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 22,
                                  color: Color(0xFF252525),
                                ),
                              ),
                            ),
                          ),

                          // ===================================================
                          // TITLE
                          // ===================================================
                          const SizedBox(height: 3),

                          Text(
                            'Create Account',
                            style: GoogleFonts.poppins(
                              color: darkText,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              height: 1.15,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'Join us and enjoy great food',
                            style: GoogleFonts.poppins(
                              color: greyText,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          // ===================================================
                          // PROFILE IMAGE
                          // ===================================================
                          const SizedBox(height: 19),

                          Center(
                            child: Obx(
                              () => GestureDetector(
                                onTap: controller.pickProfileImage,
                                child: _ProfileImage(
                                  image: controller.profileImage.value,
                                ),
                              ),
                            ),
                          ),

                          // ===================================================
                          // FORM
                          // ===================================================
                          const SizedBox(height: 22),

                          // FULL NAME
                          _SignupField(
                            controller: controller.fullNameController,
                            focusNode: controller.fullNameFocus,
                            hintText: 'Full Name',
                            icon: Icons.person_outline_rounded,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) {
                              controller.emailFocus.requestFocus();
                            },
                          ),

                          const SizedBox(height: 12),

                          // EMAIL
                          _SignupField(
                            controller: controller.emailController,
                            focusNode: controller.emailFocus,
                            hintText: 'Email Address',
                            icon: Icons.mail_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) {
                              controller.mobileFocus.requestFocus();
                            },
                          ),

                          const SizedBox(height: 12),

                          // MOBILE
                          _SignupField(
                            controller: controller.mobileController,
                            focusNode: controller.mobileFocus,
                            hintText: 'Mobile Number',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onSubmitted: (_) {
                              controller.passwordFocus.requestFocus();
                            },
                          ),

                          const SizedBox(height: 12),

                          // PASSWORD
                          Obx(
                            () => _SignupField(
                              controller: controller.passwordController,
                              focusNode: controller.passwordFocus,
                              hintText: 'Password',
                              icon: Icons.lock_outline_rounded,
                              obscureText: !controller.isPasswordVisible.value,
                              textInputAction: TextInputAction.next,
                              suffixIcon: IconButton(
                                onPressed: controller.togglePasswordVisibility,
                                padding: EdgeInsets.zero,
                                splashRadius: 22,
                                icon: Icon(
                                  controller.isPasswordVisible.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 22,
                                  color: iconColor,
                                ),
                              ),
                              onSubmitted: (_) {
                                controller.confirmPasswordFocus.requestFocus();
                              },
                            ),
                          ),

                          const SizedBox(height: 12),

                          // CONFIRM PASSWORD
                          Obx(
                            () => _SignupField(
                              controller: controller.confirmPasswordController,
                              focusNode: controller.confirmPasswordFocus,
                              hintText: 'Confirm Password',
                              icon: Icons.lock_outline_rounded,
                              obscureText:
                                  !controller.isConfirmPasswordVisible.value,
                              textInputAction: TextInputAction.done,
                              suffixIcon: IconButton(
                                onPressed:
                                    controller.toggleConfirmPasswordVisibility,
                                padding: EdgeInsets.zero,
                                splashRadius: 22,
                                icon: Icon(
                                  controller.isConfirmPasswordVisible.value
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 22,
                                  color: iconColor,
                                ),
                              ),
                              onSubmitted: (_) {
                                controller.createAccount();
                              },
                            ),
                          ),

                          // ===================================================
                          // CREATE ACCOUNT BUTTON
                          // ===================================================
                          const SizedBox(height: 20),

                          Obx(
                            () => SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : controller.createAccount,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: orange,
                                  disabledBackgroundColor: orange.withOpacity(
                                    .65,
                                  ),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: controller.isLoading.value
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.3,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        'Create Account',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),

                          // ===================================================
                          // LOGIN
                          // ===================================================
                          const SizedBox(height: 22),

                          Center(
                            child: GestureDetector(
                              onTap: controller.login,
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Already have an account? ',
                                      style: GoogleFonts.poppins(
                                        color: greyText,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Login',
                                      style: GoogleFonts.poppins(
                                        color: orange,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 28),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PROFILE IMAGE
// ============================================================================

class _ProfileImage extends StatelessWidget {
  final File? image;

  const _ProfileImage({required this.image});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF0F4F8),
              border: Border.all(color: const Color(0xFFE4EAF0), width: 1.3),
              image: image != null
                  ? DecorationImage(image: FileImage(image!), fit: BoxFit.cover)
                  : null,
            ),
            child: image == null
                ? const Icon(Icons.person, size: 60, color: Color(0xFFA9B6C4))
                : null,
          ),

          // CAMERA BUTTON
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 33,
              height: 33,
              decoration: BoxDecoration(
                color: const Color(0xFF162333),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SIGNUP FIELD
// ============================================================================

class _SignupField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final IconData icon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onSubmitted;

  const _SignupField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.icon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        inputFormatters: inputFormatters,
        onSubmitted: onSubmitted,
        style: GoogleFonts.poppins(
          color: const Color(0xFF222222),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        cursorColor: SignupScreen.orange,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(
            color: const Color(0xFF7C8796),
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),

          prefixIcon: Icon(icon, size: 22, color: SignupScreen.iconColor),

          prefixIconConstraints: const BoxConstraints(
            minWidth: 54,
            minHeight: 56,
          ),

          suffixIcon: suffixIcon,

          suffixIconConstraints: const BoxConstraints(
            minWidth: 54,
            minHeight: 56,
          ),

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 0,
          ),

          filled: true,
          fillColor: Colors.white,

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: SignupScreen.borderColor,
              width: 1.1,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: SignupScreen.orange,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
