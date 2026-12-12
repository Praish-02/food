import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/guard_request.dart';
import 'address.dart';

/// Everything the app can ask Django about the user's addresses.
/// Needs a login. Every method throws [ApiException] on failure.
class AddressRepository {
  AddressRepository(this._dio);

  final Dio _dio;

  /// The default address first, then the newest.
  Future<List<Address>> getAddresses() => guardRequest(() async {
        final res = await _dio.get<List<dynamic>>(ApiEndpoints.addresses);
        return [
          for (final address in res.data!)
            Address.fromJson(address as Map<String, dynamic>),
        ];
      });

  /// Adds the address, or changes it when it already has an id.
  /// Gives back what Django saved, with the id.
  Future<Address> save(Address address) => guardRequest(() async {
        final id = address.id;
        final data = address.toJson();
        final res = id == null
            ? await _dio.post<Map<String, dynamic>>(
                ApiEndpoints.addresses,
                data: data,
              )
            : await _dio.patch<Map<String, dynamic>>(
                ApiEndpoints.address(id),
                data: data,
              );
        return Address.fromJson(res.data!);
      });

  /// Django switches the old default off.
  Future<void> makeDefault(int id) => guardRequest(
        () => _dio.patch<dynamic>(
          ApiEndpoints.address(id),
          data: {'is_default': true},
        ),
      );

  Future<void> delete(int id) =>
      guardRequest(() => _dio.delete<dynamic>(ApiEndpoints.address(id)));
}

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(ref.watch(dioProvider));
});
