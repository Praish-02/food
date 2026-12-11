import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_endpoints.dart';

/// Runs on every request the app sends:
/// 1. adds the `Authorization: Bearer <access token>` header when the user
///    is logged in;
/// 2. on a 401 (access token expired), gets new tokens once and repeats
///    the request, so screens never see the expiry.
///
/// It is a [QueuedInterceptor]: errors are handled one at a time. That
/// matters because Django ROTATES refresh tokens (each one works once).
/// If three expired requests refreshed at the same moment, two would use
/// an already-blocked token and the user would be logged out.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._storage, this._plainDio);

  final TokenStorage _storage;

  /// A Dio without this interceptor, for the refresh call and the retry,
  /// so they can't loop back into [onError].
  final Dio _plainDio;

  /// Endpoints that work without a token.
  static const _publicPaths = {
    ApiEndpoints.sendOtp,
    ApiEndpoints.verifyOtp,
    ApiEndpoints.refreshToken,
  };

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_publicPaths.contains(options.path)) {
      final access = await _storage.readAccess();
      if (access != null) options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _publicPaths.contains(options.path)) {
      return handler.next(err);
    }

    final refresh = await _storage.readRefresh();
    if (refresh == null) return handler.next(err);

    // While this request waited in the queue, an earlier one may already
    // have refreshed. Then just retry with the new token.
    final current = await _storage.readAccess();
    final alreadyRefreshed = current != null &&
        options.headers['Authorization'] != 'Bearer $current';

    if (!alreadyRefreshed) {
      try {
        await _refreshTokens(refresh);
      } on DioException catch (e) {
        // Django said no (refresh token expired or blocked): session is over.
        // No answer at all (network problem): keep the tokens, report that.
        if (e.response != null) {
          await _storage.clear();
          return handler.next(err);
        }
        return handler.next(e);
      }
    }

    try {
      options.headers['Authorization'] =
          'Bearer ${await _storage.readAccess()}';
      handler.resolve(await _plainDio.fetch<dynamic>(options));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<void> _refreshTokens(String refresh) async {
    final res = await _plainDio.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {'refresh': refresh},
    );
    final data = res.data!;
    await _storage.save(
      access: data['access'] as String,
      // Rotation: the old refresh token no longer works, keep the new one.
      refresh: data['refresh'] as String? ?? refresh,
    );
  }
}
