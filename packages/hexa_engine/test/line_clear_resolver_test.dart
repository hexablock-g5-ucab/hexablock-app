import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'mothers/line_clear_mother.dart';
import 'testing_api/line_clear_testing_api.dart';

void main() {
  group('UC-002 · complete lines and simultaneous clearing', () {
    for (final axis in HexAxis.values) {
      test('should_detect_complete_mixed_color_line_on_${axis.name}', () {
        // Arrange
        final game = LineClearTestApi(LineClearMother.line(axis));

        // Act
        final lines = game.detect();

        // Assert
        expect(lines, [(axis: axis, value: -1)]);
      });

      test('should_detect_no_line_when_${axis.name}_line_has_a_gap', () {
        // Arrange
        final game = LineClearTestApi(LineClearMother.line(axis, gap: true));

        // Act
        final lines = game.detect();

        // Assert
        expect(lines, isEmpty);
      });
    }

    test('should_keep_tiles_when_no_lines_are_selected_for_clearing', () {
      // Arrange
      final game = LineClearTestApi(LineClearMother.line(HexAxis.r, gap: true));

      // Act
      final result = game.clear([]);

      // Assert
      expect(result.cells, game.originalCells);
    });

    test('should_detect_each_intersecting_line_once', () {
      // Arrange
      final game = LineClearTestApi(LineClearMother.crossWithSurvivor());

      // Act
      final lines = game.detect();

      // Assert
      expect(lines, unorderedEquals(LineClearMother.crossingLines));
    });

    test(
      'should_remove_union_and_keep_unrelated_tile_when_lines_intersect',
      () {
        // Arrange
        final game = LineClearTestApi(LineClearMother.crossWithSurvivor());

        // Act
        final result = game.clear(LineClearMother.crossingLines);

        // Assert
        game.expectOnlySurvivor(result);
      },
    );

    test('should_preserve_original_board_when_clearing_intersecting_lines', () {
      // Arrange
      final game = LineClearTestApi(LineClearMother.crossWithSurvivor());

      // Act
      game.clear(LineClearMother.crossingLines);

      // Assert
      game.expectOriginalBoard();
    });
  });
}
