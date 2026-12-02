import 'package:hexa_engine/hexa_engine.dart';

import 'lines_positions.dart';

/// A one-cell gap in each named line. The next piece fills their shared anchor.
abstract final class ScoringPositions {
  static const center = HexCoord(0, 0);
  static const edge = HexCoord(4, 0);

  static LinesState almostComplete({
    required HexCoord gap,
    required List<HexAxis> axes,
    int streak = 0,
  }) {
    final shape = HexagonShape(4);
    final cells = {
      for (final cell in shape.cells)
        if (cell != gap &&
            axes.any(
              (axis) => switch (axis) {
                HexAxis.q => cell.q == gap.q,
                HexAxis.r => cell.r == gap.r,
                HexAxis.s => cell.s == gap.s,
              },
            ))
          cell: TileColor.green,
    };
    return LinesState(
      board: HexBoard(shape, cells),
      random: SeededRandom(42),
      tray: [
        LinesPositions.single(TileColor.red),
        LinesPositions.single(TileColor.blue),
        null,
      ],
      streak: streak,
    );
  }
}
