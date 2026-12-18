/// What a tap on a banner opens. A target this app doesn't know (from a newer
/// server) is [none].
enum BannerTarget { none, restaurant, category, restaurants, offers }

/// A slide of the carousel at the top of Home. Made in the admin panel
/// (Restaurants → Home banners); Django sends the ones to show, in order.
class PromoBanner {
  const PromoBanner({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.image,
    this.ctaText = '',
    this.target = BannerTarget.none,
    this.restaurantId,
    this.categorySlug,
  });

  factory PromoBanner.fromJson(Map<String, dynamic> json) {
    final restaurantId = json['restaurant'] as int?;
    final categorySlug = json['category'] as String?;
    var target = BannerTarget.values.asNameMap()[json['target']] ??
        BannerTarget.none;
    // Without the restaurant or category it should open, it opens nothing.
    if ((target == BannerTarget.restaurant && restaurantId == null) ||
        (target == BannerTarget.category && categorySlug == null)) {
      target = BannerTarget.none;
    }
    return PromoBanner(
      id: json['id'] as int,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      image: json['image'] as String?,
      ctaText: json['cta_text'] as String? ?? '',
      target: target,
      restaurantId: restaurantId,
      categorySlug: categorySlug,
    );
  }

  final int id;
  final String title;

  /// Empty = only the title.
  final String subtitle;

  /// Full URL, or null: then the banner is rose red.
  final String? image;

  /// The text of the button on the banner. Empty = no button.
  final String ctaText;
  final BannerTarget target;

  /// For [BannerTarget.restaurant].
  final int? restaurantId;

  /// For [BannerTarget.category].
  final String? categorySlug;

  /// False = only a picture: a tap does nothing.
  bool get opensSomething => target != BannerTarget.none;
}
