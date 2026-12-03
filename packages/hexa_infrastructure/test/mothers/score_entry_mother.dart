import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Finished games waiting in the pending score queue (FR-017).
class ScoreEntryMother {
  static GameId linesGame() => const GameId('hexa-lines');

  /// A Lines game without level. Its time has microseconds, so a store that
  /// keeps only milliseconds would change it.
  static ScoreEntry linesFinished() => ScoreEntry(
    gameId: const GameId('hexa-lines'),
    score: const Score(1234),
    moves: 57,
    elapsed: const Duration(minutes: 3, seconds: 7, microseconds: 250),
  );

  /// A second Lines game, finished after [linesFinished].
  static ScoreEntry linesFinishedLater() => ScoreEntry(
    gameId: const GameId('hexa-lines'),
    score: const Score(800),
    moves: 40,
    elapsed: const Duration(minutes: 2),
  );

  /// A Sort game played on a level.
  static ScoreEntry sortLevelFinished() => ScoreEntry(
    gameId: const GameId('hexa-sort'),
    levelId: const Some(LevelId('sort-003')),
    score: const Score(450),
    moves: 22,
    elapsed: const Duration(seconds: 95),
  );

  static GameId sortGame() => const GameId('hexa-sort');

  /// An id that no queued score ever had.
  static QueueId unknownId() => const QueueId(9999);
}
