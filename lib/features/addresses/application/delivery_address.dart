import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/address.dart';
import 'address_controller.dart';

/// Where the food goes: the address the user picked, otherwise the default one.
/// Null when there are no addresses. Home and the cart both use this.
final deliveryAddressProvider = Provider<AsyncValue<Address?>>((ref) {
  final addresses = ref.watch(addressesProvider);
  final chosenId = ref.watch(chosenAddressIdProvider);

  final list = addresses.valueOrNull ?? const <Address>[];
  final chosen = list.where((address) => address.id == chosenId).firstOrNull;
  if (chosenId != null && chosen == null && addresses.isLoading) {
    // Just added: the list with the new address is still on its way.
    return const AsyncLoading();
  }
  // Django puts the default address first.
  return addresses.whenData((list) => chosen ?? list.firstOrNull);
});
