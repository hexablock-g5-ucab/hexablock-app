import 'package:hexa_engine/hexa_engine.dart';

import '../fakes/counter_game.dart';

/// Test data for scores and the bonus multiplier.
class ScoreMother {
  /// A new instance on every call (not a canonical const), so equality is
  /// checked by value, not by identity.
  static Score ten() => Score(_ten());

  static Score five() => Score(_five());

  static int _ten() => 10;

  static int _five() => 5;

  static int points() => 5;

  /// [ten] plus [points].
  static int tenPlusPoints() => 15;

  static int zero() => 0;

  static double doubleBonus() => 2;

  static double oneAndAHalf() => 1.5;

  static double tenPercent() => 1.1;

  static double triple() => 3;

  /// Invalid request input: factors the bonus rejects, by label.
  static Map<String, double> invalidFactors() => {
    'zero': 0,
    'negative': -1.5,
    'not_a_number': double.nan,
    'infinite': double.infinity,
  };

  /// Events of a turn that placed [value].
  static List<GameEvent> turnPlacing(int value) => [ValuePlaced(value)];

  static int fivePoints() => 5;

  static int threePoints() => 3;

  /// A board with one tile, before a turn.
  static CounterState oneTile() => CounterState(
    board: HexBoard<int>(HexagonShape(1), {const HexCoord(0, 0): 2}),
    random: SeededRandom(42),
  );

  /// A board with three tiles, after a turn.
  static CounterState threeTiles() => CounterState(
    board: HexBoard<int>(HexagonShape(1), {
      const HexCoord(0, 0): 2,
      const HexCoord(1, 0): 2,
      const HexCoord(-1, 0): 1,
    }),
    random: SeededRandom(42),
  );
}
