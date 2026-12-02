import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:foodies/core/providers/cart_provider.dart';

class CartController extends GetxController {
  late final CartProvider provider;
  final cartItems = <Map<String,dynamic>>[].obs;
  VoidCallback? _listener;
  @override void onInit(){super.onInit();provider=CartProvider();_listener=()=>cartItems.assignAll(provider.items);provider.addListener(_listener!);cartItems.assignAll(provider.items);}
  int get subtotal=>provider.subtotal; int get total=>provider.total;
  void addItem(Map<String,dynamic> item,{int quantity=1})=>provider.add(item,quantity:quantity);
  void increaseQuantity(int index)=>provider.increase(index); void decreaseQuantity(int index)=>provider.decrease(index); void removeItem(int index)=>provider.remove(index); void clearCart()=>provider.clear();
  void proceedToCheckout(){if(provider.items.isEmpty){Get.snackbar('Cart Empty','Add items before checkout');return;}Get.toNamed('/checkout',arguments:{'subtotal':provider.subtotal,'total':provider.total});}
  @override void onClose(){if(_listener!=null)provider.removeListener(_listener!);provider.dispose();super.onClose();}
}
