import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/presentation/add_to_cart.dart';
import '../../cart/presentation/widgets/view_cart_bar.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/data/menu_item.dart';
import '../../catalog/data/restaurant.dart';
import 'widgets/closed_banner.dart';
import 'widgets/menu_section.dart';
import 'widgets/restaurant_app_bar.dart';
import 'widgets/restaurant_back_button.dart';
import 'widgets/restaurant_detail_skeleton.dart';
import 'widgets/restaurant_info.dart';

/// One restaurant with its menu. Loads it, and shows the loading and error
/// states; [_RestaurantPage] shows the restaurant itself.
class RestaurantDetailScreen extends ConsumerWidget {
  const RestaurantDetailScreen({super.key, required this.restaurantId});

  final int restaurantId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = restaurantDetailProvider(restaurantId);
    final detail = ref.watch(provider);
    final data = detail.valueOrNull;

    if (data != null) return _RestaurantPage(detail: data);

    if (detail.isLoading) {
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: const RestaurantBackButton(),
        ),
        body: const RestaurantDetailSkeleton(),
      );
    }

    final error = detail.error;
    final isNotFound = error is ApiException && error.statusCode == 404;
    return Scaffold(
      appBar: AppBar(leading: const RestaurantBackButton()),
      body: isNotFound
          // Trying again won't help, so offer the way back instead.
          ? ErrorState(
              title: AppStrings.restaurantNotFound,
              icon: Icons.storefront_outlined,
              retryText: AppStrings.back,
              onRetry: () => goBackOrHome(context),
            )
          : ErrorState.from(error, onRetry: () => ref.invalidate(provider)),
    );
  }
}

class _RestaurantPage extends ConsumerStatefulWidget {
  const _RestaurantPage({required this.detail});

  final RestaurantDetail detail;

  @override
  ConsumerState<_RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends ConsumerState<_RestaurantPage>
    with SingleTickerProviderStateMixin {
  bool _vegOnly = false;

  /// Runs once, when the page appears: the restaurant's card and then the
  /// dishes on the screen come in one after the other. Dishes further down
  /// are simply there when the user scrolls to them.
  late final _entrance = AnimationController(
    vsync: this,
    duration: AppSpacing.durationSlow + AppSpacing.durationFast,
  )..forward();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Some people switch animations off in the settings of their phone.
    if (MediaQuery.disableAnimationsOf(context)) _entrance.value = 1;
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  void _add(MenuItem item) => addToCart(
        context,
        ref,
        item,
        restaurantId: widget.detail.summary.id,
        restaurantName: widget.detail.summary.name,
      );

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.detail.summary;
    final menu = widget.detail.menu;
    // Only useful when the menu has both kinds.
    final canFilterVeg =
        menu.any((item) => item.isVeg) && menu.any((item) => !item.isVeg);
    final sections = groupBySection(
      _vegOnly ? menu.where((item) => item.isVeg) : menu,
    );
    // From the whole menu, so that a section keeps its colour with "Veg only".
    final sectionOrder = groupBySection(menu).keys.toList();

    return Scaffold(
      bottomNavigationBar: restaurant.isOpen
          ? const SafeArea(top: false, child: ViewCartBar())
          : const ClosedBanner(),
      // Slivers are the parts of one scrolling page. Dishes are only built
      // when they are (almost) visible, so a long menu stays fast.
      body: CustomScrollView(
        slivers: [
          RestaurantAppBar(
            name: restaurant.name,
            coverImage: restaurant.coverImage,
            isOpen: restaurant.isOpen,
            tag: restaurant.tag,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.pagePadding,
              child: EntranceTransition(
                animation: _entrance,
                end: 0.5,
                child: RestaurantInfo(restaurant: restaurant),
              ),
            ),
          ),
          if (canFilterVeg)
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSpacing.cardMarginHorizontal,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilterChip(
                    label: const Text(AppStrings.vegOnly),
                    selected: _vegOnly,
                    onSelected: (on) => setState(() => _vegOnly = on),
                  ),
                ),
              ),
            ),
          if (menu.isEmpty)
            const SliverToBoxAdapter(
              child: EmptyState(
                title: AppStrings.menuEmpty,
                subtitle: AppStrings.menuEmptySubtitle,
                icon: Icons.restaurant_menu_rounded,
              ),
            ),
          // A small gap between the sections, which go from edge to edge.
          for (final MapEntry(key: title, value: items) in sections.entries)
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              sliver: MenuSection(
                title: title,
                colorIndex: sectionOrder.indexOf(title),
                items: items,
                entrance: _entrance,
                itemBuilder: (item) => _dish(item, restaurant.isOpen),
              ),
            ),
          // Keeps the last dish clear of the bottom of the phone.
          const SliverSafeArea(
            top: false,
            sliver: SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          ),
        ],
      ),
    );
  }

  Widget _dish(MenuItem item, bool isOpen) {
    return MenuItemRow(
      name: item.name,
      price: item.price,
      isVeg: item.isVeg,
      description: item.description,
      imageUrl: item.image,
      isBestseller: item.isBestseller,
      isAvailable: item.isAvailable,
      tag: item.tag,
      quantity: ref.watch(cartProvider).quantityOf(item.id),
      onAdd: isOpen ? () => _add(item) : null,
      onRemove: () => ref.read(cartProvider.notifier).removeOne(item),
    );
  }
}
