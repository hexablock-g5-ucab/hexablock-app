import 'package:hexa_engine/hexa_engine.dart';

/// Deterministic mergeable tile used to exercise [SlideMergeResolver] without
/// depending on variant-specific `MergeTile` classes.
final class NumberTile implements Mergeable<NumberTile> {
  final int value;

  const NumberTile(this.value);

  @override
  bool canMergeWith(NumberTile other) => value == other.value;

  @override
  NumberTile mergeWith(NumberTile other) => NumberTile(value * 2);

  @override
  bool operator ==(Object other) => other is NumberTile && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'NumberTile($value)';
}

/// Test fixtures for [SlideMergeResolver] on a radius-2 hexagonal board.
abstract final class SlideMergeMother {
  static const int boardRadius = 2;

  static int tileValue(NumberTile tile) => tile.value;

  static HexBoard<NumberTile> emptyBoard() =>
      HexBoard<NumberTile>(HexagonShape(boardRadius));

  static HexBoard<NumberTile> singleCenterTile() =>
      _boardWith({const HexCoord(0, 0): const NumberTile(2)});

  static HexCoord edgeCoordFor(HexDirection direction) =>
      const HexCoord(0, 0) + direction.delta * boardRadius;

  static HexBoard<NumberTile> pairOfTwosOnCenterRow() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(2),
    const HexCoord(-1, 0): const NumberTile(2),
  });

  static HexBoard<NumberTile> rowOfTwoTwoFour() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(2),
    const HexCoord(-1, 0): const NumberTile(2),
    const HexCoord(0, 0): const NumberTile(4),
  });

  static HexBoard<NumberTile> rowOfFourTwoTwo() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(4),
    const HexCoord(-1, 0): const NumberTile(2),
    const HexCoord(0, 0): const NumberTile(2),
  });

  static HexBoard<NumberTile> rowOfFourFourEight() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(4),
    const HexCoord(-1, 0): const NumberTile(4),
    const HexCoord(0, 0): const NumberTile(8),
  });

  static HexBoard<NumberTile> rowOfThreeTwos() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(2),
    const HexCoord(-1, 0): const NumberTile(2),
    const HexCoord(0, 0): const NumberTile(2),
  });

  static HexBoard<NumberTile> rowOfFourTwos() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(2),
    const HexCoord(-1, 0): const NumberTile(2),
    const HexCoord(0, 0): const NumberTile(2),
    const HexCoord(1, 0): const NumberTile(2),
  });

  static HexBoard<NumberTile> twoParallelRowsWithDifferentMerges() =>
      _boardWith({
        const HexCoord(-2, 0): const NumberTile(2),
        const HexCoord(-1, 0): const NumberTile(2),
        const HexCoord(-2, 1): const NumberTile(4),
        const HexCoord(-1, 1): const NumberTile(4),
      });

  static HexBoard<NumberTile> nonMergeableWithGap() => _boardWith({
    const HexCoord(-2, 0): const NumberTile(2),
    const HexCoord(0, 0): const NumberTile(4),
  });

  static HexBoard<NumberTile> nonMergeableAtEastEdge() => _boardWith({
    const HexCoord(1, 0): const NumberTile(2),
    const HexCoord(2, 0): const NumberTile(4),
  });

  static List<String> expectedTileColorNames() => const [
    'red',
    'blue',
    'green',
    'yellow',
    'purple',
  ];

  static HexBoard<NumberTile> _boardWith(Map<HexCoord, NumberTile> cells) =>
      HexBoard<NumberTile>(HexagonShape(boardRadius), cells);
}
