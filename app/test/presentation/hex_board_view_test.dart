import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'testing_api/hex_board_testing_api.dart';

void main() {
  group('FR-003 Shared hexagonal board view', () {
    // Swipe mapping used by Merge: six pointy-top directions
    for (final (name, dx, dy) in const [
      ('east', 800.0, 0.0),
      ('northEast', 400.0, -693.0),
      ('northWest', -400.0, -693.0),
      ('west', -800.0, 0.0),
      ('southWest', -400.0, 693.0),
      ('southEast', 400.0, 693.0),
    ]) {
      test('should_map_the_swipe_to_$name', () {
        // Arrange
        final api = HexBoardTestApi();

        // Act
        api.whenSwiping(dx, dy);

        // Assert
        api.thenDirectionIs(name);
      });
    }

    // Boundary: a slow drag is not a swipe
    test('should_ignore_the_swipe_when_it_is_too_slow', () {
      // Arrange
      final api = HexBoardTestApi();

      // Act
      api.whenSwiping(50, 0);

      // Assert
      api.thenNoDirection();
    });

    // Hit test: the board centre resolves to the origin tile
    test('should_resolve_the_center_tile_when_touching_the_board_center', () {
      // Arrange
      final api = HexBoardTestApi().givenARadiusTwoBoard();

      // Act
      api.whenTouchingTheCenter();

      // Assert
      api.thenTouchedOrigin();
    });

    // Rendering: occupied cells delegate to the variant renderer
    testWidgets('should_paint_occupied_cells_through_the_cell_renderer', (
      tester,
    ) async {
      // Arrange
      final api = HexBoardTestApi().givenARadiusTwoBoardWithOneTile();

      // Act
      await api.whenRendered(tester);

      // Assert
      api.thenRendererPaintedOnce();
    });

    for (final (name, dx, dy) in const [
      ('east', 40.0, 0.0),
      ('northEast', 20.0, -35.0),
      ('northWest', -20.0, -35.0),
      ('west', -40.0, 0.0),
      ('southWest', -20.0, 35.0),
      ('southEast', 20.0, 35.0),
    ]) {
      test('should_map_the_displacement_drag_to_$name', () {
        // Arrange
        final api = HexBoardTestApi();

        // Act
        api.whenDraggingDisplacement(dx, dy);

        // Assert
        api.thenDirectionIs(name);
      });
    }

    test(
      'should_ignore_displacement_when_shorter_than_minimum_swipe_distance',
      () {
        // Arrange
        final api = HexBoardTestApi();

        // Act
        api.whenDraggingDisplacement(12, 0);

        // Assert
        api.thenNoDirection();
      },
    );

    testWidgets(
      'should_emit_diagonal_swipe_on_slow_drag_inside_scrollable_without_scrolling',
      (tester) async {
        // Arrange
        final api = await HexBoardTestApi().givenSwipeableBoardInScrollable(
          tester,
        );

        // Act
        await api.whenSlowDraggingOnBoard(tester, const Offset(28, -50));

        // Assert
        api
            .thenRecordedSwipeIs(HexDirection.northEast)
            .thenScrollableDidNotMove();
      },
    );

    testWidgets('should_still_emit_tap_when_swipe_board_receives_tap', (
      tester,
    ) async {
      // Arrange
      final api = await HexBoardTestApi().givenSwipeableBoardInScrollable(
        tester,
      );

      // Act
      await api.whenTappingOriginCell(tester);

      // Assert
      api.thenRecordedTapIs(const HexCoord(0, 0));
    });

    testWidgets(
      'should_emit_drag_gesture_when_tray_item_is_dropped_on_board_cell',
      (tester) async {
        // Arrange
        final api = await HexBoardTestApi().givenDropEnabledBoardWithTray(
          tester,
        );

        // Act
        await api.whenDraggingTrayItemToOriginCell(tester);

        // Assert
        api.thenRecordedDragIs(trayIndex: 2, to: const HexCoord(0, 0));
      },
    );
  });
}
