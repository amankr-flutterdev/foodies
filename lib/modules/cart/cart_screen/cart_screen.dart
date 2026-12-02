import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../cart_controller/cart_controller.dart';

class CartScreen extends GetView<CartController> {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _header(),

            Expanded(
              child: Obx(() {
                if (controller.cartItems.isEmpty) {
                  return _emptyCart();
                }

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
                  child: Column(
                    children: [
                      _cartItems(),

                      const SizedBox(height: 20),

                      _priceSummary(),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // HEADER
  // =========================================================

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 19,
                color: Color(0xFF222222),
              ),
            ),
          ),

          const SizedBox(width: 13),

          Text(
            'My Cart',
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF202020),
            ),
          ),

          const Spacer(),

          GestureDetector(
            onTap: controller.clearCart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0E9),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Text(
                'Clear All',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFF5A1F),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CART ITEMS
  // =========================================================

  Widget _cartItems() {
    return Column(
      children: List.generate(controller.cartItems.length, (index) {
        final item = controller.cartItems[index];

        return _cartItem(item: item, index: index);
      }),
    );
  }

  Widget _cartItem({required Map<String, dynamic> item, required int index}) {
    return Container(
      width: double.infinity,
      height: 125,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // FOOD IMAGE
          Container(
            height: 103,
            width: 103,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(13),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              item['image'],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.fastfood_rounded,
                  size: 50,
                  color: Colors.grey,
                );
              },
            ),
          ),

          const SizedBox(width: 13),

          // DETAILS
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF202020),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '₹${item['price']}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF333333),
                  ),
                ),

                const SizedBox(height: 9),

                _quantitySelector(index),
              ],
            ),
          ),

          // DELETE
          Align(
            alignment: Alignment.topRight,
            child: GestureDetector(
              onTap: () {
                controller.removeItem(index);
              },
              child: Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E9),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  size: 19,
                  color: Color(0xFFFF5A1F),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // QUANTITY
  // =========================================================

  Widget _quantitySelector(int index) {
    final item = controller.cartItems[index];

    return Container(
      height: 34,
      width: 105,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE3E3E3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: () {
              controller.decreaseQuantity(index);
            },
            child: Container(
              height: 25,
              width: 25,
              decoration: const BoxDecoration(
                color: Color(0xFFEAEAEA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.remove_rounded,
                size: 17,
                color: Color(0xFF555555),
              ),
            ),
          ),

          Text(
            '${item['quantity']}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF222222),
            ),
          ),

          GestureDetector(
            onTap: () {
              controller.increaseQuantity(index);
            },
            child: Container(
              height: 25,
              width: 25,
              decoration: const BoxDecoration(
                color: Color(0xFFEAEAEA),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 17,
                color: Color(0xFF555555),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // PRICE SUMMARY
  // =========================================================

  Widget _priceSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE8E8E8)),
      ),
      child: Column(
        children: [
          // SUBTOTAL
          _priceRow(title: 'Subtotal', value: '₹${controller.subtotal}'),

          const SizedBox(height: 14),

          Container(
            height: 1,
            width: double.infinity,
            color: const Color(0xFFE3E3E3),
          ),

          const SizedBox(height: 14),

          // TOTAL
          _priceRow(
            title: 'Total',
            value: '₹${controller.total}',
            isTotal: true,
          ),

          const SizedBox(height: 17),

          _checkoutButton(),
        ],
      ),
    );
  }

  // =========================================================
  // PRICE ROW
  // =========================================================

  Widget _priceRow({
    required String title,
    required String value,
    bool isTotal = false,
  }) {
    return Row(
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 15 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal ? const Color(0xFF202020) : const Color(0xFF777777),
          ),
        ),

        const Spacer(),

        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: isTotal ? 16 : 13,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: const Color(0xFF202020),
          ),
        ),
      ],
    );
  }

  // =========================================================
  // CHECKOUT BUTTON
  // =========================================================

  Widget _checkoutButton() {
    return GestureDetector(
      onTap: controller.proceedToCheckout,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFFF5A1F),
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: Alignment.center,
        child: Text(
          'Proceed to Checkout',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY CART
  // =========================================================

  Widget _emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 60),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 110,
              width: 110,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 52,
                color: Color(0xFFFF5A1F),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Your Cart is Empty',
              style: GoogleFonts.poppins(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF202020),
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Add some delicious food to your cart',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: const Color(0xFF888888),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
