/// Example answers, copied from the real Django server's format
/// (see docs/api/schema.yml). Pass only what a test cares about.
library;

typedef Json = Map<String, dynamic>;

Json categoryJson({int id = 1, String name = 'Noodles', String? image}) => {
      'id': id,
      'name': name,
      'slug': name.toLowerCase().replaceAll(' ', '-'),
      'image': image,
    };

Json restaurantJson({
  int id = 3,
  String name = 'Wok Express',
  String? coverImage = 'http://test/media/restaurants/wok.jpg',
  List<Json> categories = const [
    {'id': 1, 'name': 'Noodles', 'slug': 'noodles'},
  ],
  bool isOpen = true,
  bool isPureVeg = false,
}) =>
    {
      'id': id,
      'name': name,
      'slug': name.toLowerCase().replaceAll(' ', '-'),
      'cover_image': coverImage,
      'logo': null,
      'categories': categories,
      'rating': '4.5',
      'rating_count': 120,
      'delivery_time_min': 20,
      'delivery_time_max': 30,
      'delivery_fee': '20.00',
      'min_order_amount': '100.00',
      'is_open': isOpen,
      'is_pure_veg': isPureVeg,
      'is_featured': true,
      'area': 'Obra',
      'city': 'Sonbhadra',
    };

Json menuItemJson({
  int id = 11,
  String name = 'Chilli Chicken Bowl',
  String section = 'Main course',
  String price = '180.00',
  String? image,
  bool isVeg = false,
  bool isAvailable = true,
}) =>
    {
      'id': id,
      'name': name,
      'description': 'Chilli chicken over fried rice.',
      'section': section,
      'price': price,
      'image': image,
      'is_veg': isVeg,
      'is_bestseller': true,
      'is_available': isAvailable,
    };

Json restaurantDetailJson({
  int id = 3,
  bool isOpen = true,
  List<Json>? menu,
}) =>
    {
      ...restaurantJson(id: id, isOpen: isOpen),
      'description': 'Indo-Chinese bowls.',
      'address': 'Shop 4, Main Market Road',
      'latitude': '24.417000',
      'longitude': '82.980000',
      'menu': menu ?? [menuItemJson()],
    };

Json popularDishJson({int restaurantId = 3}) => {
      ...menuItemJson(),
      'restaurant': {'id': restaurantId, 'name': 'Wok Express'},
    };

Json homeJson() => {
      'categories': [categoryJson()],
      'recommended': [restaurantJson()],
      'popular_dishes': [popularDishJson()],
    };

const Json userJson = {
  'id': 'u1',
  'phone': '+919876543210',
  'name': 'Asha Verma',
  'email': null,
  'role': 'customer',
  'profile_completed': true,
};

Json addressJson({
  int id = 1,
  String label = 'home',
  String house = 'Flat 12, Shanti Niwas',
  String landmark = 'Near SBI Bank',
  bool isDefault = true,
}) =>
    {
      'id': id,
      'label': label,
      'house': house,
      'area': 'Main Market Road',
      'landmark': landmark,
      'city': 'Robertsganj',
      'pincode': '231216',
      'contact_name': 'Asha Verma',
      'contact_phone': '+919876543210',
      'latitude': null,
      'longitude': null,
      'is_default': isDefault,
    };

/// 2 bowls of ₹180 + ₹20 delivery.
Json orderJson({
  int id = 12,
  String status = 'placed',
  String cancelReason = '',
  int? restaurantId = 3,
  String restaurantName = 'Wok Express',
}) =>
    {
      'id': id,
      'status': status,
      'can_cancel': status == 'placed',
      'cancel_reason': cancelReason,
      'restaurant': restaurantId,
      'restaurant_name': restaurantName,
      'items': [
        {
          'id': 1,
          'menu_item': 11,
          'name': 'Chilli Chicken Bowl',
          'is_veg': false,
          'price': '180.00',
          'quantity': 2,
          'total': '360.00',
        },
      ],
      'item_total': '360.00',
      'delivery_fee': '20.00',
      'total': '380.00',
      'payment_method': 'cash',
      'address_label': 'home',
      'address': 'Flat 12, Main Market Road, Near SBI Bank, '
          'Robertsganj 231216',
      'contact_name': 'Asha Verma',
      'contact_phone': '+919876543210',
      'created_at': '2026-12-12T18:11:07.244987+05:30',
    };

/// One page of restaurants with the given ids.
Json pageJson(List<int> ids, {int? count, bool hasMore = false}) => {
      'count': count ?? ids.length,
      'next': hasMore ? 'http://test/api/v1/restaurants/?page=2' : null,
      'previous': null,
      'results': [
        for (final id in ids) restaurantJson(id: id, name: 'Restaurant $id'),
      ],
    };
