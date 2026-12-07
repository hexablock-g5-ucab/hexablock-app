import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A scripted transport for [Dio]: it never opens a socket, so no test
/// reaches the deployed API. Each request is recorded with the options it
/// reached the transport with, and answered by the next scripted reply.
final class RecordingTransport implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  void Function()? onRequest;

  final List<ResponseBody> _replies = [];

  void replyWithJson(int status, Object body) => _replies.add(
    ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    ),
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    onRequest?.call();
    if (_replies.isEmpty) {
      throw StateError('The test scripted no reply for ${options.uri}');
    }
    return _replies.removeAt(0);
  }

  @override
  void close({bool force = false}) {}
}
