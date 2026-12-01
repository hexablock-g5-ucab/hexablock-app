import 'package:hexa_engine/hexa_engine.dart';

abstract final class BoardGeometryMother {
  static const origin = HexCoord(0, 0);
  static const east = HexCoord(1, 0);
  static const outsideUnitBoard = HexCoord(2, 0);
  static const offCenter = HexCoord(3, -2);

  static HexBoard<int> linesBoard() => HexBoard<int>(HexagonShape(4));

  static HexBoard<int> unitBoard() => HexBoard<int>(HexagonShape(1));

  static HexBoard<int> numberedBoard({
    int radius = 2,
    int centerValue = 2,
    bool eastFirst = false,
  }) => HexBoard(
    HexagonShape(radius),
    eastFirst ? {east: 4, origin: centerValue} : {origin: centerValue, east: 4},
  );
}
