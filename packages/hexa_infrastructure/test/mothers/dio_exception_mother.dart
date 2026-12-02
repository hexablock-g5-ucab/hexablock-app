import 'package:dio/dio.dart';

import 'http_reply_mother.dart';

/// Errors as the HTTP client reports them to the gateway.
class DioExceptionMother {
  static RequestOptions _request() => RequestOptions(path: '/auth/login');

  /// The server answered [status] with a problem+json body.
  static DioException problem(int status) => _badResponse(
    status,
    HttpReplyMother.problem(status),
    'application/problem+json',
  );

  /// The server answered [httpStatus], but the body claims [bodyStatus].
  static DioException problemClaiming({
    required int httpStatus,
    required int bodyStatus,
  }) => _badResponse(
    httpStatus,
    HttpReplyMother.problem(bodyStatus),
    'application/problem+json',
  );

  /// Something in front of the API answered [status] with an HTML page.
  static DioException page(int status) =>
      _badResponse(status, HttpReplyMother.page(), 'text/html');

  static DioException withoutBody(int status) =>
      _badResponse(status, null, 'text/plain');

  static DioException transport(DioExceptionType type) =>
      DioException(requestOptions: _request(), type: type);

  static DioException _badResponse(int status, Object? body, String type) {
    final request = _request();
    return DioException.badResponse(
      statusCode: status,
      requestOptions: request,
      response: Response<Object>(
        requestOptions: request,
        statusCode: status,
        data: body,
        headers: Headers.fromMap({
          Headers.contentTypeHeader: [type],
        }),
      ),
    );
  }
}
