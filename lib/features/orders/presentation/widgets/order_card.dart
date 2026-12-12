import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../data/order.dart';
import 'order_status_view.dart';

/// One order in the list: the restaurant, the status, the dishes, the total.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final quiet = AppTextStyles.bodyMedium(color: context.textSecondaryColor);

    return PressableCard(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(
                    order.restaurantName,
                    style: AppTextStyles.titleLarge(
                      color: context.textPrimaryColor,
                    ),
                  ),
                ),
                OrderStatusTag(order.status),
              ],
            ),
            Text(
              [
                for (final item in order.items)
                  '${item.quantity} x ${item.name}',
              ].join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
            ),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(formatDateTime(order.createdAt), style: quiet),
                ),
                Text(
                  formatPrice(order.total),
                  style: AppTextStyles.price(color: context.priceColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
