import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../addresses/application/address_controller.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/presentation/add_to_cart.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/data/home_data.dart';
import '../../catalog/data/restaurant_query.dart';
import '../../notifications/application/offers_providers.dart';
import '../../notifications/data/offer.dart';
import 'widgets/category_tile.dart';
import 'widgets/home_header.dart';
import 'widgets/home_skeleton.dart';
import 'widgets/horizontal_row.dart';
import 'widgets/offer_tile.dart';
import 'widgets/popular_dish_card.dart';
import 'widgets/recommended_card.dart';

/// The first tab. Open to guests and logged-in users.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    // The address in the header: only when it couldn't be loaded before.
    if (ref.read(addressesProvider).hasError) ref.invalidate(addressesProvider);
    ref.invalidate(offersProvider); // for the red dot on the bell
    try {
      ref.invalidate(homeProvider);
      await ref.read(homeProvider.future);
    } on ApiException catch (e) {
      // The old content stays on the screen, so only show a short message.
      if (context.mounted && ref.read(homeProvider).hasValue) {
        context.showSnackBar(e.message, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final data = home.valueOrNull;

    return Scaffold(
      // The phone's clock in dark (at night light) letters, on the header.
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: context.headerOverlayStyle,
        child: Column(
          children: [
            // Behind the clock: stays when the header scrolls away.
            Container(
              height: MediaQuery.paddingOf(context).top,
              color: context.headerColor,
            ),
            Expanded(
              child: SafeArea(
                top: false, // the strip above keeps clear of the clock
                child: RefreshIndicator(
                  onRefresh: () => _refresh(context, ref),
                  child: ListView(
                    // Scrollable even when the content is short, so that pull
                    // to refresh always works.
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    children: [
                      const HomeHeader(),
                      const SizedBox(height: AppSpacing.md),
                      // Data first: during a refresh the old content stays
                      // visible.
                      if (data != null)
                        _HomeContent(data: data)
                      else if (home.isLoading)
                        const HomeSkeleton()
                      else
                        ErrorState.from(
                          home.error,
                          onRetry: () => ref.invalidate(homeProvider),
                        ),
                      if (kDebugMode)
                        TextButton.icon(
                          onPressed: () => context.push(AppRoutes.devTheme),
                          icon: const Icon(Icons.palette_outlined),
                          label: const Text('Theme preview (debug only)'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The newest offers on Home. The rest are behind "See all" and the bell.
const _homeOffers = 5;

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (data.categories.isEmpty &&
        data.recommended.isEmpty &&
        data.popularDishes.isEmpty) {
      return const EmptyState(
        title: AppStrings.homeEmpty,
        subtitle: AppStrings.homeEmptySubtitle,
        icon: Icons.restaurant_menu_rounded,
      );
    }

    final cart = ref.watch(cartProvider);
    // From the bell's list. Not there (yet, or at all): no section.
    final offers = ref.watch(offersProvider).valueOrNull ?? const <Offer>[];
    void openRestaurant(int id) => context.push(AppRoutes.restaurant(id));
    void openList(RestaurantQuery query) =>
        context.go(AppRoutes.restaurantsWith(query));

    // A section without anything in it is left out completely.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        if (data.categories.isNotEmpty)
          HorizontalRow(
            children: [
              CategoryTile.all(onTap: () => openList(const RestaurantQuery())),
              for (final category in data.categories)
                CategoryTile(
                  category: category,
                  onTap: () =>
                      openList(RestaurantQuery(categorySlug: category.slug)),
                ),
            ],
          ),
        // As wide as the page, one below the other, like the restaurants.
        if (data.popularDishes.isNotEmpty) ...[
          const SectionHeader(title: AppStrings.popularDishes),
          for (final dish in data.popularDishes)
            Padding(
              padding: AppSpacing.cardMarginHorizontal,
              child: PopularDishCard(
                dish: dish,
                onTap: () => openRestaurant(dish.restaurantId),
                quantity: cart.quantityOf(dish.item.id),
                onAdd: () => addToCart(
                  context,
                  ref,
                  dish.item,
                  restaurantId: dish.restaurantId,
                  restaurantName: dish.restaurantName,
                ),
                onRemove: () =>
                    ref.read(cartProvider.notifier).removeOne(dish.item),
              ),
            ),
        ],
        if (data.recommended.isNotEmpty) ...[
          SectionHeader(
            title: AppStrings.recommended,
            actionText: AppStrings.seeAll,
            onAction: () => openList(const RestaurantQuery(isFeatured: true)),
          ),
          for (final restaurant in data.recommended)
            Padding(
              padding: AppSpacing.cardMarginHorizontal,
              child: RecommendedCard(
                restaurant: restaurant,
                onTap: () => openRestaurant(restaurant.id),
              ),
            ),
        ],
        if (offers.isNotEmpty) ...[
          SectionHeader(
            title: AppStrings.offersForYou,
            actionText: AppStrings.seeAll,
            onAction: () => context.push(AppRoutes.offers),
          ),
          HorizontalRow(
            children: [
              for (final offer in offers.take(_homeOffers))
                OfferTile(
                  offer: offer,
                  onTap: () => switch (offer.restaurantId) {
                    final int id => openRestaurant(id),
                    null => context.push(AppRoutes.offers),
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}
