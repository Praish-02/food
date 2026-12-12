import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../addresses/application/address_controller.dart';
import '../application/cart_check.dart';
import '../application/cart_controller.dart';
import '../data/cart.dart';
import 'widgets/cart_address.dart';
import 'widgets/cart_bill.dart';
import 'widgets/cart_item_tile.dart';
import 'widgets/cart_message.dart';
import 'widgets/checkout_bar.dart';

/// The Cart tab. Open to guests too: they only log in to check out.
class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final clear = await showAppDialog(
      context: context,
      title: AppStrings.clearCartTitle,
      message: AppStrings.clearCartMessage,
      confirmText: AppStrings.clearCart,
      cancelText: AppStrings.cancel,
      icon: Icons.delete_outline_rounded,
    );
    if (clear == true) ref.read(cartProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.cart),
        actions: [
          if (!cart.isEmpty)
            AppIconButton(
              icon: Icons.delete_outline_rounded,
              tooltip: AppStrings.clearCart,
              onPressed: () => _confirmClear(context, ref),
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              title: AppStrings.cartEmpty,
              subtitle: AppStrings.cartEmptySubtitle,
              icon: Icons.shopping_cart_outlined,
              actionText: AppStrings.browseRestaurants,
              onAction: () => context.go(AppRoutes.restaurants),
            )
          : Column(
              children: [
                Expanded(child: _CartContent(cart: cart)),
                const CheckoutBar(),
              ],
            ),
    );
  }
}

/// The restaurant, its dishes, the delivery address and the bill.
class _CartContent extends ConsumerWidget {
  const _CartContent({required this.cart});

  final Cart cart;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    // The address: only when it couldn't be loaded before.
    if (ref.read(addressesProvider).hasError) ref.invalidate(addressesProvider);
    ref.invalidate(cartCheckProvider);
    try {
      await ref.read(cartCheckProvider.future);
    } on ApiException catch (e) {
      // The old bill stays on the screen, so only show a short message.
      // Without an old bill, the bill itself shows what went wrong.
      if (context.mounted && ref.read(cartCheckProvider).hasValue) {
        context.showSnackBar(e.message, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cartProvider.notifier);
    final pricesChanged =
        ref.watch(cartCheckProvider).valueOrNull?.pricesChanged ?? false;
    void openRestaurant() =>
        context.push(AppRoutes.restaurant(cart.restaurantId!));

    return RefreshIndicator(
      onRefresh: () => _refresh(context, ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.paddingAllLg,
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.storefront_outlined,
                    color: context.accentTextColor,
                  ),
                  title: Text(
                    cart.restaurantName,
                    style: AppTextStyles.titleLarge(
                      color: context.textPrimaryColor,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: openRestaurant,
                ),
                for (final item in cart.items) ...[
                  const Divider(height: 1),
                  CartItemTile(
                    key: ValueKey(item.dish.id),
                    item: item,
                    onAdd: () => controller.add(
                      item.dish,
                      restaurantId: cart.restaurantId!,
                      restaurantName: cart.restaurantName,
                    ),
                    onRemove: () => controller.removeOne(item.dish),
                    onRemoveAll: () => controller.removeAll(item.dish),
                  ),
                ],
                const Divider(height: 1),
                TextButton.icon(
                  onPressed: openRestaurant,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(AppStrings.addMoreDishes),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const CartAddress(),
          const SizedBox(height: AppSpacing.lg),
          if (pricesChanged) ...[
            const CartMessage(AppStrings.pricesChanged),
            const SizedBox(height: AppSpacing.lg),
          ],
          const CartBill(),
        ],
      ),
    );
  }
}
