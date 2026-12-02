import 'package:hexa_engine/hexa_engine.dart';

import '../fakes/counter_game.dart';

/// Test data for the fake counter variant. States (stored data) and moves
/// (player input) come from separate methods.
class CounterGameMother {
  static int seed() => 42;

  static Score startingScore() => const Score(10);

  /// [startingScore] plus the value of [putFiveOnAFreeCell].
  static Score scoreAfterPuttingFive() => const Score(15);

  static CounterState emptyBoard() =>
      CounterState(board: HexBoard<int>(_shape()), random: _random());

  /// The centre holds a 3.
  static CounterState boardWithOccupiedCentre() => CounterState(
    board: HexBoard<int>(_shape(), {const HexCoord(0, 0): 3}),
    random: _random(),
  );

  /// Every cell but the centre holds a 2.
  static CounterState boardOneCellFromFull() => CounterState(
    board: HexBoard<int>(_shape(), {
      for (final cell in _shape().cells)
        if (cell != const HexCoord(0, 0)) cell: 2,
    }),
    random: _random(),
  );

  /// A 0 on the board: the fake rules call it a defeat.
  static CounterState lostBoard() => CounterState(
    board: HexBoard<int>(_shape(), {const HexCoord(1, 0): 0}),
    random: _random(),
  );

  static PutValue putFiveOnAFreeCell() => const PutValue(HexCoord(-1, 0), 5);

  static PutValue putFiveOnTheCentre() => const PutValue(HexCoord(0, 0), 5);

  static PutValue putZeroOnAFreeCell() => const PutValue(HexCoord(-1, 0), 0);

  static PutValue putFiveOn(HexCoord cell) => PutValue(cell, 5);

  static PutValue putSevenOnTheCentre() => const PutValue(HexCoord(0, 0), 7);

  /// More undos than Merge allows in one game: the generic engine must not
  /// limit them (docs/RULES.md §4 keeps that limit outside the core).
  static int undosBeyondTheMergeLimit() => 4;

  /// A turn number used to try numbering a published event a second time.
  static int renumberedTurn() => 99;

  static HexagonShape _shape() => HexagonShape(1);

  static IRandom _random() => SeededRandom(seed());
}
