import '../../catalog/data/menu_item.dart';
import '../../catalog/data/restaurant.dart';

/// One dish in the cart and how many of it.
class CartItem {
  const CartItem({required this.dish, required this.quantity});

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        dish: MenuItem.fromJson(json['dish'] as Map<String, dynamic>),
        quantity: json['quantity'] as int,
      );

  final MenuItem dish;
  final int quantity;

  /// Price x quantity.
  double get total => dish.price * quantity;

  Map<String, dynamic> toJson() => {
        'dish': dish.toJson(),
        'quantity': quantity,
      };
}

/// What the user wants to order. All dishes are from one restaurant, because
/// one rider picks up the whole order.
///
/// A Cart never changes: the methods return a new one, which CartController
/// then shows and saves.
class Cart {
  const Cart({
    this.restaurantId,
    this.restaurantName = '',
    this.items = const [],
    this.requestId,
  });

  factory Cart.fromJson(Map<String, dynamic> json) => Cart(
        restaurantId: json['restaurant_id'] as int?,
        restaurantName: json['restaurant_name'] as String,
        items: [
          for (final item in json['items'] as List)
            CartItem.fromJson(item as Map<String, dynamic>),
        ],
        requestId: json['request_id'] as String?,
      );

  /// The most you can order of one dish.
  static const int maxQuantity = 20;

  /// Null when the cart is empty.
  final int? restaurantId;
  final String restaurantName;
  final List<CartItem> items;

  /// A random id that goes with the order, or null before the first try.
  /// Trying again sends the same one, so Django never saves the order twice.
  /// Other dishes are another order: then it is null again.
  final String? requestId;

  bool get isEmpty => items.isEmpty;

  /// 2 momos and 1 tea are 3.
  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// The price of all dishes together, without the delivery fee. For display
  /// only: Django calculates the real amount when the order is placed.
  double get itemTotal => items.fold(0, (sum, item) => sum + item.total);

  /// 0 when the dish isn't in the cart.
  int quantityOf(int dishId) {
    for (final item in items) {
      if (item.dish.id == dishId) return item.quantity;
    }
    return 0;
  }

  /// The cart with [quantity] of this dish. 0 takes the dish out.
  Cart withQuantity(MenuItem dish, int quantity) {
    final newItem = CartItem(
      dish: dish,
      quantity: quantity.clamp(0, maxQuantity),
    );
    final isNew = quantityOf(dish.id) == 0;
    return _withItems([
      for (final item in items) item.dish.id == dish.id ? newItem : item,
      if (isNew) newItem,
    ]);
  }

  /// The same dishes and quantities, with the names and prices Django has now.
  /// A dish that is no longer on the menu counts as sold out.
  Cart updatedFrom(RestaurantDetail restaurant) {
    final menu = {for (final dish in restaurant.menu) dish.id: dish};
    return Cart(
      restaurantId: restaurantId,
      restaurantName: restaurant.summary.name,
      items: [
        for (final item in items)
          CartItem(
            dish: menu[item.dish.id] ?? item.dish.asSoldOut(),
            quantity: item.quantity,
          ),
      ],
      requestId: requestId,
    );
  }

  Cart withRequestId(String? id) => Cart(
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        items: items,
        requestId: id,
      );

  /// Leaves out the dishes with quantity 0. Without any dish left, the cart
  /// doesn't belong to a restaurant anymore either.
  Cart _withItems(List<CartItem> newItems) {
    final left = [
      for (final item in newItems)
        if (item.quantity > 0) item,
    ];
    if (left.isEmpty) return const Cart();
    return Cart(
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      items: left,
    );
  }

  Map<String, dynamic> toJson() => {
        'restaurant_id': restaurantId,
        'restaurant_name': restaurantName,
        'items': [for (final item in items) item.toJson()],
        'request_id': requestId,
      };
}
