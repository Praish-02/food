import 'package:dio/dio.dart';

import '../constants/app_strings.dart';
import 'api_exception.dart';

/// Every repository sends its requests through this function, so that screens
/// only ever have to catch an [ApiException].
Future<T> guardRequest<T>(Future<T> Function() request) async {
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
