import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/guard_request.dart';
import '../../../core/storage/token_storage.dart';
import 'app_user.dart';

/// Everything the app can ask Django about login and the user's profile.
/// Every method throws [ApiException] on failure.
class AuthRepository {
  AuthRepository(this._dio, this._storage);

  final Dio _dio;
  final TokenStorage _storage;

  /// Step 1 of login AND signup.
  Future<OtpSent> sendOtp(String phone) => guardRequest(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          ApiEndpoints.sendOtp,
          data: {'phone': phone},
        );
        final data = res.data ?? const {};
        return OtpSent(
          resendAfter:
              data['resend_after'] as int? ?? AppConfig.otpResendSeconds,
          // Django only sends it in dev mode; a release build ignores it anyway.
          devOtp: kDebugMode ? data['dev_otp'] as String? : null,
        );
      });

  /// Step 2. A new number is signed up here. Saves the tokens.
  Future<VerifyOtpResult> verifyOtp(String phone, String otp) =>
      guardRequest(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          ApiEndpoints.verifyOtp,
          data: {'phone': phone, 'otp': otp},
        );
        final data = res.data!;
        await _storage.save(
          access: data['access'] as String,
          refresh: data['refresh'] as String,
        );
        return VerifyOtpResult(
          isNewUser: data['is_new_user'] as bool,
          user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
        );
      });

  Future<AppUser> getMe() => guardRequest(() async {
        final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.userMe);
        return AppUser.fromJson(res.data!);
      });

  /// Changes only the fields that are passed. An empty email removes it.
  Future<AppUser> updateProfile({String? name, String? email}) =>
      guardRequest(() async {
        final res = await _dio.patch<Map<String, dynamic>>(
          ApiEndpoints.userMe,
          // `?value` leaves the key out when the value is null.
          data: {'name': ?name, 'email': ?email},
        );
        return AppUser.fromJson(res.data!);
      });

  /// Deletes the account at Django (also its addresses and phones), then
  /// forgets the tokens. Throws [ApiException], e.g. while an order is still
  /// open: then nothing is deleted.
  Future<void> deleteAccount() async {
    await guardRequest(() => _dio.delete<dynamic>(ApiEndpoints.userMe));
    await _storage.clear();
  }

  /// Asks Django to block the refresh token, then forgets both tokens.
  /// The local logout always happens, even when the phone is offline.
  Future<void> logout() async {
    final refresh = await _storage.readRefresh();
    try {
      if (refresh != null) {
        await _dio.post<dynamic>(
          ApiEndpoints.logout,
          data: {'refresh': refresh},
        );
      }
    } on DioException {
      // Ignored on purpose: the user is logged out on this phone either way.
    } finally {
      await _storage.clear();
    }
  }

  /// True when tokens are saved, i.e. the user doesn't need to log in again.
  Future<bool> hasSession() => _storage.hasSession();
}

class OtpSent {
  const OtpSent({required this.resendAfter, this.devOtp});

  /// Seconds until "Resend" may be tapped.
  final int resendAfter;

  /// DEV ONLY: the code itself, when Django runs with DEBUG=True.
  /// Always null in release builds.
  final String? devOtp;
}

class VerifyOtpResult {
  const VerifyOtpResult({required this.isNewUser, required this.user});

  /// True → show the profile screen (name, email) before home.
  final bool isNewUser;
  final AppUser user;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(dioProvider),
    ref.watch(tokenStorageProvider),
  );
});
