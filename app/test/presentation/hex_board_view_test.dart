import 'package:flutter_test/flutter_test.dart';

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
  });
}
