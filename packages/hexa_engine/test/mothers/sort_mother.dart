import 'package:hexa_engine/hexa_engine.dart';

/// Object Mother supplying fixed seeds, board coordinates, and deterministic
/// Hexa Sort stacks/states for unit tests (no DateTime.now()).
abstract final class SortMother {
  static const int fixedSeed = 1001;
  static const int defaultRadius = 2;

  static const HexCoord center = HexCoord(0, 0);
  static const HexCoord northEast = HexCoord(1, -1);
  static const HexCoord east = HexCoord(1, 0);
  static const HexCoord southEast = HexCoord(0, 1);
  static const HexCoord southWest = HexCoord(-1, 1);
  static const HexCoord west = HexCoord(-1, 0);
  static const HexCoord northWest = HexCoord(0, -1);
  static const HexCoord outsideBoard = HexCoord(3, 0);

  static const List<TileColor> defaultColors = [
    TileColor.red,
    TileColor.blue,
    TileColor.green,
  ];

  static ColorStack stackOf(TileColor color, int count) =>
      ColorStack(List<TileColor>.filled(count, color));

  static ColorStack mixedStack(List<TileColor> bottomToTop) =>
      ColorStack(bottomToTop);

  static SortState emptyState({
    ILevelGoal? goal,
    List<ColorStack?>? tray,
    Map<HexCoord, ColorStack>? cells,
    int seed = fixedSeed,
    int points = 0,
    Map<TileColor, int> cleared = const <TileColor, int>{},
    Duration elapsed = Duration.zero,
    Duration? lastClearAt,
  }) => SortState(
    board: HexBoard<ColorStack>(HexagonShape(defaultRadius), cells),
    random: SeededRandom(seed),
    tray:
        tray ??
        [
          stackOf(TileColor.red, 2),
          stackOf(TileColor.blue, 3),
          stackOf(TileColor.green, 2),
        ],
    goal: goal ?? ScoreGoal(200),
    cleared: cleared,
    points: points,
    elapsed: elapsed,
    lastClearAt: lastClearAt,
  );

  /// East holds 6 red, tray[0] has 2 red -> placing at center transfers 2 into east (8 red).
  static SortState smallerMeetsLarger() => emptyState(
    cells: {east: stackOf(TileColor.red, 6)},
    tray: [
      stackOf(TileColor.red, 2),
      stackOf(TileColor.blue, 2),
      stackOf(TileColor.green, 2),
    ],
  );

  /// East holds 3 blue, tray[0] has 3 blue -> tie transfers existing (east) into placedAt (center).
  static SortState tieWithExisting() => emptyState(
    cells: {east: stackOf(TileColor.blue, 3)},
    tray: [
      stackOf(TileColor.blue, 3),
      stackOf(TileColor.red, 2),
      stackOf(TileColor.green, 2),
    ],
  );

  /// RULES.md §5: 5 red placed next to 7 red -> 3 transfer, dest hits 10 & clears, 2 remain.
  static SortState partialTransferToTen() => emptyState(
    cells: {east: stackOf(TileColor.red, 7)},
    tray: [
      stackOf(TileColor.red, 5),
      stackOf(TileColor.blue, 2),
      stackOf(TileColor.green, 2),
    ],
  );

  /// RULES.md §5: 10 red on top of 2 green -> all 12 removed (+10 red, +2 green, 120 pts).
  static SortState mixedStackCompletingTen() => emptyState(
    cells: {
      east: mixedStack([
        TileColor.green,
        TileColor.green,
        ...List.filled(7, TileColor.red),
      ]),
    },
    tray: [
      stackOf(TileColor.red, 3),
      stackOf(TileColor.blue, 2),
      stackOf(TileColor.green, 2),
    ],
  );

