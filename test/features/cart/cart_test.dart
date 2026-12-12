import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/cart/application/cart_check.dart';
import 'package:food/features/cart/data/cart.dart';
import 'package:food/features/catalog/data/menu_item.dart';
import 'package:food/features/catalog/data/restaurant.dart';

import '../../helpers/fixtures.dart';

void main() {
  final bowl = MenuItem.fromJson(menuItemJson());
  final tea = MenuItem.fromJson(menuItemJson(id: 12, price: '30.50'));
  const emptyCart = Cart(restaurantId: 3, restaurantName: 'Wok Express');
  final cart = emptyCart.withQuantity(bowl, 2).withQuantity(tea, 1);

  test('counts and adds up', () {
    expect(cart.itemCount, 3);
    expect(cart.itemTotal, 390.5);
    expect(cart.quantityOf(bowl.id), 2);
    expect(cart.quantityOf(99), 0);
  });

  test('changing a quantity keeps the order of the dishes', () {
    final changed = cart.withQuantity(bowl, 5);
    expect([for (final item in changed.items) item.dish.id], [11, 12]);
    expect(changed.quantityOf(bowl.id), 5);
  });

  test('quantity 0 takes a dish out', () {
    final less = cart.withQuantity(bowl, 0);
    expect(less.items.single.dish.id, tea.id);
    expect(less.restaurantId, 3);
  });

  test('without dishes the cart has no restaurant either', () {
    final empty = cart.withQuantity(bowl, 0).withQuantity(tea, -1);
    expect(empty.isEmpty, isTrue);
    expect(empty.restaurantId, isNull);
  });

  test('never more than the maximum', () {
    expect(cart.withQuantity(bowl, 500).quantityOf(bowl.id), Cart.maxQuantity);
  });

  test('is the same after saving and loading', () {
    final saved = jsonEncode(cart.toJson());
    final loaded = Cart.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    expect(jsonEncode(loaded.toJson()), saved);
    expect(loaded.restaurantId, 3);
    expect(loaded.restaurantName, 'Wok Express');
    expect(loaded.itemTotal, cart.itemTotal);
    expect(loaded.items.first.dish.name, bowl.name);
  });

  test('takes over the current menu', () {
    final updated = cart.updatedFrom(
      RestaurantDetail.fromJson({
        ...restaurantDetailJson(menu: [menuItemJson(price: '200.00')]),
        'name': 'Wok Express 2',
      }),
    );
    expect(updated.restaurantName, 'Wok Express 2');
    final [newBowl, oldTea] = updated.items;
    expect(newBowl.dish.price, 200);
    expect(newBowl.quantity, 2);
    expect(newBowl.dish.isAvailable, isTrue);
    // no longer on the menu
    expect(oldTea.dish.name, tea.name);
    expect(oldTea.dish.isAvailable, isFalse);
  });

  group('what stops the checkout', () {
    String? problem(Cart cart, {bool isOpen = true, String min = '100.00'}) =>
        CartCheck(
          restaurant: RestaurantSummary.fromJson({
            ...restaurantJson(isOpen: isOpen),
            'min_order_amount': min,
          }),
          pricesChanged: false,
        ).problemWith(cart);

    test('nothing', () {
      expect(problem(cart), isNull);
      expect(problem(cart, min: '390.50'), isNull); // exactly enough
    });

    test('a closed restaurant', () {
      expect(problem(cart, isOpen: false), AppStrings.cartClosed);
    });

    test('a sold-out dish', () {
      final soldOut = cart.withQuantity(bowl.asSoldOut(), 1);
      expect(problem(soldOut), AppStrings.cartSoldOut);
    });

    test('less than the minimum order', () {
      expect(
        problem(cart, min: '400.00'),
        'Add ₹9.50 more to reach the minimum order',
      );
    });
  });
}
