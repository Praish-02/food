import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/guard_request.dart';

/// What the feedback is about. The names are Django's values.
enum FeedbackKind { suggestion, problem, compliment, other }

/// Sends feedback to Django, where admins read it in the admin panel.
class FeedbackRepository {
  FeedbackRepository(this._dio);

  final Dio _dio;

  /// Throws [ApiException], e.g. after too many in one hour.
  Future<void> send({
    required FeedbackKind kind,
    required String message,
    int? stars,
    String appVersion = '',
  }) =>
      guardRequest(() async {
        await _dio.post<dynamic>(
          ApiEndpoints.feedback,
          data: {
            'kind': kind.name,
            'stars': ?stars,
            'message': message,
            // So that a problem can be found: which app, on which phone.
            'app_version': appVersion,
            'platform': defaultTargetPlatform.name,
          },
        );
      });
}

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return FeedbackRepository(ref.watch(dioProvider));
});
