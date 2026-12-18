import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../catalog/application/restaurant_list_controller.dart';
import '../../../catalog/data/restaurant.dart';

/// The restaurants that match, or the loading, empty or error state.
/// Loads the next page by itself when the user gets near the end.
class RestaurantResults extends ConsumerWidget {
  const RestaurantResults({
    super.key,
    required this.onOpen,
    required this.onClearFilters,
  });

  final ValueChanged<RestaurantSummary> onOpen;
  final VoidCallback onClearFilters;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    await ref.read(restaurantListProvider.notifier).refresh();
    final state = ref.read(restaurantListProvider);
    // The old list stays on the screen, so only show a short message.
    if (context.mounted && state.error != null && state.items.isNotEmpty) {
      context.showSnackBar(state.error!.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(restaurantListProvider);

    if (state.isLoading && state.items.isEmpty) {
      return ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        itemBuilder: (_, _) => const ShimmerRestaurantCard(),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _refresh(context, ref),
      child: ListView.builder(
        // Pull to refresh works even when the list is short or empty.
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: AppSpacing.paddingVerticalSm,
        // One extra row: the message when there is nothing to show, or the
        // loader below the list.
        itemCount:
            state.items.length + (state.items.isEmpty || state.hasMore ? 1 : 0),
        itemBuilder: (_, index) {
          if (state.items.isEmpty) return _message(ref, state);
          if (index == state.items.length) {
            return LoadMoreRow(
              error: state.loadMoreError?.message,
              onLoadMore: ref.read(restaurantListProvider.notifier).loadMore,
            );
          }

          final restaurant = state.items[index];
          return RestaurantCard(
            name: restaurant.name,
            imageUrl: restaurant.coverImage,
            cuisines: restaurant.categoryNames,
            rating: restaurant.rating,
            deliveryTime: formatDeliveryTime(
              restaurant.deliveryTimeMin,
              restaurant.deliveryTimeMax,
            ),
            deliveryFee: formatDeliveryFee(restaurant.deliveryFee),
            isOpen: restaurant.isOpen,
            isVeg: restaurant.isPureVeg,
            tag: restaurant.tag,
            onTap: () => onOpen(restaurant),
          );
        },
      ),
    );
  }

  Widget _message(WidgetRef ref, RestaurantListState state) {
    if (state.error != null) {
      return ErrorState.from(
        state.error,
        onRetry: ref.read(restaurantListProvider.notifier).refresh,
      );
    }
    final hasFilters = state.query.hasFilters;
    return EmptyState(
      title: AppStrings.noRestaurants,
      subtitle: hasFilters ? AppStrings.noRestaurantsSubtitle : null,
      icon: Icons.search_off_rounded,
      actionText: hasFilters ? AppStrings.clearFilters : null,
      onAction: hasFilters ? onClearFilters : null,
    );
  }
}
