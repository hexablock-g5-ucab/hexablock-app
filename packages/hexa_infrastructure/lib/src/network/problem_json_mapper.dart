import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';

/// Turns an HTTP-client error into the failure kind of UC-003 (BR-003-5).
///
/// The HTTP status alone decides. The body, problem+json or not, never
/// changes the kind, and its `detail` is not carried because it can repeat
/// what the player sent.
final class ProblemJsonMapper {
  const ProblemJsonMapper();

  AppFailure toFailure(DioException error) => AppFailure(switch (error.type) {
    DioExceptionType.badResponse => _kindOf(error.response?.statusCode),
    // Listed one by one, so a new kind in a dio upgrade fails to compile.
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate ||
    DioExceptionType.cancel ||
    DioExceptionType.unknown => FailureKind.unavailable,
  });

  static FailureKind _kindOf(int? status) => switch (status) {
    401 || 403 => FailureKind.unauthorized,
    409 => FailureKind.conflict,
    404 || 405 || 501 => FailureKind.unsupported,
    408 || 429 => FailureKind.unavailable,
    final int client when client >= 400 && client < 500 =>
      FailureKind.invalidInput,
    // 5xx, a redirect that was not followed, or no status at all.
    _ => FailureKind.unavailable,
  };
}
