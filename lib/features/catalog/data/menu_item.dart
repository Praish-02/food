import '../../../core/utils/json_parsers.dart';

/// One dish on a restaurant's menu.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    this.description = '',
    this.section = '',
    this.image,
    this.isVeg = false,
    this.isBestseller = false,
    this.isAvailable = true,
    this.tag,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'] as int,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        section: json['section'] as String? ?? '',
        price: parseDouble(json['price']),
        image: json['image'] as String?,
        // When Django doesn't say, never claim that a dish is vegetarian.
        isVeg: json['is_veg'] as bool? ?? false,
        isBestseller: json['is_bestseller'] as bool? ?? false,
        isAvailable: json['is_available'] as bool? ?? true,
        tag: json['tag'] as String?,
      );

  final int id;
  final String name;
  final String description;

  /// The heading it belongs under, e.g. "Starters".
  final String section;

  /// In rupees, for display only.
  final double price;

  /// Full URL, or null when there is no picture.
  final String? image;
  final bool isVeg;
  final bool isBestseller;

  /// False = sold out. The dish is still shown, but can't be added.
  final bool isAvailable;

  /// A short line for the photo from the admin panel, e.g. "Chef's special".
  /// Null = none.
  final String? tag;

  /// For a dish in the cart that is no longer on the menu.
  MenuItem asSoldOut() =>
      MenuItem.fromJson({...toJson(), 'is_available': false});

  /// The same format as Django's. Used to save the cart on the phone.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'section': section,
        'price': price,
        'image': image,
        'is_veg': isVeg,
        'is_bestseller': isBestseller,
        'is_available': isAvailable,
        'tag': tag,
      };
}

/// A bestseller on the home screen: a dish plus the restaurant that makes it.
class PopularDish {
  const PopularDish({
    required this.item,
    required this.restaurantId,
    required this.restaurantName,
  });

  factory PopularDish.fromJson(Map<String, dynamic> json) {
    final restaurant = json['restaurant'] as Map<String, dynamic>;
    return PopularDish(
      item: MenuItem.fromJson(json),
      restaurantId: restaurant['id'] as int,
      restaurantName: restaurant['name'] as String,
    );
  }

  final MenuItem item;
  final int restaurantId;
  final String restaurantName;
}
