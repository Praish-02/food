import 'package:flutter/material.dart';

import '../../core/core.dart';

/// One line of a bill: what it is on the left, the amount on the right.
class BillRow extends StatelessWidget {
  const BillRow({
    super.key,
    required this.label,
    required this.value,
    this.isTotal = false,
  });

  /// "Free" instead of ₹0.
  BillRow.deliveryFee(double fee, {super.key})
      : label = AppStrings.deliveryFee,
        value = fee > 0 ? formatPrice(fee) : AppStrings.free,
        isTotal = false;

  final String label;
  final String value;

  /// Larger, for the last line.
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
