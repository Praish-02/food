import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../auth/application/auth_controller.dart';
import '../../cart/application/cart_providers.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/data/home_data.dart';
import '../../catalog/data/restaurant_query.dart';
import 'widgets/category_tile.dart';
import 'widgets/home_skeleton.dart';
import 'widgets/horizontal_row.dart';
import 'widgets/popular_dish_card.dart';
import 'widgets/recommended_card.dart';

/// The first tab. Open to guests and logged-in users.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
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
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(context, ref),
          child: ListView(
            // Scrollable even when the content is short, so that pull to
            // refresh always works.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.paddingVerticalLg,
            children: [
              const _Greeting(),
              const SizedBox(height: AppSpacing.lg),
              const _SearchBar(),
              const SizedBox(height: AppSpacing.xxl),
              // Data first: during a refresh the old content stays visible.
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
    );
  }
}

/// "Hello, Asha", the cart button and the heading.
class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    // Logged in, but started offline: the name isn't known yet.
    final name = auth.isLoggedIn ? auth.user?.name ?? '' : AppStrings.guest;

    return Padding(
      padding: AppSpacing.paddingHorizontalLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name.isEmpty
                      ? AppStrings.hello
                      : '${AppStrings.hello}, $name',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium(
                    color: context.textSecondaryColor,
                  ),
                ),
              ),
              AppIconButton(
                icon: Icons.shopping_bag_outlined,
                tooltip: AppStrings.cart,
                badgeCount: ref.watch(cartItemCountProvider),
                onPressed: () => context.go(AppRoutes.cart),
              ),
            ],
          ),
          Text(
            AppStrings.homeHeading,
            style: AppTextStyles.displaySmall(color: context.textPrimaryColor),
          ),
        ],
      ),
    );
  }
}

/// Looks like a text field, but only opens the Search tab.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppSpacing.paddingHorizontalLg,
      child: Semantics(
        button: true,
        label: AppStrings.searchHint,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => context.go(AppRoutes.restaurants),
          child: const AbsorbPointer(
            child: AppTextField(
              hint: AppStrings.searchHint,
              prefixIcon: Icons.search_rounded,
              readOnly: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    if (data.categories.isEmpty &&
        data.recommended.isEmpty &&
        data.popularDishes.isEmpty) {
      return const EmptyState(
        title: AppStrings.homeEmpty,
        subtitle: AppStrings.homeEmptySubtitle,
        icon: Icons.restaurant_menu_rounded,
      );
    }

    // A section without anything in it is left out completely.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (data.categories.isNotEmpty) ...[
          const SectionHeader(title: AppStrings.categories),
          const SizedBox(height: AppSpacing.md),
          HorizontalRow(
            children: [
              for (final category in data.categories)
                CategoryTile(
                  category: category,
                  onTap: () => context.go(
                    AppRoutes.restaurantsWith(
                      RestaurantQuery(categorySlug: category.slug),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
        if (data.recommended.isNotEmpty) ...[
          SectionHeader(
            title: AppStrings.recommended,
            actionText: AppStrings.seeAll,
            onAction: () => context.go(
              AppRoutes.restaurantsWith(const RestaurantQuery(isFeatured: true)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          HorizontalRow(
            children: [
              for (final restaurant in data.recommended)
                RecommendedCard(
                  restaurant: restaurant,
                  onTap: () =>
                      context.push(AppRoutes.restaurant(restaurant.id)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
        if (data.popularDishes.isNotEmpty) ...[
          const SectionHeader(title: AppStrings.popularDishes),
          const SizedBox(height: AppSpacing.md),
          HorizontalRow(
            children: [
              for (final dish in data.popularDishes)
                PopularDishCard(
                  dish: dish,
                  onTap: () =>
                      context.push(AppRoutes.restaurant(dish.restaurantId)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ],
    );
  }
}
