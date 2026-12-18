import 'package:dio/dio.dart';

import '../constants/app_strings.dart';

/// The one error type every API call throws, so screens only need [message].
///
/// Django answers errors as {"detail": "...", "code": "...", "retry_after": 30},
/// and form errors as {"phone": ["Enter a valid 10-digit Indian mobile number."]}.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.retryAfter,
  });

  factory ApiException.fromDio(DioException e) {
    final res = e.response;
    if (res == null) {
      return ApiException(
        message: switch (e.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout =>
            'The server took too long to respond. Please try again.',
          _ => 'Could not reach the server. Check your internet connection.',
        },
      );
    }

    final data = res.data;
    final body = data is Map ? data : const {};
    final retryAfter = body['retry_after'];
    return ApiException(
      // For a 401, Django only says something technical about a token.
      message: res.statusCode == 401
          ? AppStrings.loginExpired
          : _messageFrom(body) ?? _messageFor(res.statusCode),
      statusCode: res.statusCode,
      code: body['code']?.toString(),
      retryAfter: retryAfter is int
          ? retryAfter
          : int.tryParse(res.headers.value('retry-after') ?? ''),
    );
  }

  /// Text that can be shown to the user as-is.
  final String message;

  /// HTTP status, or null when Django could not be reached at all.
  final int? statusCode;

  /// Django's error code: cooldown, invalid_otp, expired, locked, ...
  final String? code;

  /// Seconds to wait before trying again (for the OTP resend timer).
  final int? retryAfter;

  bool get isNetworkError => statusCode == null;
  bool get isUnauthorized => statusCode == 401;

  /// Django, or the host in front of it, has a problem: not the phone.
  bool get isServerError => (statusCode ?? 0) >= 500;

  /// When Django sent no text of its own, e.g. the host's "Bad Gateway" page.
  static String _messageFor(int? status) => switch (status) {
        502 || 503 || 504 => AppStrings.serverUnavailable(status!),
        final int code when code >= 500 => AppStrings.serverError(code),
        _ => 'Something went wrong (${status ?? '?'}).',
      };

  static String? _messageFrom(Map<dynamic, dynamic> body) {
    final detail = body['detail'];
    if (detail is String) return detail;
    for (final value in body.values) {
      if (value is List && value.isNotEmpty) return value.first.toString();
      if (value is String) return value;
    }
    return null;
  }

  @override
  String toString() => 'ApiException($statusCode, $code): $message';
}
