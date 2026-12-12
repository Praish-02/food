import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/core.dart';
import '../../../../shared/shared.dart';
import '../../../addresses/application/address_controller.dart';
import '../../../addresses/application/delivery_address.dart';
import '../../../addresses/data/address.dart';
import '../../../addresses/presentation/change_delivery_address.dart';
import '../../../addresses/presentation/widgets/address_label_view.dart';
import '../../../auth/application/auth_controller.dart';
import 'cart_message.dart';

/// Where the food goes. Guests are asked to log in first.
class CartAddress extends ConsumerWidget {
  const CartAddress({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn =
        ref.watch(authControllerProvider.select((auth) => auth.isLoggedIn));
    final address = ref.watch(deliveryAddressProvider);
    void change() => changeDeliveryAddress(context, ref);

    return Card(
      child: Padding(
        padding: AppSpacing.paddingAllLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    AppStrings.deliveryAddress,
                    style: AppTextStyles.titleLarge(
                      color: context.textPrimaryColor,
                    ),
                  ),
                ),
                if (address.valueOrNull != null)
                  TextButton(
                    onPressed: change,
                    child: const Text(AppStrings.changeAddress),
                  ),
              ],
            ),
            if (!isLoggedIn)
              _Question(
                text: AppStrings.loginForAddress,
                buttonText: AppStrings.logIn,
                // push, so that back returns to the cart.
                onPressed: () =>
                    context.push(AppRoutes.loginThen(AppRoutes.cart)),
              )
            else
              switch (address) {
                AsyncData(value: final address?) =>
                  _AddressDetails(address: address),
                AsyncData() => _Question(
                    text: AppStrings.noAddressesSubtitle,
                    buttonText: AppStrings.addAddress,
                    onPressed: change,
                  ),
                AsyncValue(hasError: true, isLoading: false, :final error) =>
                  _Question(
                    text: error is ApiException
                        ? error.message
                        : AppStrings.somethingWentWrong,
                    buttonText: AppStrings.retry,
                    onPressed: () => ref.invalidate(addressesProvider),
                  ),
                _ => const ShimmerLoader(
                    child: ShimmerBox(
                      width: double.infinity,
                      height: AppSpacing.massive,
                    ),
                  ),
              },
          ],
        ),
      ),
    );
  }
}

class _AddressDetails extends StatelessWidget {
  const _AddressDetails({required this.address});

  final Address address;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Icon(address.label.icon, color: context.accentTextColor),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                address.label.text,
                style: AppTextStyles.titleMedium(
                  color: context.textPrimaryColor,
                ),
              ),
              Text(
                address.oneLine,
                style: AppTextStyles.bodyMedium(
                  color: context.textSecondaryColor,
                ),
              ),
              Text(
                '${address.contactName} • ${formatPhone(address.contactPhone)}',
                style: AppTextStyles.bodyMedium(
                  color: context.textSecondaryColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A short text, and the button that solves it.
class _Question extends StatelessWidget {
  const _Question({
    required this.text,
    required this.buttonText,
    required this.onPressed,
  });

  final String text;
  final String buttonText;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CartMessage(text),
        TextButton(onPressed: onPressed, child: Text(buttonText)),
      ],
    );
  }
}
