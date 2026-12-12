import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../data/catalog_repository.dart';
import '../data/restaurant.dart';
import '../data/restaurant_query.dart';

/// What the restaurant list shows right now.
class RestaurantListState {
  const RestaurantListState({
    this.query = const RestaurantQuery(),
    this.items = const [],
    this.page = 0,
    this.count = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.loadMoreError,
  });

  final RestaurantQuery query;

  /// The restaurants of all pages loaded so far.
  final List<RestaurantSummary> items;

  /// The last page that was loaded. 0 = none yet.
  final int page;

  /// How many restaurants match the query on all pages together.
  final int count;
  final bool hasMore;

  /// The first page is loading. [items] is empty for a new search, and still
  /// has the old restaurants during a pull to refresh.
  final bool isLoading;

  /// The next page is loading: show a small loader at the bottom.
  final bool isLoadingMore;

  /// Why the first page failed, or null.
  final ApiException? error;

  /// Why the next page failed, or null. The earlier pages are still there.
  final ApiException? loadMoreError;

  /// Loaded fine, but nothing matches.
  bool get isEmpty => !isLoading && error == null && items.isEmpty;

  /// Note: leaving out [error] or [loadMoreError] clears it, because every
  /// new attempt starts without an error.
  RestaurantListState copyWith({
    List<RestaurantSummary>? items,
    int? page,
    int? count,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    ApiException? error,
    ApiException? loadMoreError,
  }) =>
      RestaurantListState(
        query: query,
        items: items ?? this.items,
        page: page ?? this.page,
        count: count ?? this.count,
        hasMore: hasMore ?? this.hasMore,
        isLoading: isLoading ?? this.isLoading,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        error: error,
        loadMoreError: loadMoreError,
      );
}

/// Loads the restaurant list page by page, for one query at a time.
///
/// Only ONE request counts: the newest, kept in [_active]. Starting another
/// cancels it, and an answer that still arrives late is ignored. Otherwise a
/// slow answer for "piz" could replace the results for "pizza".
class RestaurantListController extends Notifier<RestaurantListState> {
  CancelToken? _active;

  CatalogRepository get _repo => ref.read(catalogRepositoryProvider);

  @override
  RestaurantListState build() {
    ref.onDispose(() {
      _active?.cancel();
      _active = null;
    });

    // Load the first page by itself, but a moment later: the state can't be
    // changed while build() is still running. If updateQuery() was called in
    // the meantime, that one is already loading.
    final token = _active = CancelToken();
    Future.microtask(() {
      if (identical(token, _active)) refresh();
    });
    return const RestaurantListState(isLoading: true);
  }

  /// Another search, filter or sort order: starts again at page 1.
  Future<void> updateQuery(RestaurantQuery query) async {
    if (query == state.query) return;
    state = RestaurantListState(query: query, isLoading: true);
    await refresh();
  }

  /// Loads page 1 again. The old restaurants stay visible until it arrives.
  Future<void> refresh() async {
    final token = _startRequest();
    state = state.copyWith(isLoading: true, isLoadingMore: false);
    try {
      final result = await _repo.getRestaurants(state.query, cancelToken: token);
      if (!identical(token, _active)) return; // a newer request took over
      state = state.copyWith(
        items: result.items,
        page: result.page,
        count: result.count,
        hasMore: result.hasMore,
        isLoading: false,
      );
    } on ApiException catch (e) {
      if (!identical(token, _active)) return;
      state = state.copyWith(isLoading: false, error: e);
    }
  }

  /// Adds the next page. Safe to call often while scrolling: it does nothing
  /// when a page is already loading or when there are no more pages.
  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    final token = _startRequest();
    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await _repo.getRestaurants(
        state.query,
        page: state.page + 1,
        cancelToken: token,
      );
      if (!identical(token, _active)) return;
      // If a restaurant was added on the server in the meantime, the rows
      // shift and the last one can come again. Don't show it twice.
      final shown = {for (final restaurant in state.items) restaurant.id};
      state = state.copyWith(
        items: [
          ...state.items,
          ...result.items.where((item) => !shown.contains(item.id)),
        ],
        page: result.page,
        count: result.count,
        hasMore: result.hasMore,
        isLoadingMore: false,
      );
    } on ApiException catch (e) {
      if (!identical(token, _active)) return;
      state = e.statusCode == 404
          // The page is gone because restaurants were removed: that's the end.
          ? state.copyWith(isLoadingMore: false, hasMore: false)
          : state.copyWith(isLoadingMore: false, loadMoreError: e);
    }
  }

  CancelToken _startRequest() {
    _active?.cancel();
    return _active = CancelToken();
  }
}

final restaurantListProvider =
    NotifierProvider<RestaurantListController, RestaurantListState>(
  RestaurantListController.new,
);
