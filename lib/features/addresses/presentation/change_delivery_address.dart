import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/core.dart';
import '../../../shared/shared.dart';
import '../application/address_controller.dart';
import '../application/delivery_address.dart';
import 'widgets/address_label_view.dart';

/// Lets the user pick the delivery address, or add a new one.
/// Only for logged-in users.
Future<void> changeDeliveryAddress(BuildContext context, WidgetRef ref) async {
  // Without any address there is nothing to pick: go to the form right away.
  final hasNone = switch (ref.read(addressesProvider)) {
    AsyncData(value: final list) => list.isEmpty,
    _ => false, // not known yet
  };
  final wantsNew = hasNone ||
      (await showAppBottomSheet<bool>(
            context: context,
            builder: (_) => const _AddressSheet(),
          ) ??
          false);
  if (!wantsNew || !context.mounted) return;

  // The form gives back the id of the new address.
  final newId = await context.push<int>(AppRoutes.addressForm);
  if (newId != null && context.mounted) {
    ref.read(chosenAddressIdProvider.notifier).state = newId;
  }
}

/// The saved addresses. Closes with `true` when the user wants to add one.
class _AddressSheet extends ConsumerWidget {
  const _AddressSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addresses = ref.watch(addressesProvider);
    final current = ref.watch(deliveryAddressProvider).valueOrNull;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SectionHeader(title: AppStrings.deliverTo),
            const SizedBox(height: AppSpacing.sm),
            ...switch (addresses) {
              AsyncValue(hasError: true, isLoading: false, :final error) => [
                  ErrorState.from(
                    error,
                    onRetry: () => ref.invalidate(addressesProvider),
                  ),
                ],
              AsyncData(value: final list) => [
                  for (final address in list)
                    ListTile(
                      leading: Icon(address.label.icon),
                      title: Text(address.label.text),
                      subtitle: Text(address.oneLine),
                      selected: address.id == current?.id,
                      selectedColor: context.accentTextColor,
                      trailing: address.id == current?.id
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () {
                        ref.read(chosenAddressIdProvider.notifier).state =
                            address.id;
                        Navigator.pop(context);
                      },
                    ),
                ],
              _ => const [
                  Padding(
                    padding: AppSpacing.paddingAllLg,
                    child: ShimmerLoader(
                      child: ShimmerBox(
                        width: double.infinity,
                        height: AppSpacing.massive,
                      ),
                    ),
                  ),
                ],
            },
            ListTile(
              leading: const Icon(Icons.add_rounded),
              title: const Text(AppStrings.addAddress),
              onTap: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
