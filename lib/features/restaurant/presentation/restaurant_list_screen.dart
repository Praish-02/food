import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../catalog/application/restaurant_list_controller.dart';
import '../../catalog/data/restaurant.dart';
import '../../catalog/data/restaurant_query.dart';
import 'widgets/restaurant_filter_bar.dart';
import 'widgets/restaurant_results.dart';

/// The Search tab: all restaurants, with search, filters and sorting.
///
/// The address decides what is shown, e.g. /restaurants?category=noodles.
/// It always goes round in the same direction:
///
///   user taps a filter -> new address -> new [query] -> load from Django
///
/// So a category tapped on Home, a link and a filter chip all work the same.
class RestaurantListScreen extends ConsumerStatefulWidget {
  const RestaurantListScreen({super.key, this.query = const RestaurantQuery()});

  final RestaurantQuery query;

  /// How long to wait after the last letter before searching, so that typing
  /// "pizza" sends one request instead of five.
  static const searchDelay = Duration(milliseconds: 400);

  @override
  ConsumerState<RestaurantListScreen> createState() =>
      _RestaurantListScreenState();
}

class _RestaurantListScreenState extends ConsumerState<RestaurantListScreen> {
  late final _searchCtrl = TextEditingController(text: widget.query.search);
  Timer? _searchTimer;

  /// The filters on the screen plus the text in the search field, which may
  /// not have been searched for yet.
  RestaurantQuery get _query =>
      widget.query.copyWith(search: _searchCtrl.text.trim());

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(RestaurantListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query == oldWidget.query) return;
    _load();
    // The search was changed from outside, e.g. by "Clear filters". Leave the
    // field alone while the user is typing in it.
    final isTyping = _searchTimer?.isActive ?? false;
    if (!isTyping) _showSearchOf(widget.query);
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    final query = widget.query;
    // Just after the build: providers can't be changed during it.
    scheduleMicrotask(() {
      if (mounted) ref.read(restaurantListProvider.notifier).updateQuery(query);
    });
  }

  void _showSearchOf(RestaurantQuery query) {
    if (_searchCtrl.text.trim() != query.search) {
      _searchCtrl.text = query.search;
    }
  }

  /// Opens the address for [query]. The rest follows from that.
  void _open(RestaurantQuery query) {
    _searchTimer?.cancel();
    context.go(AppRoutes.restaurantsWith(query));
  }

  void _onSearchChanged(String _) {
    _searchTimer?.cancel();
    _searchTimer = Timer(RestaurantListScreen.searchDelay, () {
      final location = GoRouter.of(context).state.matchedLocation;
      if (location == AppRoutes.restaurants) {
        _open(_query);
      } else {
        // The user already went to another screen: don't pull them back here.
        _showSearchOf(widget.query);
      }
    });
  }

  void _openRestaurant(RestaurantSummary restaurant) {
    // Leave the search field, or the keyboard comes back with the list.
    FocusScope.of(context).unfocus();
    context.push(AppRoutes.restaurant(restaurant.id));
  }

  void _clearFilters() {
    _searchCtrl.clear();
    // Clearing the filters doesn't change the sort order.
    _open(RestaurantQuery(ordering: widget.query.ordering));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppHeader(
            child: AppTextField(
              controller: _searchCtrl,
              hint: AppStrings.searchHint,
              prefixIcon: Icons.search_rounded,
              textInputAction: TextInputAction.search,
              onChanged: _onSearchChanged,
              onSubmitted: (_) => _open(_query), // don't wait
              suffixWidget: _ClearButton(
                controller: _searchCtrl,
                onPressed: () {
                  _searchCtrl.clear();
                  _open(_query);
                },
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false, // the header already keeps clear of the clock
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  RestaurantFilterBar(
                    query: widget.query,
                    // Keep text that was typed just before tapping the filter.
                    onChanged: (query) =>
                        _open(query.copyWith(search: _searchCtrl.text.trim())),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: RestaurantResults(
                      onOpen: _openRestaurant,
                      onClearFilters: _clearFilters,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The cross in the search field. Only there when something is typed.
class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.controller, required this.onPressed});

  final TextEditingController controller;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (_, _) => controller.text.isEmpty
          ? const SizedBox.shrink()
          : IconButton(
              onPressed: onPressed,
              tooltip: AppStrings.clearSearch,
              icon: const Icon(Icons.close_rounded),
            ),
    );
  }
}
