import 'dart:async';
import 'dart:math' as math;

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Cryptographically unpredictable seed source for player-facing matches.
final class SecureSeedProvider implements ISeedProvider {
  SecureSeedProvider([math.Random? random])
    : _random = random ?? math.Random.secure();

  final math.Random _random;

  @override
  int newSeed() => _random.nextInt(1 << 30);
}

/// Monotonic elapsed-time adapter backed by Dart's [Stopwatch].
final class StopwatchClock implements IClock {
  StopwatchClock([Stopwatch? stopwatch])
    : _stopwatch = stopwatch ?? (Stopwatch()..start());

  final Stopwatch _stopwatch;

  void reset() => _stopwatch
    ..reset()
    ..start();

  @override
  Duration elapsed() => _stopwatch.elapsed;
}

/// Diagnostic logger writing non-sensitive operation summaries to standard
/// output or a custom sink.
final class DebugLogger implements ILogger {
  const DebugLogger([this._sink]);

  final void Function(String line)? _sink;

  @override
  void info(String message) => _emit('[INFO] $message');

  @override
  void error(String message, Type errorType, StackTrace stackTrace) =>
      _emit('[ERROR] $message ($errorType)');

  void _emit(String line) {
    final sink = _sink;
    if (sink != null) {
      sink(line);
      return;
    }
    Zone.current.print(line);
  }
}

/// Process-local [IProgressRepository] fallback used when no durable database
/// adapter is supplied to the composition root.
final class InMemoryProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> _items = <GameId, Progress>{};

  @override
  Future<Result<Progress, AppFailure>> load(GameId game) async => Success(
    _items[game] ?? Progress(gameId: game, data: const <String, Object>{}),
  );

  @override
  Future<Result<Unit, AppFailure>> save(Progress p) async {
    _items[p.gameId] = p;
    return const Success(Unit.value);
  }
}

/// Process-local [IScoreQueue] fallback used when no durable database adapter
/// is supplied to the composition root.
final class InMemoryScoreQueue implements IScoreQueue {
  final List<QueuedScore> _items = <QueuedScore>[];
  int _nextId = 1;

  @override
  Future<Result<Unit, AppFailure>> enqueue(ScoreEntry s) async {
    _items.add(QueuedScore(id: QueueId(_nextId++), entry: s));
    return const Success(Unit.value);
  }

  @override
  Future<Result<List<QueuedScore>, AppFailure>> pending(GameId game) async =>
      Success(
        List<QueuedScore>.unmodifiable(
          _items.where((item) => item.entry.gameId == game),
        ),
      );

  @override
  Future<Result<Unit, AppFailure>> markSent(List<QueueId> ids) async {
    final acknowledged = ids.toSet();
    _items.removeWhere((item) => acknowledged.contains(item.id));
    return const Success(Unit.value);
  }
}

/// Default [ILevelSource] returning `Failure(FailureKind.unavailable)` until a
/// bundled or remote level adapter is supplied to the composition root.
final class UnavailableLevelSource implements ILevelSource {
  const UnavailableLevelSource();

  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async =>
      const Failure(AppFailure(FailureKind.unavailable));
}

/// Default [ILeaderboardGateway] returning `Failure(FailureKind.unavailable)`
/// until the remote leaderboard adapter is supplied to the composition root.
final class UnavailableLeaderboardGateway implements ILeaderboardGateway {
  const UnavailableLeaderboardGateway();

  @override
  Future<Result<Unit, AppFailure>> submit(ScoreEntry s) async =>
      const Failure(AppFailure(FailureKind.unavailable));

  @override
  Future<Result<Leaderboard, AppFailure>> top(LeaderboardQuery q) async =>
      const Failure(AppFailure(FailureKind.unavailable));
}
