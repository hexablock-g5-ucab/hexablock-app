import 'package:test/test.dart';

import 'fakes/counter_game.dart';
import 'testing_api/game_rules_testing_api.dart';

void main() {
  group('FR-003 Turn of the shared engine', () {
    // FR-003: a turn validates, applies, resolves and then runs the
    // after-resolve step, always in that order.
    test('should_run_every_step_in_order_when_the_move_is_valid', () {
      // Arrange
      final rules = GameRulesTestApi().givenRulesWithEveryStepOnAnEmptyBoard();

      // Act
      rules.whenAValueIsPutOnAFreeCell();

      // Assert
      rules.thenTheStepsRanInOrder([
        'isValid',
        'apply',
        'resolve',
        'afterResolve',
      ]);
    });

    // FR-003: the events of each step come back in the order of the steps.
    test(
      'should_return_the_events_of_every_step_in_order_when_the_move_is_valid',
      () {
        // Arrange
        final rules = GameRulesTestApi()
            .givenRulesWithEveryStepOnAnEmptyBoard();

        // Act
        rules.whenAValueIsPutOnAFreeCell();

        // Assert
        rules.thenTheEventsAre([ValuePlaced, TileSpawned, TurnFinished]);
      },
    );

    // FR-003: a variant without an after-resolve step keeps the resolved
    // state.
    test('should_keep_the_resolved_state_when_the_variant_has_no_after_resolve_step', () {
      // Arrange
      final rules = GameRulesTestApi()
          .givenRulesWithoutAnAfterResolveStepOnAnEmptyBoard();

      // Act
      rules.whenAValueIsPutOnAFreeCell();

      // Assert
      rules.thenTheBoardHoldsThePlacedAndSpawnedTiles().thenTheEventsAre([
        ValuePlaced,
        TileSpawned,
      ]);
    });

    // UC-002 A1: an invalid move stops after validation.
    test('should_stop_after_validation_when_the_move_is_invalid', () {
      // Arrange
      final rules = GameRulesTestApi()
          .givenRulesWithEveryStepOnABoardWithAnOccupiedCentre();

      // Act
      rules.whenAValueIsPutOnTheOccupiedCentre();

      // Assert
      rules.thenTheStepsRanInOrder(['isValid']);
    });

    // UC-002 A1: an invalid move returns the same state and only a rejection.
    test('should_return_the_same_state_and_only_a_rejection_when_the_move_is_invalid', () {
      // Arrange
      final rules = GameRulesTestApi()
          .givenRulesWithEveryStepOnABoardWithAnOccupiedCentre();

      // Act
      rules.whenAValueIsPutOnTheOccupiedCentre();

      // Assert
      rules.thenTheStateIsTheOneBeforeTheTurn().thenTheOnlyEventIsARejection();
    });

    // FR-003: the events of a finished turn cannot be changed.
    test(
      'should_refuse_the_change_when_an_event_is_added_to_a_finished_turn',
      () {
        // Arrange
        final rules = GameRulesTestApi().givenATurnPlayedOnAnEmptyBoard();

        // Act
        rules.whenAnEventIsAddedToTheResult();

        // Assert
        rules.thenTheChangeIsRefused();
      },
    );
  });
}
