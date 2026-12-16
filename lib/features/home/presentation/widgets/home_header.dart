import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../addresses/presentation/widgets/deliver_to_button.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../notifications/application/offers_providers.dart';

/// The top of Home: the address and the bell, the big heading with a picture,
/// and the search bar. Pink (at night charcoal), fading into the page. Scrolls
/// away with the rest.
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
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [_TopRow(), _Heading(), _SearchBar()],
        ),
      ),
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
      child: IconButton(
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
    );
  }
}

/// "Delicious Food, Delivered **Fast**", with food on the right that goes
/// over the edge of the screen.
class _Heading extends StatelessWidget {
  const _Heading();

  @override
  Widget build(BuildContext context) {
    const title = AppStrings.homeTitle;
    final lastWord = title.lastIndexOf(' ') + 1;

    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: title.substring(0, lastWord)),
                TextSpan(
                  text: title.substring(lastWord),
                  style: TextStyle(color: context.accentTextColor),
                ),
              ],
            ),
            style: AppTextStyles.displayMedium(color: context.onHeaderColor),
          ),
        ),
        SizedBox(
          width: AppSpacing.homePictureRoom,
          height: AppSpacing.homePictureSize,
          child: OverflowBox(
            maxWidth: AppSpacing.homePictureSize,
            alignment: Alignment.centerLeft,
            child: SvgPicture.asset(
              'assets/images/banner_food.svg',
              width: AppSpacing.homePictureSize,
              height: AppSpacing.homePictureSize,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ],
    );
  }
}

/// Looks like a text field, but only opens the Search tab.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(side: BorderSide(color: context.borderColor));

    return Semantics(
      button: true,
      label: AppStrings.searchHint,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: shape, shadows: context.cardShadow),
        child: Material(
          color: context.cardColor,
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
