import 'package:drift/drift.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'app_database.dart';

/// Keeps finished games on the device until they are sent, in the
/// `pending_scores` table (UC-004, UC-005, FR-017, ADR-0006).
///
/// A storage [Exception] becomes `unavailable` (BR-004-6). An [Error] is a
/// defect and propagates.
final class DriftScoreQueue implements IScoreQueue {
  const DriftScoreQueue(this._db);

  static const Failure<Never, AppFailure> _unavailable = Failure(
    AppFailure(FailureKind.unavailable),
  );

  final AppDatabase _db;

  @override
  Future<Result<Unit, AppFailure>> enqueue(ScoreEntry s) async {
    final row = PendingScoresCompanion.insert(
      gameId: s.gameId.value,
      levelId: Value(switch (s.levelId) {
        Some(:final value) => value.value,
        None() => null,
      }),
      score: s.score.value,
      moves: s.moves,
      elapsedUs: s.elapsed.inMicroseconds,
    );
    try {
      await _db.into(_db.pendingScores).insert(row);
      return const Success(Unit.value);
    } on Exception {
      return _unavailable;
    }
  }

  /// The scores of [game] in the order the games finished.
  @override
  Future<Result<List<QueuedScore>, AppFailure>> pending(GameId game) async {
    final List<PendingScore> rows;
    try {
      rows =
          await (_db.select(_db.pendingScores)
                ..where((t) => t.gameId.equals(game.value))
                ..orderBy([(t) => OrderingTerm.asc(t.id)]))
              .get();
    } on Exception {
      return _unavailable;
    }
    return Success(List<QueuedScore>.unmodifiable(rows.map(_queued)));
  }

  /// Removes the sent scores. Ids that are no longer queued are ignored.
  @override
  Future<Result<Unit, AppFailure>> markSent(List<QueueId> ids) async {
    try {
      await (_db.delete(
        _db.pendingScores,
      )..where((t) => t.id.isIn([for (final id in ids) id.value]))).go();
      return const Success(Unit.value);
    } on Exception {
      return _unavailable;
    }
  }

  static QueuedScore _queued(PendingScore row) => QueuedScore(
    id: QueueId(row.id),
    entry: ScoreEntry(
      gameId: GameId(row.gameId),
      levelId: switch (row.levelId) {
        final String level => Some(LevelId(level)),
        null => const None(),
      },
      score: Score(row.score),
      moves: row.moves,
      elapsed: Duration(microseconds: row.elapsedUs),
    ),
  );
}
