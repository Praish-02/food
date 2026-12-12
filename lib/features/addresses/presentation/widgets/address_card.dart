import 'package:flutter/material.dart';

import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../data/address.dart';
import 'address_label_view.dart';

/// One saved address with its buttons. Without a function, a button is off.
class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
  });

  final Address address;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onMakeDefault;

  @override
  Widget build(BuildContext context) {
    final normal = AppTextStyles.bodyMedium(color: context.textPrimaryColor);
    final quiet = AppTextStyles.bodyMedium(color: context.textSecondaryColor);
    final area = address.landmark.isEmpty
        ? address.area
        : '${address.area}, ${address.landmark}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xs, // the buttons already have some space around them
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(address.label.icon, color: context.accentTextColor),
                Expanded(
                  child: Text(
                    address.label.text,
                    style: AppTextStyles.titleLarge(
                      color: context.textPrimaryColor,
                    ),
                  ),
                ),
                if (address.isDefault)
                  const AppTag(
                    label: AppStrings.defaultAddress,
                    color: AppColors.highlight,
                    textColor: AppColors.onHighlight,
                  ),
              ],
            ),
            Text(address.house, style: normal),
            Text(area, style: normal),
            Text('${address.city} ${address.pincode}', style: normal),
            Text(
              '${address.contactName} • ${formatPhone(address.contactPhone)}',
              style: quiet,
            ),
            // Wrap: with large letters, a button moves to the next line.
            Wrap(
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text(AppStrings.edit),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text(AppStrings.delete),
                ),
                if (!address.isDefault)
                  TextButton.icon(
                    onPressed: onMakeDefault,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text(AppStrings.makeDefault),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
