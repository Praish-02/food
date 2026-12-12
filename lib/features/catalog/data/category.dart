/// A kind of food with its picture, e.g. Noodles. Shown on the home screen.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.image,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as int,
        name: json['name'] as String,
        slug: json['slug'] as String,
        image: json['image'] as String?,
      );

  final int id;
  final String name;

  /// The name used in web addresses, e.g. "street-food".
  /// The restaurant list is filtered with this, not with the id.
  final String slug;

  /// Full URL, or null when there is no picture.
  final String? image;
}

/// A category inside a restaurant. Django leaves the picture out there.
class CategoryRef {
  const CategoryRef({required this.id, required this.name, required this.slug});

  factory CategoryRef.fromJson(Map<String, dynamic> json) => CategoryRef(
        id: json['id'] as int,
        name: json['name'] as String,
        slug: json['slug'] as String,
      );

  final int id;
  final String name;
  final String slug;
}