  /// Clockwise disambiguation: both NE and E hold 6 red; placing 4 red at center scans NE first.
  static SortState clockwiseTieBetweenNorthEastAndEast() => emptyState(
    cells: {
      northEast: stackOf(TileColor.red, 6),
      east: stackOf(TileColor.red, 6),
    },
    tray: [
      stackOf(TileColor.red, 4),
      stackOf(TileColor.blue, 2),
      stackOf(TileColor.green, 2),
    ],
  );

  /// Multi-step chain: placing [blue x 4, red x 4] clears 10 red at NE, then exposed 4 blue clears 10 blue at E (x2 streak).
  static SortState multiStepChainCascade() => emptyState(
    goal: ScoreGoal(300),
    cells: {
      northEast: stackOf(TileColor.red, 6),
      east: stackOf(TileColor.blue, 6),
    },
    tray: [
      mixedStack([
        ...List.filled(4, TileColor.blue),
        ...List.filled(4, TileColor.red),
      ]),
      stackOf(TileColor.green, 2),
      stackOf(TileColor.red, 2),
    ],
  );

  /// Later-step tie where neither stack is placedAt: NE passes 4 red to center (10 red clears),
  /// exposing 3 blue at NE, which ties with E (3 blue); clockwise neighbor E transfers into NE.
  static SortState laterStepTie() => emptyState(
    cells: {
      northEast: mixedStack([
        ...List.filled(3, TileColor.blue),
        ...List.filled(4, TileColor.red),
      ]),
      east: stackOf(TileColor.blue, 3),
    },
    tray: [
      stackOf(TileColor.red, 6),
      stackOf(TileColor.blue, 2),
      stackOf(TileColor.green, 2),
    ],
  );

  /// Allows two separate 10-red clears across turns 1 (at 5s) and 2 (at 14s or 15s).
  static SortState twoClearsAcrossTurns() => emptyState(
    goal: ScoreGoal(500),
    cells: {
      northEast: stackOf(TileColor.red, 7),
      southWest: stackOf(TileColor.red, 7),
    },
    tray: [
      stackOf(TileColor.red, 3),
      stackOf(TileColor.red, 3),
      stackOf(TileColor.blue, 2),
    ],
  );

  /// 18 of 19 cells occupied, only center free; placing 3 red clears east (7 red) and meets ScoreGoal(100).
  static SortState lastCellVictoryOverDefeat() => _almostFullBoard(
    eastStack: stackOf(TileColor.red, 7),
    tray: [
      stackOf(TileColor.red, 3),
      stackOf(TileColor.blue, 2),
      stackOf(TileColor.green, 2),
    ],
    goal: ScoreGoal(100),
  );

  /// 18 of 19 cells occupied, only center free with no matching neighbor -> defeat when tray still has stacks.
  static SortState fullBoardDefeat() => _almostFullBoard(
    eastStack: stackOf(TileColor.green, 2),
    tray: [
      stackOf(TileColor.yellow, 2),
      stackOf(TileColor.purple, 2),
      stackOf(TileColor.red, 2),
    ],
    goal: ScoreGoal(500),
  );

  /// All 19 cells occupied with tray stacks left, but ScoreGoal already met -> victory over defeat.
  static SortState fullBoardWithMetGoal() {
    final shape = HexagonShape(defaultRadius);
    final filler = stackOf(TileColor.purple, 2);
    return emptyState(
      cells: {for (final coord in shape.cells) coord: filler},
      points: 200,
      goal: ScoreGoal(200),
    );
  }

  static SortState _almostFullBoard({
    required ColorStack eastStack,
    required List<ColorStack?> tray,
    required ILevelGoal goal,
  }) {
    final shape = HexagonShape(defaultRadius);
    final filler = stackOf(TileColor.purple, 2);
    final cells = <HexCoord, ColorStack>{};
    for (final coord in shape.cells) {
      if (coord == center) continue;
      cells[coord] = coord == east ? eastStack : filler;
    }
    return emptyState(cells: cells, tray: tray, goal: goal);
  }
}
