import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';
import '../use_cases/unit.dart';

/// Identifies an entry inside [IScoreQueue]. Distinct from [GameId] and
/// [LevelId].
final class QueueId {
  const QueueId(this.value);

  final int value;

  @override
  bool operator ==(Object other) => other is QueueId && other.value == value;

  @override
  int get hashCode => Object.hash(QueueId, value);

  @override
  String toString() => 'QueueId($value)';
}

/// One finished game score ready for leaderboard submission (FR-017).
final class ScoreEntry {
  /// Throws an [ArgumentError] when [moves] or [elapsed] is negative.
  ScoreEntry({
    required this.gameId,
    this.levelId = const None(),
    required this.score,
    required this.moves,
    required this.elapsed,
  }) {
    if (moves < 0) {
      throw ArgumentError.value(moves, 'moves', 'must not be negative');
    }
    if (elapsed.isNegative) {
      throw ArgumentError.value(elapsed, 'elapsed', 'must not be negative');
    }
  }

  final GameId gameId;
  final Optional<LevelId> levelId;
  final Score score;
  final int moves;
  final Duration elapsed;
}

/// A [ScoreEntry] stored in [IScoreQueue] awaiting network submission.
final class QueuedScore {
  const QueuedScore({required this.id, required this.entry});

  final QueueId id;
  final ScoreEntry entry;
}

/// Port to the offline-capable outbox of finished game scores (`pending_scores`).
abstract interface class IScoreQueue {
  Future<Result<Unit, AppFailure>> enqueue(ScoreEntry s);

  Future<Result<List<QueuedScore>, AppFailure>> pending(GameId game);

  Future<Result<Unit, AppFailure>> markSent(List<QueueId> ids);
}
