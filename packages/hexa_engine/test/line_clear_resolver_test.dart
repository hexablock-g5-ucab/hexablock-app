import 'package:hexa_engine/src/board/hex_board.dart';
import 'package:hexa_engine/src/geometry/hex_geometry.dart';
import 'package:hexa_engine/src/pieces/piece.dart';
import 'package:hexa_engine/src/variants/lines/line_clear_resolver.dart';
import 'package:test/test.dart';

void main() {
  const resolver = LineClearResolver();
  final shape = _RadiusTwoShape();

  for (final axis in HexAxis.values) {
    final coords = shape.cells.where((coord) {
      return switch (axis) {
        HexAxis.q => coord.q == -1,
        HexAxis.r => coord.r == -1,
        HexAxis.s => coord.s == -1,
      };
    }).toList();

    test('should_detect_line_when_${axis.name}_line_is_full', () {
      // Arrange
      final board = HexBoard(shape, {
        for (final coord in coords)
          coord: coord == coords.first ? TileColor.red : TileColor.blue,
      });

      // Act
      final lines = resolver.fullLines(board);

      // Assert
      expect(lines, [(axis: axis, value: -1)]);
    });

    test('should_keep_tiles_when_${axis.name}_line_has_a_gap', () {
      // Arrange
      final board = HexBoard(shape, {
        for (final coord in coords)
          if (coord != coords[1]) coord: TileColor.green,
      });

      // Act
      final lines = resolver.fullLines(board);
      final cleared = resolver.clear(board, lines);

      // Assert
      expect(lines, isEmpty);
      expect(cleared.cells, board.cells);
    });
  }

  test('should_clear_union_when_two_complete_lines_intersect', () {
    // Arrange
    const survivor = HexCoord(1, -1);
    final tiles = {
      for (final coord in shape.cells)
        if (coord.q == 0 || coord.r == 0) coord: TileColor.blue,
      survivor: TileColor.yellow,
    };
    final board = HexBoard(shape, tiles);

    // Act
    final lines = resolver.fullLines(board);
    final cleared = resolver.clear(board, lines);

    // Assert
    expect(
      lines,
      unorderedEquals([
        (axis: HexAxis.q, value: 0),
        (axis: HexAxis.r, value: 0),
      ]),
    );
    expect(cleared.cells, {survivor: TileColor.yellow});
    expect(board.cells, tiles);
  });
}

// Enumerate axial coordinates directly to exercise the resolver independently
// of the production shape's ring traversal.
final class _RadiusTwoShape implements BoardShape {
  @override
  bool contains(HexCoord coord) =>
      coord.q.abs() <= 2 && coord.r.abs() <= 2 && coord.s.abs() <= 2;

  @override
  Iterable<HexCoord> get cells sync* {
    for (var q = -2; q <= 2; q++) {
      for (var r = -2; r <= 2; r++) {
        final coord = HexCoord(q, r);
        if (contains(coord)) yield coord;
      }
    }
  }
}
