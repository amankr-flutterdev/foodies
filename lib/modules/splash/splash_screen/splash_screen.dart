import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../splash_controller/splash_controller.dart';

class SplashScreen extends GetWidget<SplashController> {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFFFF4300),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF851B), Color(0xFFFF5B00), Color(0xFFFF3300)],
            ),
          ),
          child: SafeArea(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // ============================================================
                // CHEF HAT
                // ============================================================

                Positioned(
                  top: size.height * 0.075,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 82,
                      height: 72,
                      child: CustomPaint(painter: ChefHatPainter()),
                    ),
                  ),
                ),

                // ============================================================
                // FOODIE TEXT
                // ============================================================
                Positioned(
                  top: size.height * 0.235,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Yellow shadow
                        Transform.translate(
                          offset: const Offset(2, 3),
                          child: Text(
                            'Foodie',
                            style: TextStyle(
                              fontSize: size.width * 0.155,
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              letterSpacing: -4,
                              height: 0.9,
                              color: const Color(0xFFFFB52B),
                            ),
                          ),
                        ),

                        // Main white text
                        Text(
                          'Foodie',
                          style: TextStyle(
                            fontSize: size.width * 0.155,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: -4,
                            height: 0.9,
                            color: Colors.white,
                          ),
                        ),

                        // Left yellow strokes
                        Positioned(
                          left: -38,
                          top: 42,
                          child: CustomPaint(
                            size: const Size(32, 45),
                            painter: FoodieStrokePainter(flip: false),
                          ),
                        ),

                        // Right yellow strokes
                        Positioned(
                          right: -38,
                          top: 42,
                          child: CustomPaint(
                            size: const Size(32, 45),
                            painter: FoodieStrokePainter(flip: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ============================================================
                // SUBTITLE
                // ============================================================
                Positioned(
                  top: size.height * 0.335,
                  left: 0,
                  right: 0,
                  child: const Center(
                    child: Text(
                      'Delicious food, delivered fast',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.15,
                      ),
                    ),
                  ),
                ),

                // ============================================================
                // LEFT BASIL
                // ============================================================
                Positioned(
                  left: -20,
                  top: size.height * 0.505,
                  child: Transform.rotate(
                    angle: -0.35,
                    child: const Icon(
                      Icons.eco,
                      color: Color(0xFF278A32),
                      size: 58,
                    ),
                  ),
                ),

                // ============================================================
                // RIGHT TOMATO / GARNISH
                // ============================================================
                Positioned(
                  right: 20,
                  top: size.height * 0.505,
                  child: CustomPaint(
                    size: const Size(32, 32),
                    painter: TomatoPainter(),
                  ),
                ),

                // ============================================================
                // STAR
                // ============================================================
                Positioned(
                  right: size.width * 0.19,
                  top: size.height * 0.585,
                  child: Transform.rotate(
                    angle: -0.15,
                    child: const Icon(
                      Icons.star,
                      color: Color(0xFFFFD05A),
                      size: 38,
                    ),
                  ),
                ),

                // ============================================================
                // FOOD IMAGE
                // ============================================================
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: size.height * 0.025,
                  child: Center(
                    child: Image.asset(
                      'assets/images/foodie_splash.png',
                      width: size.width * 0.91,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // ============================================================
                // BOTTOM LEFT TOMATO
                // ============================================================
                Positioned(
                  left: size.width * 0.08,
                  bottom: size.height * 0.045,
                  child: CustomPaint(
                    size: const Size(45, 35),
                    painter: SmallTomatoPainter(),
                  ),
                ),

                // ============================================================
                // BOTTOM RIGHT LEAF
                // ============================================================
                Positioned(
                  right: size.width * 0.07,
                  bottom: size.height * 0.045,
                  child: Transform.rotate(
                    angle: -0.35,
                    child: const Icon(
                      Icons.eco,
                      size: 45,
                      color: Color(0xFF278A32),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// CHEF HAT
// ============================================================================

class ChefHatPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    path.moveTo(21, 39);

    path.cubicTo(12, 39, 7, 34, 9, 27);

    path.cubicTo(11, 20, 17, 17, 24, 19);

    path.cubicTo(23, 10, 30, 5, 40, 5);

    path.cubicTo(50, 5, 58, 11, 59, 20);

    path.cubicTo(67, 18, 74, 22, 76, 29);

    path.cubicTo(79, 36, 73, 41, 64, 41);

    path.lineTo(21, 41);

    canvas.drawPath(path, paint);

    // Hat band
    final band = Path();

    band.moveTo(20, 39);
    band.lineTo(20, 51);

    band.cubicTo(20, 59, 65, 59, 65, 51);

    band.lineTo(65, 39);

    canvas.drawPath(band, paint);

    // Bottom curve
    canvas.drawArc(
      const Rect.fromLTWH(20, 44, 45, 15),
      0,
      math.pi,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ============================================================================
// FOODIE SIDE STROKES
// ============================================================================

class FoodieStrokePainter extends CustomPainter {
  final bool flip;

  FoodieStrokePainter({required this.flip});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFC13A)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    if (flip) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    canvas.drawLine(const Offset(7, 8), const Offset(27, 18), paint);

    canvas.drawLine(const Offset(3, 27), const Offset(25, 24), paint);

    canvas.drawLine(const Offset(8, 39), const Offset(27, 34), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ============================================================================
// TOMATO
// ============================================================================

class TomatoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFA900)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(16, 16), 14, paint);

    final inner = Paint()
      ..color = const Color(0xFFFFD05A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(const Offset(16, 16), 8, inner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

// ============================================================================
// SMALL TOMATO
// ============================================================================

class SmallTomatoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()
      ..color = const Color(0xFFE93624)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(18, 18), 14, red);

    final yellow = Paint()
      ..color = const Color(0xFFFFC44D)
      ..strokeWidth = 1.5;

    canvas.drawCircle(const Offset(18, 18), 5, yellow);

    final green = Paint()
      ..color = const Color(0xFF328D32)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(18, 5), const Offset(24, 2), green);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
