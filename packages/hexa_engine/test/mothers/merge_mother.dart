import 'package:hexa_engine/hexa_engine.dart';

/// Deterministic fixtures and board setups for Hexa Merge rule and engine tests.
class MergeMother {
  static const int fixedSeed = 42;
  static const int defaultRadius = 2;
  static const int defaultTarget = 2048;
  static const int smallTarget = 16;

  static HexagonShape radiusTwoShape() => HexagonShape(defaultRadius);

  static Map<String, int> invalidTileValues() => const {
    'zero': 0,
    'one': 1,
    'three': 3,
    'negative_two': -2,
    'six': 6,
  };

  static Map<String, double> invalidSpawnerProbabilities() => const {
    'negative': -0.01,
    'above_one': 1.01,
    'nan': double.nan,
  };

  /// Exact expected `pFour` for each max board tile per `docs/RULES.md` §4.
  static List<(int maxTile, double expectedPFour)> expectedPFourSchedule() =>
      const [
        (0, 0.10),
        (2, 0.10),
        (4, 0.10),
        (8, 0.15),
        (16, 0.20),
        (32, 0.25),
        (64, 0.30),
        (128, 0.35),
        (256, 0.40),
        (2048, 0.40),
      ];

  /// Row `(0,0)=2, (1,0)=2, (-1,0)=4` slid east yields `(2,0)=4` and `(1,0)=4`.
  static MergeState rowOfFourTwoTwo() => _state({
    const HexCoord(-1, 0): MergeTile(4),
    const HexCoord(0, 0): MergeTile(2),
    const HexCoord(1, 0): MergeTile(2),
  });

  /// Row `(-1,0)=2, (0,0)=2, (1,0)=2` slid east merges edge pair `(1,0)+(2,0)?`
  /// on `(0,0)+(1,0) -> (2,0)=4` and trailing `(-1,0) -> (1,0)=2`.
  static MergeState threeTwosOnCenterRow() => _state({
    const HexCoord(-1, 0): MergeTile(2),
    const HexCoord(0, 0): MergeTile(2),
    const HexCoord(1, 0): MergeTile(2),
  });

  /// Parallel rows `r = 0` (`2+2 -> 4`) and `r = 1` (`2+2 -> 4`) yielding sum `8`.
  static MergeState twoParallelPairsOfTwos() => _state({
    const HexCoord(0, 0): MergeTile(2),
    const HexCoord(1, 0): MergeTile(2),
    const HexCoord(-1, 1): MergeTile(2),
    const HexCoord(0, 1): MergeTile(2),
  });

  /// Single tile already against the east edge so sliding east is a no-op.
  static MergeState blockedAtEastEdge() =>
      _state({const HexCoord(2, 0): MergeTile(2)});

  /// Pair of 8s that merge into 16 (reaching `smallTarget = 16`), plus a pair
  /// of 16s on the lower row so a subsequent east slide creates 32 >= target.
  static MergeState aboutToReachTargetTwice() => _state({
    const HexCoord(0, 0): MergeTile(8),
    const HexCoord(1, 0): MergeTile(8),
    const HexCoord(-1, 1): MergeTile(16),
    const HexCoord(0, 1): MergeTile(16),
  }, target: smallTarget);

  /// Full radius-2 board (19 cells) where no adjacent tiles share a value.
  static MergeState fullBoardWithNoMerges() {
    final shape = radiusTwoShape();
    final sorted = shape.cells.toList()
      ..sort((a, b) => a.q != b.q ? a.q.compareTo(b.q) : a.r.compareTo(b.r));
    // Alternate powers cleanly along axial coordinates so no neighbor matches.
    final cells = <HexCoord, MergeTile>{};
    for (var i = 0; i < sorted.length; i++) {
      final c = sorted[i];
      final tier = ((c.q + 2) + 2 * (c.r + 2)) % 6;
      cells[c] = MergeTile(1 << (tier + 1));
    }
    return _state(cells);
  }

  /// Full radius-2 board identical to [fullBoardWithNoMerges] except one adjacent
  /// pair `(0,0)` and `(1,0)` share the same tile value `2`.
  static MergeState fullBoardWithOneMergeablePair() {
    final base = fullBoardWithNoMerges();
    final modified = Map<HexCoord, MergeTile>.of(base.board.cells);
    modified[const HexCoord(0, 0)] = MergeTile(2);
    modified[const HexCoord(1, 0)] = MergeTile(2);
    return _state(modified);
  }

  static MergeState _state(
    Map<HexCoord, MergeTile> cells, {
    int target = defaultTarget,
    bool targetReached = false,
  }) => MergeState(
    board: HexBoard<MergeTile>(radiusTwoShape(), cells),
    random: SeededRandom(fixedSeed),
    target: target,
    targetReached: targetReached,
  );
}

/// Clean aliases for directions used in Clean Test layer without importing `hexa_engine`.
class MergeDirectionFixture {
  static const HexDirection east = HexDirection.east;
  static const HexDirection west = HexDirection.west;
}

/// Clean aliases for coordinates used in Clean Test layer without importing `hexa_engine`.
class MergeCoordFixture {
  static const HexCoord eastTwo = HexCoord(2, 0);
  static const HexCoord eastOne = HexCoord(1, 0);
}
