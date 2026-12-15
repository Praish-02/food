import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../addresses/presentation/widgets/deliver_to_button.dart';
import '../../../auth/application/auth_controller.dart';
import '../../../cart/application/cart_controller.dart';
import '../../../catalog/data/restaurant_query.dart';
import '../../../restaurant/presentation/widgets/sort_sheet.dart';

/// The dark top of Home. Stays in place while the rest scrolls.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppHeader(
      roundedBottom: true,
      // A little higher than other headers.
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Column(
        spacing: AppSpacing.md,
        children: [
          _GreetingRow(),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(child: _SearchBar()),
              _SortButton(),
            ],
          ),
        ],
      ),
    );
  }
}

/// The delivery address, or "Hello, Guest", and the buttons for light/dark, the
/// cart and the profile.
class _GreetingRow extends ConsumerWidget {
  const _GreetingRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    // Logged in, but started offline: the name isn't known yet.
    final name = auth.user?.name ?? '';

    return Row(
      spacing: AppSpacing.sm,
      children: [
        const Icon(
          Icons.delivery_dining_rounded,
          color: AppColors.highlight,
          size: AppSpacing.iconXl,
        ),
        Expanded(
          child: auth.isLoggedIn
              ? const DeliverToButton()
              : const _GuestGreeting(),
        ),
        // In a Row of their own, without space in between: that leaves more
        // room for the address.
        Row(
          children: [
            const _LightDarkButton(),
            AppIconButton(
              icon: Icons.shopping_cart_outlined,
              color: AppColors.onHeader,
              tooltip: AppStrings.cart,
              badgeCount: ref.watch(cartProvider).itemCount,
              onPressed: () => context.go(AppRoutes.cart),
            ),
            IconButton(
              tooltip: AppStrings.profile,
              padding: EdgeInsets.zero,
              // Guests log in first. push, so that back returns to Home.
              onPressed: () => auth.isLoggedIn
                  ? context.go(AppRoutes.profile)
                  : context.push(AppRoutes.loginThen(AppRoutes.profile)),
              icon: _Avatar(name: name),
            ),
          ],
        ),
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
          style: AppTextStyles.titleLarge(color: AppColors.onHeader),
        ),
        Text(
          AppStrings.homeHeading,
          maxLines: 2, // needed on narrow phones
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.bodySmall(color: AppColors.onHeaderMuted),
        ),
      ],
    );
  }
}

/// A moon in light mode, a sun in dark mode. Tapping it switches.
class _LightDarkButton extends ConsumerWidget {
  const _LightDarkButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDark;

    return AppIconButton(
      icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      color: AppColors.onHeader,
      tooltip: isDark ? AppStrings.useLightMode : AppStrings.useDarkMode,
      onPressed: () => ref
          .read(themeModeProvider.notifier)
          .choose(isDark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}

/// A circle with the first letter of the name, or a person without a name.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: AppSpacing.avatarSm / 2,
      backgroundColor: context.accentColor,
      child: name.isEmpty
          ? Icon(
              Icons.person_rounded,
              size: AppSpacing.iconMd,
              color: context.onAccentColor,
            )
          : Text(
              name.characters.first.toUpperCase(),
              style: AppTextStyles.labelLarge(color: context.onAccentColor),
            ),
    );
  }
}

/// Looks like a text field, but only opens the Search tab.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    return Semantics(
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
    );
  }
}

/// Asks for a sort order and opens the Search tab with it.
class _SortButton extends StatelessWidget {
  const _SortButton();

  Future<void> _sort(BuildContext context) async {
    final ordering = await showSortSheet(
      context,
      selected: RestaurantOrdering.standard,
    );
    if (ordering != null && context.mounted) {
      context.go(AppRoutes.restaurantsWith(RestaurantQuery(ordering: ordering)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => _sort(context),
      tooltip: AppStrings.sort,
      icon: const Icon(Icons.tune_rounded),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(kMinInteractiveDimension),
        backgroundColor: context.cardColor,
        foregroundColor: context.textPrimaryColor,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusMd,
        ),
      ),
    );
  }
}
