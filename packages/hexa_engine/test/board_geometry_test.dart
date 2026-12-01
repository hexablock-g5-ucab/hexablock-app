import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'mothers/board_geometry_mother.dart';
import 'testing_api/board_geometry_testing_api.dart';

void main() {
  group('UC-002 · board geometry for Lines placement', () {
    for (var steps = 1; steps <= 6; steps++) {
      test('should_rotate_clockwise_by_${steps}_steps', () {
        // Arrange
        const start = BoardGeometryMother.east;
        final direction = HexDirection.values[(6 - steps) % 6];

        // Act
        final rotated = start.rotate60(steps);

        // Assert
        expect(rotated, direction.delta);
      });
      test('should_reverse_${steps}_clockwise_steps', () {
        // Arrange
        final rotated = HexDirection.values[(6 - steps) % 6].delta;

        // Act
        final original = rotated.rotate60(-steps);

        // Assert
        expect(original, BoardGeometryMother.east);
      });
    }

    test('should_preserve_the_shell_over_six_individual_steps', () {
      // Arrange
      const start = HexCoord(0, 1);

      // Act
      final steps = BoardGeometryTestApi.successiveRotations(start, 6);

      // Assert
      BoardGeometryTestApi.expectCycle(start, steps);
    });

    test('should_enumerate_all_61_cells_once_when_radius_is_four', () {
      // Arrange
      final board = BoardGeometryMother.linesBoard();

      // Act
      final cells = board.shape.cells.toList();

      // Assert
      expect(cells, hasLength(61));
      expect(cells.toSet(), hasLength(61));
      expect(cells.every(board.shape.contains), isTrue);
    });

    test('should_return_only_the_center_when_ring_radius_is_zero', () {
      // Arrange
      const center = BoardGeometryMother.offCenter;

      // Act
      final cells = HexGeometry.ring(center, 0).toList();

      // Assert
      expect(cells, [center]);
    });

    test('should_reject_negative_ring_radius', () {
      // Arrange
      const center = BoardGeometryMother.offCenter;

      // Act
      Iterable<HexCoord> invalidRing() => HexGeometry.ring(center, -1).toList();

      // Assert
      expect(invalidRing, throwsArgumentError);
    });

    for (final axis in HexAxis.values) {
      test(
        'should_return_nine_center_cells_when_traversing_axis_${axis.name}',
        () {
          // Arrange
          final board = BoardGeometryMother.linesBoard();

          // Act
          final cells = board.line(axis, 0).toList();

          // Assert
          BoardGeometryTestApi.expectCompleteLine(board, axis, cells);
        },
      );
    }

    test('should_clip_ring_when_center_is_on_board_edge', () {
      // Arrange
      final board = BoardGeometryMother.numberedBoard();

      // Act
      final cells = board.ring(const HexCoord(2, 0), 1).toList();

      // Assert
      expect(
        cells,
        unorderedEquals(const [
          HexCoord(2, -1),
          HexCoord(1, 0),
          HexCoord(1, 1),
        ]),
      );
    });

    test('should_match_board_values_across_shapes_and_insertion_orders', () {
      // Arrange
      final first = BoardGeometryMother.numberedBoard();
      final second = BoardGeometryMother.numberedBoard(eastFirst: true);

      // Act
      final unique = {first, second};

      // Assert
      expect(unique, hasLength(1));
      expect(first.hashCode, second.hashCode);
    });

    test('should_distinguish_boards_with_different_values', () {
      // Arrange
      final first = BoardGeometryMother.numberedBoard();
      final second = BoardGeometryMother.numberedBoard(centerValue: 4);

      // Act
      final equal = first == second;

      // Assert
      expect(equal, isFalse);
    });

    test('should_distinguish_boards_with_different_radii', () {
      // Arrange
      final first = BoardGeometryMother.numberedBoard();
      final second = BoardGeometryMother.numberedBoard(radius: 3);

      // Act
      final equal = first == second;

      // Assert
      expect(equal, isFalse);
    });

    test('should_keep_initial_contents_when_constructor_input_changes', () {
      // Arrange
      const origin = BoardGeometryMother.origin;
      final input = {origin: 2};
      final board = HexBoard(HexagonShape(1), input);

      // Act
      input[origin] = 8;

      // Assert
      expect(board.cells, {origin: 2});
    });

    test('should_preserve_board_when_placing_a_cell', () {
      // Arrange
      final board = BoardGeometryMother.unitBoard();

      // Act
      final updated = board.put(BoardGeometryMother.east, 4);

      // Assert
      expect(board.cells, isEmpty);
      expect(updated.cells, {BoardGeometryMother.east: 4});
    });

    test('should_preserve_board_when_removing_a_cell', () {
      // Arrange
      final board = BoardGeometryMother.numberedBoard();

      // Act
      final updated = board.remove(BoardGeometryMother.origin);

      // Assert
      expect(board[BoardGeometryMother.origin], 2);
      expect(updated.cells, {BoardGeometryMother.east: 4});
    });

    test('should_expose_read_only_cells', () {
      // Arrange
      final board = BoardGeometryMother.numberedBoard();

      // Act
      final clearCells = board.cells.clear;

      // Assert
      expect(clearCells, throwsUnsupportedError);
    });

    test('should_reject_outside_cell_during_construction', () {
      // Arrange
      final shape = HexagonShape(1);
      const cells = {BoardGeometryMother.outsideUnitBoard: 2};

      // Act
      HexBoard<int> construct() => HexBoard(shape, cells);

      // Assert
      expect(construct, throwsArgumentError);
    });

    test('should_reject_outside_cell_when_putting_into_board', () {
      // Arrange
      final board = BoardGeometryMother.unitBoard();

      // Act
      HexBoard<int> putOutside() =>
          board.put(BoardGeometryMother.outsideUnitBoard, 2);

      // Assert
      expect(putOutside, throwsArgumentError);
      expect(board.cells, isEmpty);
    });
  });
}
