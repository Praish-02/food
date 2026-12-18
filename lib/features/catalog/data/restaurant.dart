import '../../../core/utils/json_parsers.dart';
import 'category.dart';
import 'menu_item.dart';

/// A restaurant as it appears in lists and on the home screen.
class RestaurantSummary {
  const RestaurantSummary({
    required this.id,
    required this.name,
    required this.slug,
    required this.deliveryTimeMin,
    required this.deliveryTimeMax,
    this.coverImage,
    this.logo,
    this.categories = const [],
    this.rating = 0,
    this.ratingCount = 0,
    this.deliveryFee = 0,
    this.minOrderAmount = 0,
    this.isOpen = true,
    this.isPureVeg = false,
    this.isFeatured = false,
    this.area = '',
    this.city = '',
    this.tag,
  });

  factory RestaurantSummary.fromJson(Map<String, dynamic> json) =>
      RestaurantSummary(
        id: json['id'] as int,
        name: json['name'] as String,
        slug: json['slug'] as String,
        coverImage: json['cover_image'] as String?,
        logo: json['logo'] as String?,
        categories: [
          for (final category in json['categories'] as List? ?? const [])
            CategoryRef.fromJson(category as Map<String, dynamic>),
        ],
        rating: parseDouble(json['rating']),
        ratingCount: json['rating_count'] as int? ?? 0,
        deliveryTimeMin: json['delivery_time_min'] as int,
        deliveryTimeMax: json['delivery_time_max'] as int,
        deliveryFee: parseDouble(json['delivery_fee']),
        minOrderAmount: parseDouble(json['min_order_amount']),
        isOpen: json['is_open'] as bool? ?? true,
        isPureVeg: json['is_pure_veg'] as bool? ?? false,
        isFeatured: json['is_featured'] as bool? ?? false,
        area: json['area'] as String? ?? '',
        city: json['city'] as String? ?? '',
        tag: json['tag'] as String?,
      );

  final int id;
  final String name;
  final String slug;

  /// Full URLs, or null when there is no picture.
  final String? coverImage;
  final String? logo;

  /// Can be empty.
  final List<CategoryRef> categories;

  /// 0 to 5. With [ratingCount] 0 nobody has rated it yet.
  final double rating;
  final int ratingCount;

  /// In minutes.
  final int deliveryTimeMin;
  final int deliveryTimeMax;

  /// In rupees, for display only. A fee of 0 means free delivery.
  final double deliveryFee;
  final double minOrderAmount;

  /// False = closed right now: show it, but don't let people order.
  final bool isOpen;
  final bool isPureVeg;
  final bool isFeatured;
  final String area;
  final String city;

  /// A short line for the photo from the admin panel, e.g. "Free delivery".
  /// Null = none.
  final String? tag;

  /// E.g. "Noodles, Dimsum".
  String get categoryNames =>
      [for (final category in categories) category.name].join(', ');
}

/// Everything about one restaurant, including its menu.
class RestaurantDetail {
  const RestaurantDetail({
    required this.summary,
    this.description = '',
    this.address = '',
    this.latitude,
    this.longitude,
    this.menu = const [],
  });

  /// Django's detail answer has all the fields of the list plus some more,
  /// so the shared ones are read by [RestaurantSummary].
  factory RestaurantDetail.fromJson(Map<String, dynamic> json) =>
      RestaurantDetail(
        summary: RestaurantSummary.fromJson(json),
        description: json['description'] as String? ?? '',
        address: json['address'] as String? ?? '',
        latitude: parseDoubleOrNull(json['latitude']),
        longitude: parseDoubleOrNull(json['longitude']),
        menu: [
          for (final item in json['menu'] as List? ?? const [])
            MenuItem.fromJson(item as Map<String, dynamic>),
        ],
      );

  final RestaurantSummary summary;
  final String description;
  final String address;

  /// Null when the location isn't known.
  final double? latitude;
  final double? longitude;

  /// All dishes in Django's order, sold-out ones included.
  final List<MenuItem> menu;
}

/// Puts the dishes that have the same section together:
/// {"Starters": [...], "Main course": [...]}. Keeps Django's order.
Map<String, List<MenuItem>> groupBySection(Iterable<MenuItem> menu) {
  final sections = <String, List<MenuItem>>{};
  for (final item in menu) {
    sections.putIfAbsent(item.section, () => []).add(item);
  }
  return sections;
}
