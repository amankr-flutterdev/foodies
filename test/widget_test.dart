import 'package:flutter_test/flutter_test.dart';
import 'package:foodies/core/providers/cart_provider.dart';

void main() {
  late CartProvider cart;

  setUp(() => cart = CartProvider());
  tearDown(() => cart.dispose());

  test('adds food, merges same item and calculates subtotal', () {
    cart.add({'foodId': '1', 'name': 'Paneer Burger', 'price': '₹149'});
    cart.add({'foodId': '1', 'name': 'Paneer Burger', 'price': '₹149'});

    expect(cart.items, hasLength(1));
    expect(cart.items.first['quantity'], 2);
    expect(cart.subtotal, 298);
    expect(cart.total, 298);
  });

  test('quantity changes and remove keep cart state consistent', () {
    cart.add({'foodId': '2', 'name': 'Veg Pizza', 'price': '₹249'});
    cart.increase(0);
    expect(cart.subtotal, 498);
    cart.decrease(0);
    expect(cart.subtotal, 249);
    cart.remove(0);
    expect(cart.items, isEmpty);
    expect(cart.total, 0);
  });
}
