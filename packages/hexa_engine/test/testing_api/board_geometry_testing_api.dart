import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/board_geometry_mother.dart';

/// Assertions use axial coordinates to check the public board traversals.
abstract final class BoardGeometryTestApi {
  static List<HexCoord> successiveRotations(HexCoord start, int count) {
    var current = start;
    return [
      for (var i = 0; i < count; i++) current = current.rotate60(1),
    ];
  }

  static void expectCompleteLine(
    HexBoard<int> board,
    HexAxis axis,
    List<HexCoord> cells,
  ) {
    expect(cells, hasLength(9));
    expect(cells.toSet(), hasLength(9));
    for (final cell in cells) {
      expect(switch (axis) {
        HexAxis.q => cell.q,
        HexAxis.r => cell.r,
        HexAxis.s => cell.s,
      }, 0);
      expect(board.shape.contains(cell), isTrue);
    }
  }

  static void expectCycle(HexCoord start, List<HexCoord> steps) {
    final distance = start.distanceTo(BoardGeometryMother.origin);
    var previous = start;
    for (final cell in steps) {
      expect(cell.distanceTo(previous), 1);
      expect(cell.distanceTo(BoardGeometryMother.origin), distance);
      previous = cell;
    }
    expect(steps.toSet(), hasLength(6));
    expect(steps.last, start);
  }
}
