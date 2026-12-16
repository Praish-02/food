/// An offer, festival wish or news that the admins sent to every customer.
/// The bell on Home shows the latest ones.
class Offer {
  const Offer({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
    this.image,
    this.restaurantId,
  });

  factory Offer.fromJson(Map<String, dynamic> json) => Offer(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String,
        sentAt: DateTime.parse(json['sent_at'] as String).toLocal(),
        image: json['image'] as String?,
        restaurantId: json['restaurant'] as int?,
      );

  final int id;
  final String title;
  final String body;
  final DateTime sentAt;

  /// Full URL, or null when there is no picture.
  final String? image;

  /// The restaurant that a tap opens, if there is one.
  final int? restaurantId;
}
