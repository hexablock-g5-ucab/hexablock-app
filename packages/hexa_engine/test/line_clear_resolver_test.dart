import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'mothers/line_clear_mother.dart';
import 'testing_api/line_clear_testing_api.dart';

void main() {
  group('UC-002 · complete lines and simultaneous clearing', () {
    for (final axis in HexAxis.values) {
      test('should_detect_complete_mixed_color_line_on_${axis.name}', () {
        final game = LineClearTestApi(LineClearMother.line(axis));

        final lines = game.detect();

        expect(lines, [(axis: axis, value: -1)]);
      });

      test('should_detect_no_line_when_${axis.name}_line_has_a_gap', () {
        final game = LineClearTestApi(LineClearMother.line(axis, gap: true));

        final lines = game.detect();

        expect(lines, isEmpty);
      });
    }

    test('should_keep_tiles_when_no_lines_are_selected_for_clearing', () {
      final game = LineClearTestApi(LineClearMother.line(HexAxis.r, gap: true));

      final result = game.clear([]);

      expect(result.cells, game.originalCells);
    });

    test('should_detect_each_intersecting_line_once', () {
      final game = LineClearTestApi(LineClearMother.crossWithSurvivor());

      final lines = game.detect();

      expect(lines, unorderedEquals(LineClearMother.crossingLines));
    });

    test(
      'should_remove_union_and_keep_unrelated_tile_when_lines_intersect',
      () {
        final game = LineClearTestApi(LineClearMother.crossWithSurvivor());

        final result = game.clear(LineClearMother.crossingLines);

        game.expectOnlySurvivor(result);
      },
    );

    test('should_preserve_original_board_when_clearing_intersecting_lines', () {
      final game = LineClearTestApi(LineClearMother.crossWithSurvivor());

      game.clear(LineClearMother.crossingLines);

      game.expectOriginalBoard();
    });
  });
}
