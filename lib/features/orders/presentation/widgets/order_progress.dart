import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../data/order.dart';
import 'order_status_view.dart';

/// All steps from "Placed" to "Delivered", with a check mark in front of the
/// ones that are done. The current step also says what it means.
class OrderProgress extends StatelessWidget {
  const OrderProgress(this.status, {super.key, this.cancelReason = ''});

  final OrderStatus status;

  /// Why the restaurant couldn't take the order, or empty.
  final String cancelReason;

  static const _steps = [
    OrderStatus.placed,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.onTheWay,
    OrderStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final current = _steps.indexOf(status);
    // Cancelled, or not known: there are no steps to show.
    if (current == -1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.md,
        children: [
          _Step(
            icon: Icons.info_outline_rounded,
            status: status,
            isDone: true,
            isCurrent: true,
          ),
          if (cancelReason.isNotEmpty)
            Text(
              '${AppStrings.rejectedInfo} $cancelReason',
              style: AppTextStyles.bodyMedium(color: context.textPrimaryColor),
            ),
        ],
      );
    }
    return Column(
      spacing: AppSpacing.md,
      children: [
        for (final (index, step) in _steps.indexed)
          _Step(
            icon: index <= current
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            status: step,
            isDone: index <= current,
            isCurrent: index == current,
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.icon,
    required this.status,
    required this.isDone,
    required this.isCurrent,
  });

  final IconData icon;
  final OrderStatus status;
  final bool isDone;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final quiet = context.textSecondaryColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Icon(icon, color: isDone ? context.accentTextColor : quiet),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status.text,
                style: isCurrent
                    ? AppTextStyles.titleMedium(color: context.textPrimaryColor)
                    : AppTextStyles.bodyLarge(
                        color: isDone ? context.textPrimaryColor : quiet,
                      ),
              ),
              if (isCurrent)
                Text(
                  status.explanation,
                  style: AppTextStyles.bodyMedium(color: quiet),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
