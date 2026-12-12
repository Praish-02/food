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
  if (kDebugMode) {
    // Prints every request's address and status in the flutter run console.
    // Headers and bodies are left out: they can contain login tokens, and
    // Django's answers are long. Use Swagger (/api/docs/) to look at those.
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        responseHeader: false,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }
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
