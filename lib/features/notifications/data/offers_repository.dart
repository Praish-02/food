import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/guard_request.dart';
import 'offer.dart';

/// The offers from Django. Guests get them too.
class OffersRepository {
  OffersRepository(this._dio);

  final Dio _dio;

  /// The latest ones, newest first. Throws [ApiException].
  Future<List<Offer>> latest() => guardRequest(() async {
        final response = await _dio.get<List<dynamic>>(ApiEndpoints.offers);
        return [
          for (final json in response.data!)
            Offer.fromJson(json as Map<String, dynamic>),
        ];
      });
}

final offersRepositoryProvider = Provider<OffersRepository>((ref) {
  return OffersRepository(ref.watch(dioProvider));
});
