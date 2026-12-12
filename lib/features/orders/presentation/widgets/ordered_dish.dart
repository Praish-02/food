import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';

/// "2 x Chilli Chicken Bowl ... ₹360". For the checkout and for an order.
class OrderedDish extends StatelessWidget {
  const OrderedDish({
    super.key,
    required this.name,
    required this.isVeg,
    required this.quantity,
    required this.total,
    this.isSoldOut = false,
  });

  final String name;
  final bool isVeg;
  final int quantity;
  final double total;
  final bool isSoldOut;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        VegIndicator(isVeg: isVeg),
        Expanded(
          child: Text(
            '$quantity x $name',
            style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
          ),
        ),
        if (isSoldOut)
          const AppTag(label: AppStrings.soldOut, color: AppColors.darkGrey)
        else
          Text(
            formatPrice(total),
            style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
          ),
      ],
    );
  }
}
