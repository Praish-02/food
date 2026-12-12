import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../../addresses/application/delivery_address.dart';
import '../../cart/application/cart_check.dart';
import '../../cart/application/cart_controller.dart';
import '../../cart/presentation/widgets/cart_address.dart';
import '../../cart/presentation/widgets/cart_bill.dart';
import '../../cart/presentation/widgets/cart_message.dart';
import '../application/checkout_controller.dart';
import 'widgets/cash_on_delivery.dart';
import 'widgets/ordered_dish.dart';

/// Cart → Checkout: the last look before ordering.
/// Protected: guests are sent to login first.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  /// Why the last try didn't work. Stays visible until the next one.
  String? _error;

  Future<void> _placeOrder(int addressId, double total) async {
    if (ref.read(checkoutProvider)) return; // a fast double tap
    setState(() => _error = null);
    try {
      final order = await ref
          .read(checkoutProvider.notifier)
          .placeOrder(addressId: addressId, expectedTotal: total);
      if (!mounted) return;
      // Home goes below it, so that back doesn't return to the empty cart.
      final router = GoRouter.of(context);
      router.go(AppRoutes.home);
      router.push(AppRoutes.orderPlaced(order.id));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final check = ref.watch(cartCheckProvider);
    final address = ref.watch(deliveryAddressProvider).valueOrNull;
    final isBusy = ref.watch(checkoutProvider);

    if (cart.isEmpty) {
      // For a moment after ordering, while the next screen slides in.
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.checkout)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final deliveryFee = check.valueOrNull?.restaurant.deliveryFee;
    final total = cart.itemTotal + (deliveryFee ?? 0);
    final problem = check.valueOrNull?.problemWith(cart);
    final message = problem ?? _error;

    return PopScope(
      // Stay until Django has answered, or the user wouldn't know if the
      // order went through.
      canPop: !isBusy,
      child: Scaffold(
        appBar: AppBar(title: const Text(AppStrings.checkout)),
        body: AbsorbPointer(
          absorbing: isBusy,
          child: ListView(
            padding: AppSpacing.paddingAllLg,
            children: [
              const CartAddress(),
              const SizedBox(height: AppSpacing.lg),
              TitledCard(
                title: cart.restaurantName,
                actionText: AppStrings.edit,
                onAction: () => context.pop(), // back to the cart
                children: [
                  for (final item in cart.items)
                    OrderedDish(
                      name: item.dish.name,
                      isVeg: item.dish.isVeg,
                      quantity: item.quantity,
                      total: item.total,
                      isSoldOut: !item.dish.isAvailable,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const CashOnDelivery(),
              const SizedBox(height: AppSpacing.lg),
              const CartBill(),
            ],
          ),
        ),
        bottomNavigationBar: Material(
          color: context.cardColor,
          elevation: AppSpacing.elevationLg,
          child: SafeArea(
            child: Padding(
              padding: AppSpacing.paddingAllLg,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.md,
                children: [
                  if (message != null) CartMessage(message),
                  PrimaryButton(
                    text: deliveryFee == null
                        ? AppStrings.placeOrder
                        : '${AppStrings.placeOrder} • ${formatPrice(total)}',
                    isLoading: isBusy,
                    // Off until the address and the final price are known.
                    isEnabled: address != null &&
                        deliveryFee != null &&
                        !check.isLoading &&
                        problem == null,
                    onPressed: () => _placeOrder(address!.id!, total),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
