/// One page of a long list. [T] is the type of the rows, so the same class
/// works for restaurants now and for orders later.
class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.page,
    required this.count,
    required this.hasMore,
  });

  /// Reads Django's {"count", "next", "previous", "results"}.
  factory PagedResult.fromJson(
    Map<String, dynamic> json, {
    required int page,
    required T Function(Map<String, dynamic>) itemFromJson,
  }) =>
      PagedResult(
        items: [
          for (final item in json['results'] as List)
            itemFromJson(item as Map<String, dynamic>),
        ],
        page: page,
        count: json['count'] as int,
        // "next" is the full URL of the next page. All we need to know is
        // whether there is one: we simply ask for page + 1.
        hasMore: json['next'] != null,
      );

  final List<T> items;
  final int page;

  /// How many rows there are on all pages together.
  final int count;
  final bool hasMore;
}
