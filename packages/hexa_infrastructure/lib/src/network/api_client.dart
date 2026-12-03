import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';

import 'problem_json_mapper.dart';

/// Sends one request to the HexaBlock API and turns an HTTP-client error
/// into an [AppFailure] (BR-003-5). Shared by the network adapters and not
/// exported.
///
/// Only [DioException] becomes a failure: any other exception is a defect
/// and propagates (BR-003-9).
final class ApiClient {
  ApiClient({
    required this._dio,
    required Uri baseUrl,
    this._mapper = const ProblemJsonMapper(),
  }) : _root = _withTrailingSlash(baseUrl);

  final Dio _dio;
  final Uri _root;
  final ProblemJsonMapper _mapper;

  /// Sends [method] to [path] under the base URL with the JSON [body], the
  /// [query] parameters and, when [token] is given, a Bearer authorization.
  /// Returns the decoded answer.
  Future<Result<Object?, AppFailure>> send(
    String method,
    String path, {
    Map<String, Object>? body,
    Map<String, String> query = const {},
    String? token,
  }) async {
    final address = _root.resolve(path);
    try {
      final response = await _dio.requestUri<Object?>(
        query.isEmpty ? address : address.replace(queryParameters: query),
        data: body,
        options: Options(
          method: method,
          contentType: body == null ? null : Headers.jsonContentType,
          responseType: ResponseType.json,
          headers: {if (token != null) 'Authorization': 'Bearer $token'},
        ),
      );
      return Success(response.data);
    } on DioException catch (error) {
      return Failure(_mapper.toFailure(error));
    }
  }

  /// `Uri.resolve` drops the last path segment of a base without a trailing
  /// slash, so `/v1` would be lost (BR-003-8).
  static Uri _withTrailingSlash(Uri baseUrl) => baseUrl.path.endsWith('/')
      ? baseUrl
      : baseUrl.replace(path: '${baseUrl.path}/');
}
