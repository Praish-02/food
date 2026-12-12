import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/core.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/cart/application/cart_providers.dart';
import 'routes.dart';

/// The frame around the four main screens: the current tab + the bottom bar.
/// Each tab remembers its own state while the user is on another one.
class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  // Must be in the same order as the branches in router.dart.
  static const _homeTab = 0;
  static const _profileTab = 3;

  void _openTab(BuildContext context, WidgetRef ref, int index) {
    if (index == _profileTab && !ref.read(authControllerProvider).isLoggedIn) {
      // Guests log in first. push keeps the current tab underneath, so back
      // returns to it. After the login they land on the profile.
      context.push(AppRoutes.loginThen(AppRoutes.profile));
      return;
    }
    // Tapping the tab you are already on resets it (e.g. clears the filters).
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartItemCountProvider);

    return PopScope(
      // Back on another tab goes to Home first. Back on Home leaves the app.
      canPop: shell.currentIndex == _homeTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(_homeTab);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: shell.currentIndex,
          onTap: (index) => _openTab(context, ref, index),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: AppStrings.home,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              label: AppStrings.search,
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: cartCount > 0,
                label: Text('$cartCount'),
                backgroundColor: AppColors.highlight,
                textColor: AppColors.onHighlight,
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              label: AppStrings.cart,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: AppStrings.profile,
            ),
          ],
        ),
      ),
    );
  }
}
