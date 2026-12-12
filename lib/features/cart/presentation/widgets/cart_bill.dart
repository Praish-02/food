import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../application/cart_check.dart';
import '../../application/cart_controller.dart';
import 'cart_message.dart';

/// Item total + delivery fee = grand total. The dishes are known right away;
/// the delivery fee has to come from Django.
class CartBill extends ConsumerWidget {
  const CartBill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemTotal = ref.watch(cartProvider).itemTotal;
    final check = ref.watch(cartCheckProvider);
    final restaurant = check.valueOrNull?.restaurant;

    return Card(
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.md,
          children: [
            _BillRow(
              label: AppStrings.itemTotal,
              value: formatPrice(itemTotal),
            ),
            if (restaurant != null) ...[
              _BillRow(
                label: AppStrings.deliveryFee,
                value: restaurant.deliveryFee > 0
                    ? formatPrice(restaurant.deliveryFee)
                    : AppStrings.free,
              ),
              const Divider(height: 1),
              _BillRow(
                label: AppStrings.grandTotal,
                value: formatPrice(itemTotal + restaurant.deliveryFee),
                isTotal: true,
              ),
            ] else if (check.isLoading)
              const ShimmerLoader(
                child: ShimmerBox(
                  width: double.infinity,
                  height: AppSpacing.huge,
                ),
              )
            else
              _CheckFailed(
                error: check.error,
                onRetry: () => ref.invalidate(cartCheckProvider),
              ),
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  final String label;
  final String value;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Text(
            label,
            style: isTotal
                ? AppTextStyles.titleLarge(color: context.textPrimaryColor)
                : AppTextStyles.bodyMedium(color: context.textSecondaryColor),
          ),
        ),
        Text(
          value,
          style: isTotal
              ? AppTextStyles.price(color: context.priceColor)
              : AppTextStyles.bodyMedium(color: context.textPrimaryColor),
        ),
      ],
    );
  }
}

/// Takes the place of the delivery fee when Django couldn't be reached.
class _CheckFailed extends StatelessWidget {
  const _CheckFailed({required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final apiError = error is ApiException ? error as ApiException : null;
    final isGone = apiError?.statusCode == 404;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CartMessage(
          isGone
              ? AppStrings.cartRestaurantGone
              : apiError?.message ?? AppStrings.somethingWentWrong,
        ),
        // Trying again won't bring a removed restaurant back.
        if (!isGone)
          TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
      ],
    );
  }
}
