import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../login_controller/login_controller.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  static const Color orange = Color(0xFFFF4B18);
  static const Color darkText = Color(0xFF171717);
  static const Color greyText = Color(0xFF718096);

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
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 12),

                              // =================================================
                              // FOODIE LOGO
                              // =================================================
                              const Center(child: _FoodieLogo()),

                              const SizedBox(height: 65),

                              // =================================================
                              // WELCOME BACK
                              // =================================================
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Welcome Back ',
                                      style: GoogleFonts.poppins(
                                        color: darkText,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const TextSpan(
                                      text: '👋',
                                      style: TextStyle(fontSize: 21),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                'Sign in to continue your food journey',
                                style: GoogleFonts.poppins(
                                  color: greyText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),

                              const SizedBox(height: 24),

                              // =================================================
                              // EMAIL / MOBILE
                              // =================================================
                              _LoginTextField(
                                controller: controller.emailController,
                                focusNode: controller.emailFocus,
                                hintText: 'Email or Mobile Number',
                                prefixIcon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                              ),

                              const SizedBox(height: 14),

                              // =================================================
                              // PASSWORD
                              // =================================================
                              Obx(
                                () => _LoginTextField(
                                  controller: controller.passwordController,
                                  focusNode: controller.passwordFocus,
                                  hintText: 'Password',
                                  prefixIcon: Icons.lock_outline_rounded,
                                  obscureText:
                                      !controller.isPasswordVisible.value,
                                  suffixIcon: IconButton(
                                    onPressed:
                                        controller.togglePasswordVisibility,
                                    padding: EdgeInsets.zero,
                                    splashRadius: 24,
                                    icon: Icon(
                                      controller.isPasswordVisible.value
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 23,
                                      color: const Color(0xFF555D67),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 9),

                              // =================================================
                              // FORGOT PASSWORD
                              // =================================================
                              Align(
                                alignment: Alignment.centerRight,
                                child: GestureDetector(
                                  onTap: controller.forgotPassword,
                                  child: Text(
                                    'Forgot Password?',
                                    style: GoogleFonts.poppins(
                                      color: orange,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 21),

                              // =================================================
                              // LOGIN BUTTON
                              // =================================================
                              Obx(
                                () => SizedBox(
                                  width: double.infinity,
                                  height: 54,
                                  child: ElevatedButton(
                                    onPressed: controller.isLoading.value
                                        ? null
                                        : controller.login,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: orange,
                                      disabledBackgroundColor: orange
                                          .withOpacity(.65),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      padding: EdgeInsets.zero,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: controller.isLoading.value
                                        ? const SizedBox(
                                            width: 23,
                                            height: 23,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.5,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Text(
                                            'Login',
                                            style: GoogleFonts.poppins(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // =================================================
                              // SIGN UP
                              // =================================================
                              Center(
                                child: GestureDetector(
                                  onTap: controller.signUp,
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: "Don't have an account? ",
                                          style: GoogleFonts.poppins(
                                            color: greyText,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                        TextSpan(
                                          text: 'Sign Up',
                                          style: GoogleFonts.poppins(
                                            color: orange,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // =================================================
                        // BOTTOM FOOD
                        // =================================================
                        const _BottomFoodSection(),
                      ],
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
// LOGIN TEXT FIELD
// ============================================================================

class _LoginTextField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;

  const _LoginTextField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        style: GoogleFonts.poppins(
          color: const Color(0xFF222222),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        cursorColor: LoginScreen.orange,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(
            color: const Color(0xFF7C8796),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),

          // PREFIX ICON
          prefixIcon: Icon(
            prefixIcon,
            size: 23,
            color: const Color(0xFF526070),
          ),

          prefixIconConstraints: const BoxConstraints(
            minWidth: 56,
            minHeight: 58,
          ),

          // SUFFIX ICON
          suffixIcon: suffixIcon,

          suffixIconConstraints: const BoxConstraints(
            minWidth: 56,
            minHeight: 58,
          ),

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 0,
          ),

          filled: true,
          fillColor: Colors.white,

          // NORMAL BORDER
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE1E5EA), width: 1.2),
          ),

          // FOCUSED BORDER
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: LoginScreen.orange, width: 1.5),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// FOODIE LOGO
// ============================================================================

class _FoodieLogo extends StatelessWidget {
  const _FoodieLogo();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 95,
          height: 82,
          child: Image.asset('assets/images/img.png', fit: BoxFit.contain),
        ),

        const SizedBox(height: 2),

        Text(
          'Foodie',
          style: GoogleFonts.poppins(
            color: LoginScreen.orange,
            fontSize: 58,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            letterSpacing: -2.5,
            height: .9,
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// BOTTOM FOOD
// ============================================================================

class _BottomFoodSection extends StatelessWidget {
  const _BottomFoodSection();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SizedBox(
      width: double.infinity,
      height: 215,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // LEFT STAR
          Positioned(
            left: 9,
            top: 35,
            child: CustomPaint(
              size: const Size(20, 26),
              painter: SmallStarPainter(),
            ),
          ),

          // LEFT ORANGE DOT
          Positioned(
            left: 2,
            top: 93,
            child: Transform.rotate(
              angle: -.45,
              child: Container(
                width: 18,
                height: 7,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB000),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          // FRIES
          Positioned(
            left: -18,
            bottom: -150,
            child: SizedBox(
              width: width * .57,
              height: 225,
              child: Image.asset(
                'assets/images/french.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomLeft,
              ),
            ),
          ),

          // CENTER STAR
          Positioned(
            left: width * .33,
            top: 63,
            child: CustomPaint(
              size: const Size(20, 25),
              painter: SmallStarPainter(),
            ),
          ),

          // ORANGE DOT
          Positioned(
            right: width * .20,
            top: 22,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: LoginScreen.orange,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // RIGHT STAR
          Positioned(
            right: 5,
            top: 14,
            child: CustomPaint(
              size: const Size(21, 27),
              painter: SmallStarPainter(),
            ),
          ),

          // RIGHT TRIANGLE
          Positioned(
            right: 6,
            top: 91,
            child: Transform.rotate(
              angle: .45,
              child: CustomPaint(
                size: const Size(17, 17),
                painter: OrangeTrianglePainter(),
              ),
            ),
          ),

          // BURGER
          Positioned(
            right: -17,
            bottom: -170,
            child: SizedBox(
              width: width * .72,
              height: 225,
              child: Image.asset(
                'assets/images/burger.png',
                fit: BoxFit.contain,
                alignment: Alignment.bottomRight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// STAR
// ============================================================================

class SmallStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFD45A)
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    final path = Path();

    path.moveTo(cx, 0);
    path.lineTo(cx + 3, cy - 3);
    path.lineTo(size.width, cy);
    path.lineTo(cx + 3, cy + 3);
    path.lineTo(cx, size.height);
    path.lineTo(cx - 3, cy + 3);
    path.lineTo(0, cy);
    path.lineTo(cx - 3, cy - 3);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ============================================================================
// ORANGE TRIANGLE
// ============================================================================

class OrangeTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFA900)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
