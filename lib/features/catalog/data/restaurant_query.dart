/// The ways Django can sort the restaurant list.
enum RestaurantOrdering {
  /// Django's own order: featured first, then the best rated.
  standard(null),
  rating('-rating'), // the minus means highest first
  deliveryTime('delivery_time_min'),
  deliveryFee('delivery_fee'),
  name('name');

  const RestaurantOrdering(this.apiValue);

  /// The value for ?ordering=, or null to leave it out.
  final String? apiValue;
}

/// What the user is looking for in the restaurant list.
/// Two queries with the same values are equal (==).
class RestaurantQuery {
  const RestaurantQuery({
    this.search = '',
    this.categorySlug = '',
    this.isOpen = false,
    this.isPureVeg = false,
    this.isFeatured = false,
    this.ordering = RestaurantOrdering.standard,
  });

  /// Empty = not searching.
  final String search;

  /// Empty = all categories.
  final String categorySlug;

  /// True = only these restaurants. False = no filter, so ALL restaurants
  /// (not "only the closed ones").
  final bool isOpen;
  final bool isPureVeg;
  final bool isFeatured;

  final RestaurantOrdering ordering;

  /// True when something limits the list. The sort order doesn't.
  bool get hasFilters =>
      search.trim().isNotEmpty ||
      categorySlug.isNotEmpty ||
      isOpen ||
      isPureVeg ||
      isFeatured;

  /// What is sent to Django. Only what is set is included.
  Map<String, dynamic> toQueryParameters() => {
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (categorySlug.isNotEmpty) 'category': categorySlug,
        if (isOpen) 'is_open': true,
        if (isPureVeg) 'is_pure_veg': true,
        if (isFeatured) 'is_featured': true,
        'ordering': ?ordering.apiValue,
      };

  /// A copy with some values changed. To remove a filter, pass '' or false.
  RestaurantQuery copyWith({
    String? search,
    String? categorySlug,
    bool? isOpen,
    bool? isPureVeg,
    bool? isFeatured,
    RestaurantOrdering? ordering,
  }) =>
      RestaurantQuery(
        search: search ?? this.search,
        categorySlug: categorySlug ?? this.categorySlug,
        isOpen: isOpen ?? this.isOpen,
        isPureVeg: isPureVeg ?? this.isPureVeg,
        isFeatured: isFeatured ?? this.isFeatured,
        ordering: ordering ?? this.ordering,
      );

  @override
  bool operator ==(Object other) =>
      other is RestaurantQuery &&
      other.search == search &&
      other.categorySlug == categorySlug &&
      other.isOpen == isOpen &&
      other.isPureVeg == isPureVeg &&
      other.isFeatured == isFeatured &&
      other.ordering == ordering;

  @override
  int get hashCode => Object.hash(
        search,
        categorySlug,
        isOpen,
        isPureVeg,
        isFeatured,
        ordering,
      );
}
