import '../core/game_event.dart';
import '../core/ids.dart';
import '../core/optional.dart';
import '../scoring/score.dart';

/// How a finished game went, handed to the progress of its variant.
class GameResult {
  /// Throws an [ArgumentError] when [moves] or [elapsed] is negative.
  GameResult({
    required this.gameId,
    required this.score,
    required this.outcome,
    this.levelId = const None(),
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

  final Score score;

  final GameOutcome outcome;

  /// The level played, or [None] in a mode without levels.
  final Optional<LevelId> levelId;

  /// The number of accepted moves.
  final int moves;

  final Duration elapsed;
}
