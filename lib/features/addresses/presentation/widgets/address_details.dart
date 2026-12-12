import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../data/address.dart';
import 'address_label_view.dart';

/// Where the food goes and who the rider calls. Used for a saved address and
/// for the address in an order.
class AddressDetails extends StatelessWidget {
  const AddressDetails({
    super.key,
    required this.label,
    required this.address,
    required this.contactName,
    required this.contactPhone,
  });

  final AddressLabel label;

  /// On one line.
  final String address;
  final String contactName;
  final String contactPhone;

  @override
  Widget build(BuildContext context) {
    final quiet = AppTextStyles.bodyMedium(color: context.textSecondaryColor);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Icon(label.icon, color: context.accentTextColor),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                label.text,
                style: AppTextStyles.titleMedium(
                  color: context.textPrimaryColor,
                ),
              ),
              Text(address, style: quiet),
              Text(
                '$contactName • ${formatPhone(contactPhone)}',
                style: quiet,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
