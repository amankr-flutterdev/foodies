import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../payment_controller/payment_controller.dart';

class PaymentScreen extends GetView<PaymentController> {
  const PaymentScreen({super.key});

  static const orange = Color(0xFFFF5A1F);
  static const dark = Color(0xFF182033);
  static const grey = Color(0xFF7B8497);
  static const border = Color(0xFFE5EAF1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _appBar(),

                    const SizedBox(height: 22),

                    _orderSummary(),

                    const SizedBox(height: 26),

                    Text(
                      'Select Payment Method',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 12),

                    _razorpayOption(),

                    const SizedBox(height: 12),

                    _codOption(),

                    const SizedBox(height: 17),

                    _securePayment(),

                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ),

            _bottomPayButton(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // APP BAR
  // ============================================================

  Widget _appBar() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Get.back(),
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 19,
              color: dark,
            ),
          ),
        ),

        const SizedBox(width: 13),

        Text(
          'Payment',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: dark,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ORDER SUMMARY
  // ============================================================

  Widget _orderSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(17, 16, 17, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE4E9F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Order Summary',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: dark,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(height: 1, color: const Color(0xFFE1E6ED)),

          const SizedBox(height: 13),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF4D5668),
                ),
              ),

              Obx(
                () => Text(
                  '₹${controller.amount.value % 1 == 0 ? controller.amount.value.toStringAsFixed(0) : controller.amount.value.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: dark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // RAZORPAY
  // ============================================================

  Widget _razorpayOption() {
    return Obx(() {
      final selected = controller.selectedPaymentMethod.value == 'razorpay';

      return GestureDetector(
        onTap: () {
          controller.selectPaymentMethod('razorpay');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF8F5) : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? orange : border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F6FA),
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: Padding(
                    padding: const EdgeInsets.all(9),
                    child: Image.asset(
                      'assets/images/bhim.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Razorpay Test Mode',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Secure checkout using Razorpay test credentials',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: grey,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Razorpay',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1565C0),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              _radio(selected),
            ],
          ),
        ),
      );
    });
  }

  // ============================================================
  // CASH ON DELIVERY
  // ============================================================

  Widget _codOption() {
    return Obx(() {
      final selected = controller.selectedPaymentMethod.value == 'cod';

      return GestureDetector(
        onTap: () {
          controller.selectPaymentMethod('cod');
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFF8F5) : Colors.white,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected ? orange : border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F7FA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  color: Color(0xFF687386),
                  size: 26,
                ),
              ),

              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cash on Delivery',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: dark,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      'Pay at your doorstep',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: grey,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              _radio(selected),
            ],
          ),
        ),
      );
    });
  }

  // ============================================================
  // RADIO
  // ============================================================

  Widget _radio(bool selected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 22,
      width: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? orange : const Color(0xFFB8BEC7),
          width: 1.7,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                height: 11,
                width: 11,
                decoration: const BoxDecoration(
                  color: orange,
                  shape: BoxShape.circle,
                ),
              ),
            )
          : null,
    );
  }

  // ============================================================
  // SECURE PAYMENT
  // ============================================================

  Widget _securePayment() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFE),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE1EAF5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shield_rounded,
              color: Color(0xFF17233D),
              size: 23,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your payment is secure',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: dark,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'We use Razorpay’s secure payment gateway '
                  'for safe transactions.',
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    height: 1.4,
                    color: grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BOTTOM PAY BUTTON
  // ============================================================

  Widget _bottomPayButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
      color: Colors.white,
      child: Obx(() {
        final isCod = controller.selectedPaymentMethod.value == 'cod';

        return GestureDetector(
          onTap: controller.isLoading.value ? null : controller.payNow,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 54,
            width: double.infinity,
            decoration: BoxDecoration(
              color: orange,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: controller.isLoading.value
                ? const SizedBox(
                    height: 23,
                    width: 23,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    isCod ? 'Place Order' : 'Pay Now',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
          ),
        );
      }),
    );
  }
}
