import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'problem_json_mapper.dart';
import 'progress_wire.dart';

/// Adapter to the HexaBlock API for accounts (FR-015) and progress
/// (FR-016). The leaderboard joins it in a later increment.
///
/// The [Dio] instance and the base URL are injected; timeouts are set on the
/// instance by the composition root. Only [DioException] becomes a failure:
/// any other exception is a defect and propagates (BR-003-9).
final class DioApiGateway implements IAuthGateway, IProgressGateway {
  DioApiGateway({
    required this._dio,
    required Uri baseUrl,
    required this._session,
    this._mapper = const ProblemJsonMapper(),
  }) : _root = _withTrailingSlash(baseUrl);

  static const Failure<Never, AppFailure> _malformed = Failure(
    AppFailure(FailureKind.unavailable),
  );

  final Dio _dio;
  final Uri _root;
  final ISessionStore _session;
  final ProblemJsonMapper _mapper;

  @override
  Future<Result<Session, AppFailure>> login(LoginRequest request) async {
    final reply = await _send('POST', 'auth/login', {
      'email': request.email.value,
      'password': request.password,
    });
    return switch (reply) {
      Failure(:final error) => Failure(error),
      Success(value: {'accessToken': final String token})
          when token.isNotEmpty =>
        Success(Session(token)),
      Success() => _malformed,
    };
  }

  @override
  Future<Result<Unit, AppFailure>> register(RegisterRequest request) async {
    final reply = await _send('POST', 'auth/register', {
      'email': request.email.value,
      'password': request.password,
      'displayName': request.displayName,
    });
    return switch (reply) {
      Failure(:final error) => Failure(error),
      // The profile in the body is not needed: registering signs no one in.
      Success() => const Success(Unit.value),
    };
  }

  @override
  Future<Result<Progress, AppFailure>> sync(Progress p) async {
    final body = ProgressWire.requestBody(p.data);
    if (body == null) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    final String token;
    switch (await _session.read()) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: None()):
        return const Failure(AppFailure(FailureKind.unauthorized));
      case Success(value: Some(:final value)):
        token = value.accessToken;
    }
    final reply = await _send(
      'PUT',
      'progress/${Uri.encodeComponent(p.gameId.value)}',
      body,
      token: token,
    );
    return switch (reply) {
      Failure(:final error) => Failure(error),
      Success(:final value) => switch (ProgressWire.fromResponse(
        value,
        p.gameId,
      )) {
        Some(value: final merged) => Success(merged),
        None() => _malformed,
      },
    };
  }

  Future<Result<Object?, AppFailure>> _send(
    String method,
    String path,
    Map<String, Object> body, {
    String? token,
  }) async {
    try {
      final response = await _dio.requestUri<Object?>(
        _root.resolve(path),
        data: body,
        options: Options(
          method: method,
          contentType: Headers.jsonContentType,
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
