import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

void main() {
  const resolver = LineClearResolver();
  final shape = HexagonShape(4);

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
          coord: coord == coords.first ? 'red' : 'blue',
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
          if (coord != coords[1]) coord: 'green',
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
        if (coord.q == 0 || coord.r == 0) coord: 'blue',
      survivor: 'yellow',
    };
    const center = HexCoord(0, 0);
    final before = HexBoard(shape, Map.of(tiles)..remove(center));

    // Act
    final board = before.put(center, 'blue');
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
    expect(cleared.cells, {survivor: 'yellow'});
    expect(board.cells, tiles);
    expect(before.isFree(center), isTrue);
  });
}
