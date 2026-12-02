import 'package:hexa_engine/hexa_engine.dart';

abstract final class HighScoreMother {
  static const lines = GameId('hexa-lines');
  static const merge = GameId('hexa-merge');

  static GameResult linesResult(
    int points, {
    GameOutcome outcome = GameOutcome.defeat,
  }) => GameResult(
    gameId: lines,
    score: Score(points),
    outcome: outcome,
    moves: 4,
    elapsed: const Duration(seconds: 20),
  );
}
