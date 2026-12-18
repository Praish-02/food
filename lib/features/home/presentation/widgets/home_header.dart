import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../addresses/presentation/widgets/deliver_to_button.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../catalog/application/catalog_providers.dart';
import '../../../catalog/data/promo_banner.dart';
import '../../../catalog/data/restaurant_query.dart';
import '../../../notifications/application/offers_providers.dart';
import 'promo_carousel.dart';

/// The top of Home: the address and the bell, the banners from the admin
/// panel, and the search bar. Pink (at night charcoal), fading into the page.
/// Scrolls away with the rest.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [context.headerColor, context.backgroundColor],
        ),
      ),
      child: const Padding(
        padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Padding(padding: AppSpacing.paddingHorizontalLg, child: _TopRow()),
            // The banners go from edge to edge, so that they can be swiped.
            _Banners(),
            Padding(
              padding: AppSpacing.paddingHorizontalLg,
              child: _SearchBar(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The admin's banners. While Home loads, their shape. Without any (or when
/// Home couldn't be loaded): the app's own welcome card.
class _Banners extends ConsumerWidget {
  const _Banners();

  void _open(BuildContext context, PromoBanner banner) {
    switch (banner.target) {
      case BannerTarget.restaurant:
        context.push(AppRoutes.restaurant(banner.restaurantId!));
      case BannerTarget.category:
        context.go(
          AppRoutes.restaurantsWith(
            RestaurantQuery(categorySlug: banner.categorySlug!),
          ),
        );
      case BannerTarget.restaurants:
        context.go(AppRoutes.restaurants);
      case BannerTarget.offers:
        context.push(AppRoutes.offers);
      case BannerTarget.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final banners = home.valueOrNull?.banners;

    if (banners == null && !home.hasError) return const PromoCarouselSkeleton();
    if (banners == null || banners.isEmpty) {
      return WelcomeBannerCard(onTap: () => context.go(AppRoutes.restaurants));
    }
    return PromoCarousel(
      banners: banners,
      onOpen: (banner) => _open(context, banner),
    );
  }
}

/// The delivery address, or "Hello, Guest", and the bell.
class _TopRow extends ConsumerWidget {
  const _TopRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(authControllerProvider).isLoggedIn;

    return Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(
          Icons.location_on_rounded,
          color: context.accentColor,
          size: AppSpacing.iconXl,
        ),
        Expanded(
          child: isLoggedIn ? const DeliverToButton() : const _GuestGreeting(),
        ),
        const _OffersBell(),
      ],
    );
  }
}

class _GuestGreeting extends StatelessWidget {
  const _GuestGreeting();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${AppStrings.hello}, ${AppStrings.guest}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleLarge(color: context.onHeaderColor),
        ),
        Text(
          AppStrings.homeHeading,
          maxLines: 2, // needed on narrow phones
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmall(color: context.onHeaderMutedColor),
        ),
      ],
    );
  }
}

/// Opens Offers & news. A red dot when there is an offer the user hasn't
/// seen yet.
class _OffersBell extends ConsumerWidget {
  const _OffersBell();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasNew = ref.watch(hasNewOfferProvider);

    return Semantics(
      value: hasNew ? AppStrings.newOffers : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The shadow of the round button (40 wide), which is smaller than
          // the place to tap.
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: context.cardShadow,
            ),
            child: const SizedBox.square(dimension: 40),
          ),
          IconButton(
            tooltip: AppStrings.offersAndNews,
            onPressed: () => context.push(AppRoutes.offers),
            style: IconButton.styleFrom(
              backgroundColor: context.cardColor,
              foregroundColor: context.onHeaderColor,
            ),
            icon: Badge(
              isLabelVisible: hasNew,
              smallSize: AppSpacing.sm,
              backgroundColor: context.accentColor,
              child: const Icon(Icons.notifications_none_rounded),
            ),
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
    // At night a step above the page, with a rose line: part of the theme,
    // not a white bar.
    final shape = StadiumBorder(
      side: BorderSide(
        color: context.isDark
            ? context.accentColor.withAlpha(46)
            : context.borderColor,
      ),
    );

    return Semantics(
      button: true,
      label: AppStrings.searchHint,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: context.cardShadow),
        child: Material(
          color: context.surfaceColor,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.go(AppRoutes.restaurants),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.inputHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: context.textSecondaryColor,
                    ),
                    Expanded(
                      child: Text(
                        AppStrings.searchHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodyMedium(
                          color: context.textSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
