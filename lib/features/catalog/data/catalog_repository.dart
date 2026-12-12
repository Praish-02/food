import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import 'category.dart';
import 'home_data.dart';
import 'paged_result.dart';
import 'restaurant.dart';
import 'restaurant_query.dart';

/// Everything the app can ask Django about restaurants and menus.
/// Works for guests too. Every method throws [ApiException] on failure.
class CatalogRepository {
  CatalogRepository(this._dio);

  final Dio _dio;

  Future<HomeData> getHome() => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.home);
        return HomeData.fromJson(res.data!);
      });

  Future<List<Category>> getCategories() => _guard(() async {
        final res = await _dio.get<List<dynamic>>(ApiEndpoints.categories);
        return [
          for (final category in res.data!)
            Category.fromJson(category as Map<String, dynamic>),
        ];
      });

  /// One page of restaurants. Cancel [cancelToken] to stop waiting for the
  /// answer, e.g. because the user typed another letter.
  Future<PagedResult<RestaurantSummary>> getRestaurants(
    RestaurantQuery query, {
    int page = 1,
    CancelToken? cancelToken,
  }) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          ApiEndpoints.restaurants,
          queryParameters: {
            ...query.toQueryParameters(),
            'page': page,
            'page_size': AppConfig.restaurantsPerPage,
          },
          cancelToken: cancelToken,
        );
        return PagedResult.fromJson(
          res.data!,
          page: page,
          itemFromJson: RestaurantSummary.fromJson,
        );
      });

  /// One restaurant with its menu. The error has statusCode 404 when the
  /// restaurant was removed or hidden.
  Future<RestaurantDetail> getRestaurant(int id) => _guard(() async {
        final res =
            await _dio.get<Map<String, dynamic>>(ApiEndpoints.restaurant(id));
        return RestaurantDetail.fromJson(res.data!);
      });

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    } on TypeError {
      // Django's answer didn't have the expected fields, for example because
      // the app is older than the server. Show an error instead of crashing.
      throw const ApiException(message: AppStrings.unexpectedResponse);
    }
  }
}

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return CatalogRepository(ref.watch(dioProvider));
});
