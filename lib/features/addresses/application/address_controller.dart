import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_controller.dart';
import '../data/address.dart';
import '../data/address_repository.dart';

/// The saved addresses of the logged-in user. They live in Django, so they
/// are the same on every phone.
class AddressController extends AsyncNotifier<List<Address>> {
  @override
  Future<List<Address>> build() async {
    // Runs again after every login and logout, so that nobody gets the
    // addresses of the previous user.
    final isLoggedIn =
        ref.watch(authControllerProvider.select((auth) => auth.isLoggedIn));
    if (!isLoggedIn) return const [];
    return ref.watch(addressRepositoryProvider).getAddresses();
  }

  /// Adds the address, or changes it when it already has an id.
  Future<void> save(Address address) => _change((repo) => repo.save(address));

  Future<void> makeDefault(Address address) =>
      _change((repo) => repo.makeDefault(address.id!));

  Future<void> delete(Address address) =>
      _change((repo) => repo.delete(address.id!));

  /// Sends a change to Django and then loads the list again, because one
  /// change can touch two addresses (the new and the old default).
  /// Throws [ApiException] when the change didn't work.
  Future<void> _change(Future<void> Function(AddressRepository) send) async {
    try {
      await send(ref.read(addressRepositoryProvider));
    } on ApiException catch (e) {
      if (e.statusCode != 404) rethrow;
      // Already deleted, for example on another phone.
      ref.invalidateSelf();
      throw ApiException(
        message: AppStrings.addressGone,
        statusCode: e.statusCode,
      );
    }
    ref.invalidateSelf();
  }
}

/// To load the list again: `ref.invalidate(addressesProvider)`.
final addressesProvider =
    AsyncNotifierProvider<AddressController, List<Address>>(
  AddressController.new,
);
