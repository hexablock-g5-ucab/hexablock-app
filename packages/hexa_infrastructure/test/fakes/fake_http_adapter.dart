import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// One request as it reached the transport.
final class RecordedRequest {
  RecordedRequest(this.method, this.url, this.headers, this.body);

  final String method;

  final Uri url;

  /// Header names in lower case.
  final Map<String, String> headers;

  /// The decoded JSON body, or `null` when the request had none.
  final Object? body;
}

/// A scripted transport for [Dio]: it never opens a socket. Each request is
/// recorded and answered by the next scripted reply, in order.
final class FakeHttpAdapter implements HttpClientAdapter {
  final List<RecordedRequest> requests = [];

  final List<Future<ResponseBody> Function(RequestOptions)> _replies = [];

  void replyWithJson(
    int status,
    Object body, {
    String contentType = 'application/json',
  }) => replyWithText(status, jsonEncode(body), contentType: contentType);

  void replyWithText(int status, String text, {required String contentType}) {
    _replies.add(
      (_) async => ResponseBody.fromString(
        text,
        status,
        headers: {
          Headers.contentTypeHeader: [contentType],
        },
      ),
    );
  }

  /// Fails the request at the transport, as a timeout or a lost connection
  /// would.
  void failWith(DioExceptionType type) {
    _replies.add(
      (options) async =>
          throw DioException(requestOptions: options, type: type),
    );
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = requestStream == null
        ? const <int>[]
        : await requestStream.expand((chunk) => chunk).toList();
    requests.add(
      RecordedRequest(options.method, options.uri, {
        for (final header in options.headers.entries)
          header.key.toLowerCase(): '${header.value}',
      }, bytes.isEmpty ? null : jsonDecode(utf8.decode(bytes))),
    );
    if (_replies.isEmpty) {
      throw StateError('The test scripted no reply for ${options.uri}');
    }
    return _replies.removeAt(0)(options);
  }

  @override
  void close({bool force = false}) {}
}
