import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/core.dart';
import '../../application/delivery_address.dart';
import '../change_delivery_address.dart';
import 'address_label_view.dart';

/// "Deliver to / Home • Flat 12 ▾" at the top of Home. Tapping it lets the
/// user pick another address. Only for logged-in users.
class DeliverToButton extends ConsumerWidget {
  const DeliverToButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final address = ref.watch(deliveryAddressProvider);
    final text = switch (address) {
      AsyncData(value: final address?) =>
        '${address.label.text} • ${address.house}',
      AsyncData() => AppStrings.addAddress,
      AsyncError() => AppStrings.chooseAddress, // and there they can retry
      _ => AppStrings.loading,
    };

    return Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => changeDeliveryAddress(context, ref),
          borderRadius: AppSpacing.borderRadiusSm,
          child: Padding(
            // Higher, so that it is easy to tap.
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.deliverTo,
                  style: AppTextStyles.bodySmall(
                    color: context.onHeaderMutedColor,
                  ),
                ),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleLarge(
                          color: context.onHeaderColor,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.onHeaderColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
