import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Stands in for Django in the tests. Plug it into a real Dio, so everything
/// except the network itself is tested.
///
/// [onRequest] decides the answer: use [json] or throw something.
class FakeServer implements HttpClientAdapter {
  FakeServer(this.onRequest);

  FutureOr<ResponseBody> Function(RequestOptions request) onRequest;

  /// Every request that was sent, oldest first.
  final List<RequestOptions> requests = [];

  /// A Dio that talks to this fake server.
  late final Dio dio = Dio(BaseOptions(baseUrl: 'http://test/api/v1'))
    ..httpClientAdapter = this;

  static ResponseBody json(Object? body, {int status = 200}) =>
      ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return onRequest(options);
  }

  @override
  void close({bool force = false}) {}
}
