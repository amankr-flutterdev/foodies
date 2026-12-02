import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../food_details_controller/food_details_controller.dart';

class FoodDetailsScreen extends GetView<FoodDetailsController> {
  const FoodDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 105),
              child: Column(
                children: [
                  _foodImage(),
                  _detailsSection(),
                ],
              ),
            ),

            _topButtons(),
            _bottomButton(),
          ],
        ),
      ),
    );
  }

  // ================= FOOD IMAGE =================

  Widget _foodImage() {
    return SizedBox(
      height: 350,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(
            child: controller.foodImage.startsWith('http')
                ? Image.network(controller.foodImage, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.fastfood_rounded, size: 100, color: Colors.grey)))
                : Image.asset(controller.foodImage, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.fastfood_rounded, size: 100, color: Colors.grey))),
          ),

          // Bottom curved white section
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 45,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TOP BUTTONS =================

  Widget _topButtons() {
    return Positioned(
      top: 16,
      left: 18,
      right: 18,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _circleButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Get.back(),
          ),
          Row(
            children: [
              _circleButton(
                icon: Icons.share_outlined,
                onTap: controller.shareFood,
              ),
              const SizedBox(width: 12),
              _circleButton(
                icon: Icons.favorite_border_rounded,
                onTap: controller.toggleFavorite,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        width: 46,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 21,
          color: const Color(0xFF222222),
        ),
      ),
    );
  }

  // ================= DETAILS =================

  Widget _detailsSection() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  controller.foodName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF202020),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Text(
                controller.price,
                style: GoogleFonts.poppins(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF202020),
                ),
              ),
            ],
          ),

          const SizedBox(height: 7),

          // Rating
          Row(
            children: [
              const Icon(
                Icons.star_rounded,
                size: 21,
                color: Color(0xFFFFA800),
              ),

              const SizedBox(width: 5),

              Text(
                controller.rating,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFFF8A00),
                ),
              ),

              const SizedBox(width: 5),

              Text(
                '(1.2k+)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: const Color(0xFF999999),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),

          const SizedBox(height: 5),

          // Restaurant
          Text(
            controller.restaurant,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF888888),
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 20),

          // Description title
          Text(
            'Description',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF202020),
            ),
          ),

          const SizedBox(height: 7),

          // Description
          Text(
            controller.description,
            style: GoogleFonts.poppins(
              fontSize: 13,
              height: 1.55,
              color: const Color(0xFF666666),
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 22),

          // Quantity title
          Text(
            'Quantity',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF202020),
            ),
          ),

          const SizedBox(height: 9),

          _quantitySelector(),
        ],
      ),
    );
  }

  // ================= QUANTITY =================

  Widget _quantitySelector() {
    return Container(
      height: 52,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: const Color(0xFFE3E3E3),
          width: 1,
        ),
      ),
      child: Obx(
            () => Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _quantityButton(
              icon: Icons.remove_rounded,
              onTap: controller.decreaseQuantity,
            ),

            const SizedBox(width: 32),

            SizedBox(
              width: 30,
              child: Text(
                '${controller.quantity.value}',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF222222),
                ),
              ),
            ),

            const SizedBox(width: 32),

            _quantityButton(
              icon: Icons.add_rounded,
              onTap: controller.increaseQuantity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 31,
        width: 31,
        decoration: const BoxDecoration(
          color: Color(0xFFF0F0F0),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 19,
          color: const Color(0xFF666666),
        ),
      ),
    );
  }

  // ================= BOTTOM BUTTON =================

  Widget _bottomButton() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.09),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: controller.addToCart,
          child: Container(
            height: 52,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5A1F),
              borderRadius: BorderRadius.circular(13),
            ),
            alignment: Alignment.center,
            child: Text(
              'Add to Cart',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}