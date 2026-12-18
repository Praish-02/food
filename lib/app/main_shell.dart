import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/core.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/cart/application/cart_check.dart';
import '../features/cart/application/cart_controller.dart';
import '../features/cart/presentation/widgets/view_cart_bar.dart';
import 'routes.dart';

/// The frame around the four main screens: the current tab + the bottom bar.
/// Each tab remembers its own state while the user is on another one.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  // Must be in the same order as the branches in router.dart.
  static const _homeTab = 0;
  static const _searchTab = 1;
  static const _cartTab = 2;
  static const _profileTab = 3;

  StatefulNavigationShell get shell => widget.shell;

  @override
  void didUpdateWidget(MainShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The cart tab was opened: look up the current prices again.
    if (shell.currentIndex == _cartTab &&
        oldWidget.shell.currentIndex != _cartTab) {
      ref.invalidate(cartCheckProvider);
    }
  }

  void _openTab(int index) {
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
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider).itemCount;
    final tab = shell.currentIndex;

    return PopScope(
      // Back on another tab goes to Home first. Back on Home leaves the app.
      canPop: shell.currentIndex == _homeTab,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(_homeTab);
      },
      child: Scaffold(
        body: shell,
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tab == _homeTab || tab == _searchTab) const ViewCartBar(),
            _BarSurface(
              child: _LineAboveTab(
                index: shell.currentIndex,
                tabCount: 4,
                child: BottomNavigationBar(
                  currentIndex: shell.currentIndex,
                  onTap: _openTab,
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
                        backgroundColor: context.accentColor,
                        textColor: context.onAccentColor,
                        child: const Icon(Icons.shopping_cart_outlined),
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
            ),
          ],
        ),
      ),
    );
  }
}

/// A thin line above the bar, and by day a soft shadow that lifts it off the
/// page.
class _BarSurface extends StatelessWidget {
  const _BarSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border(top: BorderSide(color: context.borderColor)),
        boxShadow: context.isDark ? AppShadows.barDark : AppShadows.barLight,
      ),
      child: child,
    );
  }
}

/// Draws a line above the current tab. It slides along to the next one.
class _LineAboveTab extends StatelessWidget {
  const _LineAboveTab({
    required this.index,
    required this.tabCount,
    required this.child,
  });

  final int index;
  final int tabCount;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedAlign(
            // -1 is the first tab, 1 is the last one.
            alignment: Alignment(index * 2 / (tabCount - 1) - 1, 0),
            duration: AppSpacing.durationMedium,
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / tabCount,
              child: Container(
                height: AppSpacing.tabLineHeight,
                margin: AppSpacing.paddingHorizontalXl,
                color: context.accentColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
