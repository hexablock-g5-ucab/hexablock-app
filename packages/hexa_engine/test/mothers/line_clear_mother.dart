import 'package:hexa_engine/hexa_engine.dart';

abstract final class LineClearMother {
  static const survivor = HexCoord(1, -1);
  static const crossingLines = [
    (axis: HexAxis.q, value: 0),
    (axis: HexAxis.r, value: 0),
  ];

  static HexBoard<String> line(HexAxis axis, {bool gap = false}) {
    final shape = HexagonShape(4);
    final coords = shape.cells.where((cell) {
      return switch (axis) {
        HexAxis.q => cell.q == -1,
        HexAxis.r => cell.r == -1,
        HexAxis.s => cell.s == -1,
      };
    }).toList();
    return HexBoard(shape, {
      for (var index = 0; index < coords.length; index++)
        if (!gap || index != 1) coords[index]: index.isEven ? 'red' : 'blue',
    });
  }

  static HexBoard<String> crossWithSurvivor() {
    final shape = HexagonShape(4);
    return HexBoard(shape, {
      for (final cell in shape.cells)
        if (cell.q == 0 || cell.r == 0) cell: 'blue',
      survivor: 'yellow',
    });
  }
}
