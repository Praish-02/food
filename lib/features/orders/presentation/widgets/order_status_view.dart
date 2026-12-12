import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../data/order.dart';

/// How a status looks on the screen: `order.status.text`.
extension OrderStatusView on OrderStatus {
  String get text => switch (this) {
        OrderStatus.placed => AppStrings.statusPlaced,
        OrderStatus.accepted => AppStrings.statusAccepted,
        OrderStatus.preparing => AppStrings.statusPreparing,
        OrderStatus.onTheWay => AppStrings.statusOnTheWay,
        OrderStatus.delivered => AppStrings.statusDelivered,
        OrderStatus.cancelled => AppStrings.statusCancelled,
        OrderStatus.unknown => AppStrings.statusUnknown,
      };

  /// What it means for the user.
  String get explanation => switch (this) {
        OrderStatus.placed => AppStrings.statusPlacedInfo,
        OrderStatus.accepted => AppStrings.statusAcceptedInfo,
        OrderStatus.preparing => AppStrings.statusPreparingInfo,
        OrderStatus.onTheWay => AppStrings.statusOnTheWayInfo,
        OrderStatus.delivered => AppStrings.statusDeliveredInfo,
        OrderStatus.cancelled => AppStrings.statusCancelledInfo,
        OrderStatus.unknown => AppStrings.statusUnknownInfo,
      };
}

/// The status as a small colored label.
class OrderStatusTag extends StatelessWidget {
  const OrderStatusTag(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) => switch (status) {
        OrderStatus.delivered =>
          AppTag(label: status.text, color: AppColors.success),
        OrderStatus.cancelled ||
        OrderStatus.unknown =>
          AppTag(label: status.text, color: AppColors.darkGrey),
        _ => AppTag(
            label: status.text,
            color: AppColors.highlight,
            textColor: AppColors.onHighlight,
          ),
      };
}
