import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'api_client.dart';
import 'leaderboard_wire.dart';
import 'problem_json_mapper.dart';
import 'progress_wire.dart';

/// Adapter to the HexaBlock API for accounts (FR-015), progress (FR-016)
/// and the leaderboard (FR-017).
///
/// The [Dio] instance and the base URL are injected; timeouts are set on the
/// instance by the composition root. Only [DioException] becomes a failure:
/// any other exception is a defect and propagates (BR-003-9).
final class DioApiGateway
    implements IAuthGateway, IProgressGateway, ILeaderboardGateway {
  /// [leaderboardLimit] is how many ranked players [top] asks for (D1).
  /// [levelGames] are the games whose completed levels travel in the API's
  /// `levels` field (BR-003-12), and [now] dates those completions (D5).
  ///
  /// Throws an [ArgumentError] when [leaderboardLimit] is outside 1 to 100,
  /// the range the API accepts.
  DioApiGateway({
    required Dio dio,
    required Uri baseUrl,
    required this._session,
    ProblemJsonMapper mapper = const ProblemJsonMapper(),
    this._leaderboardLimit = 50,
    Iterable<GameId> levelGames = const [GameId('hexa-sort')],
    this._now = DateTime.now,
  }) : _api = ApiClient(dio: dio, baseUrl: baseUrl, mapper: mapper),
       _levelGames = Set.unmodifiable(levelGames) {
    if (_leaderboardLimit < 1 || _leaderboardLimit > 100) {
      throw ArgumentError.value(
        _leaderboardLimit,
        'leaderboardLimit',
        'must be from 1 to 100',
      );
    }
  }

  static const Failure<Never, AppFailure> _malformed = Failure(
    AppFailure(FailureKind.unavailable),
  );

  final ApiClient _api;
  final ISessionStore _session;
  final int _leaderboardLimit;
  final Set<GameId> _levelGames;
  final DateTime Function() _now;

  @override
  Future<Result<Session, AppFailure>> login(LoginRequest request) async {
    final reply = await _api.send(
      'POST',
      'auth/login',
      body: {'email': request.email.value, 'password': request.password},
    );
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
    final reply = await _api.send(
      'POST',
      'auth/register',
      body: {
        'email': request.email.value,
        'password': request.password,
        'displayName': request.displayName,
      },
    );
    return switch (reply) {
      Failure(:final error) => Failure(error),
      // The profile in the body is not needed: registering signs no one in.
      Success() => const Success(Unit.value),
    };
  }

  @override
  Future<Result<Progress, AppFailure>> sync(Progress p) async {
    final levelGame = _levelGames.contains(p.gameId);
    final body = ProgressWire.requestBody(
      p.data,
      levelGame: levelGame,
      now: _now,
    );
    if (body == null) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    final String token;
    switch (await _token()) {
      case Failure(:final error):
        return Failure(error);
      case Success(:final value):
        token = value;
    }
    final reply = await _api.send(
      'PUT',
      'progress/${Uri.encodeComponent(p.gameId.value)}',
      body: body,
      token: token,
    );
    return switch (reply) {
      Failure(:final error) => Failure(error),
      Success(:final value) => switch (ProgressWire.fromResponse(
        value,
        p.gameId,
        levelGame: levelGame,
      )) {
        Some(value: final merged) => Success(merged),
        None() => _malformed,
      },
    };
  }

  @override
  Future<Result<Unit, AppFailure>> submit(ScoreEntry s) async {
    final String token;
    switch (await _token()) {
      case Failure(:final error):
        return Failure(error);
      case Success(:final value):
        token = value;
    }
    final reply = await _api.send(
      'POST',
      'games/${Uri.encodeComponent(s.gameId.value)}/scores',
      body: LeaderboardWire.scoreBody(s),
      token: token,
    );
    return switch (reply) {
      Failure(:final error) => Failure(error),
      Success(:final value) when LeaderboardWire.isRecorded(value, s.gameId) =>
        const Success(Unit.value),
      Success() => _malformed,
    };
  }

  /// The leaderboard is public, so no token is sent (BR-003-2).
  @override
  Future<Result<Leaderboard, AppFailure>> top(LeaderboardQuery q) async {
    final reply = await _api.send(
      'GET',
      'games/${Uri.encodeComponent(q.gameId.value)}/leaderboard',
      query: {
        if (q.levelId case Some(value: final level)) 'levelId': level.value,
        'limit': '$_leaderboardLimit',
      },
    );
    return switch (reply) {
      Failure(:final error) => Failure(error),
      Success(:final value) => switch (LeaderboardWire.fromResponse(value)) {
        Some(value: final leaderboard) => Success(leaderboard),
        None() => _malformed,
      },
    };
  }

  /// The stored access token; `unauthorized` when the player is signed out
  /// (A5) and the store's own failure when it cannot be read (A10).
  Future<Result<String, AppFailure>> _token() async =>
      switch (await _session.read()) {
        Failure(:final error) => Failure(error),
        Success(value: None()) => const Failure(
          AppFailure(FailureKind.unauthorized),
        ),
        Success(value: Some(:final value)) => Success(value.accessToken),
      };
}
