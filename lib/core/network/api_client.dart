import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

/// The ONE Dio the whole app uses to talk to Django.
/// Screens don't use it directly; they call repositories that read it.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(_baseOptions());
  dio.interceptors.add(
    AuthInterceptor(ref.watch(tokenStorageProvider), Dio(_baseOptions())),
  );
  if (kDebugMode) dio.interceptors.add(_RequestLogger());
  ref.onDispose(dio.close);
  return dio;
});

BaseOptions _baseOptions() => BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: const Duration(milliseconds: AppConfig.connectTimeout),
      receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeout),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    );

/// Debug builds only: prints one line per request in the flutter run console,
/// e.g. "GET http://.../api/v1/home/ -> 200".
///
/// Nothing else is printed, because headers and bodies can contain login
/// tokens. Use Swagger (/api/docs/) to look at Django's full answers.
class _RequestLogger extends Interceptor {
  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _log(response.requestOptions, '${response.statusCode}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // No status: Django was never reached, or the request was cancelled.
    _log(err.requestOptions, '${err.response?.statusCode ?? err.type.name}');
    handler.next(err);
  }

  void _log(RequestOptions request, String result) =>
      debugPrint('${request.method} ${request.uri} -> $result');
}
