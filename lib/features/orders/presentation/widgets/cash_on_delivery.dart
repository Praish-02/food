import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';

/// The only way to pay for now.
class CashOnDelivery extends StatelessWidget {
  const CashOnDelivery({super.key});

  @override
  Widget build(BuildContext context) {
    return TitledCard(
      title: AppStrings.paymentMethod,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Icon(Icons.payments_outlined, color: context.accentTextColor),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xs,
                children: [
                  Text(
                    AppStrings.cashOnDelivery,
                    style: AppTextStyles.titleMedium(
                      color: context.textPrimaryColor,
                    ),
                  ),
                  Text(
                    AppStrings.cashOnDeliveryInfo,
                    style: AppTextStyles.bodyMedium(
                      color: context.textSecondaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
