import 'package:hexa_engine/hexa_engine.dart';

/// Test data for finished games. Each call returns a new result.
class GameResultMother {
  static int linesScore() => 120;

  static int lowerScore() => 80;

  static int higherScore() => 150;

  /// A Lines game lost with [linesScore] points.
  static GameResult lostLinesGame() => _lost(linesScore());

  /// Another Lines game lost with the same points as [lostLinesGame].
  static GameResult lostLinesGameWithTheSameScore() => _lost(linesScore());

  static GameResult lostLinesGameWithALowerScore() => _lost(lowerScore());

  /// A Sort level won with [higherScore] points.
  static GameResult wonSortLevelWithAHigherScore() => GameResult(
    gameId: const GameId('hexa-sort'),
    score: Score(higherScore()),
    outcome: GameOutcome.victory,
    levelId: const Some(LevelId('sort-1')),
    moves: 18,
    elapsed: const Duration(seconds: 95),
  );

  static GameId linesGameId() => const GameId('hexa-lines');

  static Score linesScoreTotal() => Score(linesScore());

  static GameOutcome defeat() => GameOutcome.defeat;

  static int someMoves() => 12;

  static Duration someTime() => const Duration(minutes: 2);

  static int noMoves() => 0;

  static Duration noTime() => Duration.zero;

  /// Invalid request input: a move count below zero.
  static int negativeMoves() => -1;

  /// Invalid request input: a duration below zero.
  static Duration negativeTime() => const Duration(seconds: -1);

  static GameResult _lost(int points) => GameResult(
    gameId: linesGameId(),
    score: Score(points),
    outcome: GameOutcome.defeat,
    moves: someMoves(),
    elapsed: someTime(),
  );
}
