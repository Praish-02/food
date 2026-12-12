import '../../../core/utils/json_parsers.dart';
import '../../addresses/data/address.dart';

/// How far an order is. The text in quotes is Django's name for it.
enum OrderStatus {
  placed('placed'),
  accepted('accepted'),
  preparing('preparing'),
  onTheWay('on_the_way'),
  delivered('delivered'),
  cancelled('cancelled'),

  /// A status that this version of the app doesn't know yet.
  unknown('');

  const OrderStatus(this.apiName);

  factory OrderStatus.fromApi(String name) => values.firstWhere(
        (status) => status.apiName == name,
        orElse: () => unknown,
      );

  final String apiName;
}

/// An order as Django saved it. The names, prices and the address are a copy
/// from that moment: they stay the same when the restaurant changes its menu.
class Order {
  const Order({
    required this.id,
    required this.status,
    required this.canCancel,
    required this.cancelReason,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.itemTotal,
    required this.deliveryFee,
    required this.total,
    required this.addressLabel,
    required this.address,
    required this.contactName,
    required this.contactPhone,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as int,
        status: OrderStatus.fromApi(json['status'] as String),
        canCancel: json['can_cancel'] as bool,
        cancelReason: json['cancel_reason'] as String? ?? '',
        restaurantId: json['restaurant'] as int?,
        restaurantName: json['restaurant_name'] as String,
        items: [
          for (final item in json['items'] as List)
            OrderItem.fromJson(item as Map<String, dynamic>),
        ],
        itemTotal: parseDouble(json['item_total']),
        deliveryFee: parseDouble(json['delivery_fee']),
        total: parseDouble(json['total']),
        addressLabel: AddressLabel.values.asNameMap()[json['address_label']] ??
            AddressLabel.other,
        address: json['address'] as String,
        contactName: json['contact_name'] as String,
        contactPhone: json['contact_phone'] as String,
        // In the time zone of the phone.
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );

  /// Also the number the user sees: "Order #12".
  final int id;
  final OrderStatus status;

  /// Django decides: true until the restaurant accepts the order.
  final bool canCancel;

  /// Why the restaurant couldn't take the order. Empty when it wasn't rejected,
  /// also when the user cancelled it.
  final String cancelReason;

  /// Null when the restaurant was removed since then.
  final int? restaurantId;
  final String restaurantName;
  final List<OrderItem> items;

  /// The price of all dishes together, without the delivery fee.
  final double itemTotal;
  final double deliveryFee;
  final double total;

  final AddressLabel addressLabel;
  final String address;
  final String contactName;
  final String contactPhone;
  final DateTime createdAt;

  /// False when nothing will happen with the order anymore.
  bool get isOpen =>
      status != OrderStatus.delivered && status != OrderStatus.cancelled;
}

/// One dish of an order.
class OrderItem {
  const OrderItem({
    required this.name,
    required this.isVeg,
    required this.quantity,
    required this.total,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        name: json['name'] as String,
        isVeg: json['is_veg'] as bool,
        quantity: json['quantity'] as int,
        total: parseDouble(json['total']),
      );

  final String name;
  final bool isVeg;
  final int quantity;

  /// Price x quantity.
  final double total;
}
