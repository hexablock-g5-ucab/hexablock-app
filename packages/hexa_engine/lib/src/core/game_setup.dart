import 'ids.dart';
import 'optional.dart';

/// Configuration shared across game variants when assembling a board, rules,
/// piece source, scoring policy and initial state.
final class GameSetup {
  /// Throws an [ArgumentError] when [boardRadius] is below zero.
  GameSetup({
    required this.seed,
    required this.boardRadius,
    this.levelId = const None(),
    Map<String, Object> spec = const <String, Object>{},
  }) : spec = Map<String, Object>.unmodifiable(spec) {
    if (boardRadius < 0) {
      throw ArgumentError.value(
        boardRadius,
        'boardRadius',
        'must not be negative',
      );
    }
  }

  final int seed;
  final int boardRadius;
  final Optional<LevelId> levelId;
  final Map<String, Object> spec;
}
