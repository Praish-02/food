import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/guard_request.dart';
import '../../cart/data/cart.dart';
import '../../catalog/data/paged_result.dart';
import 'order.dart';

/// Everything the app can ask Django about the user's orders.
/// Needs a login. Every method throws [ApiException] on failure.
class OrderRepository {
  OrderRepository(this._dio);

  final Dio _dio;

  /// Orders the dishes of [cart]. Sending the same [requestId] again gives
  /// back the first order, so trying again is always safe.
  ///
  /// The error has statusCode 409 when the order can't go through, for example
  /// because a dish is sold out or because the total isn't [expectedTotal].
  Future<Order> placeOrder({
    required Cart cart,
    required String requestId,
    required int addressId,
    required double expectedTotal,
  }) =>
      guardRequest(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          ApiEndpoints.orders,
          data: {
            'request_id': requestId,
            'address': addressId,
            'items': [
              for (final item in cart.items)
                {'menu_item': item.dish.id, 'quantity': item.quantity},
            ],
            'expected_total': expectedTotal.toStringAsFixed(2),
          },
        );
        return Order.fromJson(res.data!);
      });

  /// One page of my orders, the newest first.
  Future<PagedResult<Order>> getOrders({int page = 1}) =>
      guardRequest(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          ApiEndpoints.orders,
          queryParameters: {'page': page},
        );
        return PagedResult.fromJson(
          res.data!,
          page: page,
          itemFromJson: Order.fromJson,
        );
      });

  Future<Order> getOrder(int id) => guardRequest(() async {
        final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.order(id));
        return Order.fromJson(res.data!);
      });

  /// The error has statusCode 409 when the restaurant already accepted it.
  Future<void> cancel(int id) =>
      guardRequest(() => _dio.post<dynamic>(ApiEndpoints.cancelOrder(id)));
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(dioProvider));
});
