import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/addresses/data/address.dart';
import 'package:food/features/cart/data/cart.dart';
import 'package:food/features/catalog/data/menu_item.dart';
import 'package:food/features/catalog/data/restaurant.dart';
import 'package:food/features/orders/data/order.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('Order', () {
    test('reads an order from Django', () {
      final order = Order.fromJson(orderJson());
      expect(order.id, 12);
      expect(order.status, OrderStatus.placed);
      expect(order.canCancel, isTrue);
      expect(order.cancelReason, isEmpty);
      expect(order.restaurantId, 3);
      expect(order.restaurantName, 'Wok Express');
      expect(order.itemTotal, 360);
      expect(order.deliveryFee, 20);
      expect(order.total, 380);
      expect(order.addressLabel, AddressLabel.home);
      expect(order.address, contains('Flat 12'));
      expect(order.contactName, 'Asha Verma');
      expect(order.contactPhone, '+919876543210');
      // The same moment, but in the time zone of the phone.
      expect(order.createdAt.isUtc, isFalse);
      expect(
        order.createdAt.toUtc(),
        DateTime.utc(2026, 12, 12, 12, 41, 7, 244, 987),
      );

      final item = order.items.single;
      expect(item.name, 'Chilli Chicken Bowl');
      expect(item.isVeg, isFalse);
      expect(item.quantity, 2);
      expect(item.total, 360);
    });

    test('knows every status, and which orders are finished', () {
      const statuses = {
        'placed': (OrderStatus.placed, true),
        'accepted': (OrderStatus.accepted, true),
        'preparing': (OrderStatus.preparing, true),
        'on_the_way': (OrderStatus.onTheWay, true),
        'delivered': (OrderStatus.delivered, false),
        'cancelled': (OrderStatus.cancelled, false),
        'eaten': (OrderStatus.unknown, true), // from a newer Django
      };
      for (final MapEntry(key: name, value: (status, isOpen))
          in statuses.entries) {
        final order = Order.fromJson(orderJson(status: name));
        expect(order.status, status, reason: name);
        expect(order.isOpen, isOpen, reason: name);
      }
    });

    test('the restaurant can be gone', () {
      final order = Order.fromJson(orderJson(restaurantId: null));
      expect(order.restaurantId, isNull);
      expect(order.restaurantName, 'Wok Express');
    });
  });

  test('formatDateTime', () {
    expect(
      formatDateTime(DateTime(2026, 12, 5, 18, 7)),
      '5 Dec 2026, 6:07 PM',
    );
  });

  group('the request id of the cart', () {
    final bowl = MenuItem.fromJson(menuItemJson());
    final cart = const Cart(restaurantId: 3, restaurantName: 'Wok Express')
        .withQuantity(bowl, 2)
        .withRequestId('abc');

    test('is saved on the phone', () {
      final saved = jsonEncode(cart.toJson());
      final loaded = Cart.fromJson(jsonDecode(saved) as Json);
      expect(loaded.requestId, 'abc');
      expect(loaded.restaurantId, 3);
      expect(loaded.restaurantName, 'Wok Express');
      expect(loaded.quantityOf(bowl.id), 2);
    });

    test('is missing in a cart from before this version', () {
      final old = cart.toJson()..remove('request_id');
      expect(Cart.fromJson(old).requestId, isNull);
    });

    test('is gone when the dishes change', () {
      expect(cart.withQuantity(bowl, 3).requestId, isNull);
      expect(cart.withQuantity(bowl, 0).requestId, isNull);
    });

    test('stays when only the prices change', () {
      final menu = RestaurantDetail.fromJson(
        restaurantDetailJson(menu: [menuItemJson(price: '200.00')]),
      );
      final updated = cart.updatedFrom(menu);
      expect(updated.itemTotal, 400);
      expect(updated.requestId, 'abc');
    });
  });
}
