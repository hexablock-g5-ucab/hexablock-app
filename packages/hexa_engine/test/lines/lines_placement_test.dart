import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'lines_positions.dart';
import 'placement_testing_api.dart';

void main() {
  group('UC-002 · Lines placement', () {
    test(
      'should_rotate_before_placement_and_reset_streak_when_no_line_closes',
      () {
        // Arrange
        final game = PlacementTestApi.given(LinesPositions.withDomino());

        // Act
        game.whenPlaced(anchor: const HexCoord(1, -1), rotation: 1);

        // Assert
        game.thenRotatedDominoRemainsAndStreakResets();
      },
    );

    test(
      'should_clear_both_lines_and_advance_streak_once_when_placing_at_cross',
      () {
        // Arrange
        final game = PlacementTestApi.given(LinesPositions.oneCellFromCross());

        // Act
        game.whenPlaced();

        // Assert
        game.thenBothLinesClearInOneStreakStep();
      },
    );

    for (final (scenario, anchor, occupied, slot) in [
      ('partial_overlap', center, {const HexCoord(1, 0): TileColor.green}, 0),
      ('partial_off_board', const HexCoord(4, 0), <HexCoord, TileColor>{}, 0),
      ('empty_slot', center, <HexCoord, TileColor>{}, 2),
    ]) {
      test('should_preserve_state_and_source_when_rejected_for_$scenario', () {
        // Arrange
        final game = PlacementTestApi.given(
          LinesPositions.withDomino(occupied: occupied),
        );

        // Act
        game.whenPlaced(slot: slot, anchor: anchor);

        // Assert
        game.thenRejectionPreservesStateAndSource();
      });
    }

    for (final canRotateToFit in [false, true]) {
      final scenario = canRotateToFit
          ? 'only_a_rotated_domino_fits'
          : 'all_gaps_are_isolated';
      test('should_find_legal_placements_after_turn_when_$scenario', () {
        // Arrange
        final game = PlacementTestApi.given(
          LinesPositions.withIsolatedGaps(allowVerticalPair: canRotateToFit),
        );

        // Act
        game.whenPlaced(anchor: const HexCoord(-1, -1));

        // Assert
        game.thenCanContinue(canRotateToFit);
      });
    }

    test('should_fill_all_three_slots_in_order_when_last_piece_is_used', () {
      // Arrange
      final game = PlacementTestApi.given(LinesPositions.lastTrayPiece());

      // Act
      game.whenPlaced(slot: 1);

      // Assert
      game.thenTrayContainsThreeNewDraws();
    });

    test('should_refill_from_the_seeded_sequence_when_last_piece_is_used', () {
      // Arrange
      final game = PlacementTestApi.givenSeededRefill();

      // Act
      game.whenPlaced(slot: 1);

      // Assert
      game.thenRefillMatchesSeededSequence();
    });
  });
}
