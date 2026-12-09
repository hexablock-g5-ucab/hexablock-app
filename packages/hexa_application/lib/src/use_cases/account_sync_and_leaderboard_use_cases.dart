import 'package:hexa_engine/hexa_engine.dart';

import '../ports/auth_gateway.dart';
import '../ports/leaderboard_gateway.dart';
import '../ports/progress.dart';
import '../ports/progress_gateway.dart';
import '../ports/progress_repository.dart';
import '../ports/score_queue.dart';
import '../ports/session.dart';
import '../ports/session_store.dart';
import 'auth_requests.dart';
import 'result.dart';
import 'serialize_game_operation.dart';
import 'unit.dart';
import 'use_case.dart';

/// Authenticates a player through [IAuthGateway] and persists the issued
/// [Session] in [ISessionStore] (UC-003, UC-005, FR-015).
final class LoginUseCase implements UseCase<LoginRequest, Session> {
  const LoginUseCase({required this._auth, required this._session});

  final IAuthGateway _auth;
  final ISessionStore _session;

  @override
  Future<Result<Session, AppFailure>> execute(LoginRequest r) async {
    if (r.password.isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }

    final Session issued;
    switch (await _auth.login(r)) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: final session):
        issued = session;
    }

    return switch (await _session.save(issued)) {
      Failure(:final error) => Failure(error),
      Success() => Success(issued),
    };
  }
}

/// Registers a new player account through [IAuthGateway] without storing a
/// session (UC-003 A1, UC-005, FR-015).
final class RegisterUseCase implements UseCase<RegisterRequest, Unit> {
  const RegisterUseCase({required this._auth});

  final IAuthGateway _auth;

  @override
  Future<Result<Unit, AppFailure>> execute(RegisterRequest r) async {
    if (r.password.isEmpty || r.displayName.trim().isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    return _auth.register(r);
  }
}

/// Tells whether a [Session] is stored on the device, that is whether the
/// player is signed in (UC-003 A4, A10, FR-015).
final class HasSessionUseCase implements UseCase<Unit, bool> {
  const HasSessionUseCase({required this._session});

  final ISessionStore _session;

  @override
  Future<Result<bool, AppFailure>> execute(Unit _) async =>
      switch (await _session.read()) {
        Failure(:final error) => Failure(error),
        Success(value: Some()) => const Success(true),
        Success(value: None()) => const Success(false),
      };
}

/// Signs the player out and leaves no account data on the device (UC-003
/// A11, BR-003-13).
///
/// With a stored session it first syncs the progress and flushes the pending
/// scores of every game in [_games], while the session still exists. Only
/// `unavailable` stops it there, so nothing is lost; any other failure (an
/// expired session, a permanent refusal) cannot be fixed by retrying, so it
/// goes on. It then saves an empty [Progress] for each game, the state a
/// fresh install loads, drops the queued scores and clears the session last,
/// so a failure on the way never leaves the device signed out with the
/// account's data. Without a stored session (a guest) it touches no data.
final class SignOutUseCase implements UseCase<Unit, Unit> {
  SignOutUseCase({
    required this._session,
    required this._progress,
    required this._scores,
    required this._syncProgress,
    required this._syncScores,
    required List<GameId> games,
  }) : _games = List<GameId>.unmodifiable(games);

  final ISessionStore _session;
  final IProgressRepository _progress;
  final IScoreQueue _scores;
  final UseCase<GameId, Progress> _syncProgress;
  final UseCase<GameId, Unit> _syncScores;
  final List<GameId> _games;

  @override
  Future<Result<Unit, AppFailure>> execute(Unit _) async {
    switch (await _session.read()) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: None()):
        return _session.clear();
      case Success(value: Some()):
        break;
    }

    for (final game in _games) {
      final synced = await _syncProgress.execute(game);
      if (synced case Failure(:final error) when _isTransient(error)) {
        return Failure(error);
      }
      final flushed = await _syncScores.execute(game);
      if (flushed case Failure(:final error) when _isTransient(error)) {
        return Failure(error);
      }
    }

    for (final game in _games) {
      final cleared = await serializeGameOperation(
        _progress,
        game,
        () => _progress.save(
          Progress(gameId: game, data: const <String, Object>{}),
        ),
      );
      if (cleared case Failure()) return cleared;

      final dropped = await serializeGameOperation(
        _scores,
        game,
        () => _dropPendingScores(game),
      );
      if (dropped case Failure()) return dropped;
    }

    return _session.clear();
  }

  Future<Result<Unit, AppFailure>> _dropPendingScores(GameId game) async =>
      switch (await _scores.pending(game)) {
        Failure(:final error) => Failure(error),
        Success(value: final queued) => _scores.markSent([
          for (final item in queued) item.id,
        ]),
      };

  static bool _isTransient(AppFailure error) =>
      error.kind == FailureKind.unavailable;
}

/// Loads device-local [Progress] for a variant, merges it monotonically on the
/// server via [IProgressGateway], and saves the merged result back to
/// [IProgressRepository] (UC-003, UC-005, FR-016).
final class SyncProgressUseCase implements UseCase<GameId, Progress> {
  const SyncProgressUseCase({required this._repo, required this._gateway});

  final IProgressRepository _repo;
  final IProgressGateway _gateway;

  @override
  Future<Result<Progress, AppFailure>> execute(GameId game) async {
    if (game.value.trim().isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }

    return serializeGameOperation(_repo, game, () => _sync(game));
  }

  Future<Result<Progress, AppFailure>> _sync(GameId game) async {
    final Progress local;
    switch (await _repo.load(game)) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: final stored):
        local = stored;
    }

    final Progress merged;
    switch (await _gateway.sync(local)) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: final remote):
        merged = remote;
    }

    return switch (await _repo.save(merged)) {
      Failure(:final error) => Failure(error),
      Success() => Success(merged),
    };
  }
}

/// Flushes pending offline [QueuedScore] entries for a variant from
/// [IScoreQueue] to [ILeaderboardGateway] and marks accepted entries as sent
/// (UC-005, FR-017).
final class SyncLeaderboardUseCase implements UseCase<GameId, Unit> {
  const SyncLeaderboardUseCase({required this._queue, required this._gateway});

  final IScoreQueue _queue;
  final ILeaderboardGateway _gateway;

  @override
  Future<Result<Unit, AppFailure>> execute(GameId game) async {
    if (game.value.trim().isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }

    return serializeGameOperation(_queue, game, () => _sync(game));
  }

  Future<Result<Unit, AppFailure>> _sync(GameId game) async {
    final List<QueuedScore> pending;
    switch (await _queue.pending(game)) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: final queued):
        pending = queued;
    }

    for (final item in pending) {
      final submitted = await _gateway.submit(item.entry);
      if (submitted case Failure(:final error)
          when error.kind != FailureKind.invalidInput) {
        return submitted;
      }

      // Permanently rejected scores must not block later queued scores.

      final acknowledged = await _queue.markSent([item.id]);
      if (acknowledged case Failure()) return acknowledged;
    }
    return const Success(Unit.value);
  }
}

/// Queries ranked entries for a variant (and optional level) from
/// [ILeaderboardGateway] (UC-005, FR-017).
final class GetLeaderboardUseCase
    implements UseCase<LeaderboardQuery, Leaderboard> {
  const GetLeaderboardUseCase({required this._gateway});

  final ILeaderboardGateway _gateway;

  @override
  Future<Result<Leaderboard, AppFailure>> execute(LeaderboardQuery q) async {
    if (q.gameId.value.trim().isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    if (q.levelId case Some(value: final level)
        when level.value.trim().isEmpty) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    return _gateway.top(q);
  }
}
