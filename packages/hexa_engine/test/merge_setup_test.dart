import 'package:test/test.dart';

import 'mothers/merge_mother.dart';
import 'testing_api/merge_setup_testing_api.dart';

void main() {
  group('HexaMergeFactory · Abstract Factory assembly', () {
    test('should_assemble_all_merge_components_when_setup_is_valid', () {
      // Arrange
      final api = MergeSetupTestApi().givenStandardSetup();

      // Act
      api.whenInspectingFactoryComponents();

      // Assert
      api.thenFactoryProducesCompleteFamily();
    });

    test('should_spawn_same_two_initial_tiles_when_seed_is_fixed', () {
      // Arrange
      final api = MergeSetupTestApi().givenStandardSetup();

      // Act
      api.whenCreatingInitialStateTwice();

      // Assert
      api.thenInitialStatesMatchDeterministically(
        expectedTarget: MergeMother.defaultTarget,
      );
    });

    test(
      'should_honor_custom_target_when_spec_provides_valid_power_of_two',
      () {
        // Arrange
        final api = MergeSetupTestApi().givenStandardSetup(
          spec: const {'target': MergeMother.smallTarget},
        );

        // Act
        api.whenCreatingInitialStateTwice();

        // Assert
        api.thenInitialStatesMatchDeterministically(
          expectedTarget: MergeMother.smallTarget,
        );
      },
    );

    test('should_reject_board_radius_below_one_when_creating_shape', () {
      // Arrange
      final api = MergeSetupTestApi();

      // Act
      api.whenAttemptingShapeWithRadius(0);

      // Assert
      api.thenArgumentErrorWasThrown();
    });

    test('should_reject_non_integer_target_when_creating_initial_state', () {
      // Arrange
      final api = MergeSetupTestApi();

      // Act
      api.whenAttemptingInitialStateWithTarget('2048');

      // Assert
      api.thenArgumentErrorWasThrown(expectedName: 'setup.spec["target"]');
    });

    test(
      'should_reject_non_power_of_two_target_when_creating_initial_state',
      () {
        // Arrange
        final api = MergeSetupTestApi();

        // Act
        api.whenAttemptingInitialStateWithTarget(3);

        // Assert
        api.thenArgumentErrorWasThrown(expectedName: 'setup.spec["target"]');
      },
    );
  });

  group('MergeUndoEngine · RULES.md §4 (3 undos after 5 accepted moves)', () {
    test(
      'should_keep_undo_locked_when_fewer_than_five_moves_have_been_accepted',
      () {
        // Arrange
        final api = MergeSetupTestApi()
            .givenEngineWith()
            .givenAcceptedMovesPlayed(4);

        // Act
        api.whenAttemptingUndo();

        // Assert
        api.thenUndoIsLocked(expectedUsed: 0, expectedTurn: 4);
      },
    );

    test('should_unlock_undo_when_fifth_move_is_accepted', () {
      // Arrange
      final api = MergeSetupTestApi()
          .givenEngineWith()
          .givenAcceptedMovesPlayed(4);

      // Act
      api.whenPlayingOneAcceptedMove();

      // Assert
      api.thenUndoIsUnlocked(expectedRemaining: 3);
    });

    test('should_restore_previous_board_and_score_and_consume_one_undo_when_undoing_fifth_move', () {
      // Arrange
      final api = MergeSetupTestApi()
          .givenEngineWith()
          .givenAcceptedMovesPlayed(5);

      // Act
      api.whenAttemptingUndo();

      // Assert
      api.thenFifthMoveWasRestored();
    });

    test('should_require_another_accepted_move_when_undoing_fifth_move_drops_turn_to_four', () {
      // Arrange
      final api = MergeSetupTestApi()
          .givenEngineWith()
          .givenAcceptedMovesPlayed(5)
          .givenUndoneAfterFiveMoves();

      // Act
      api.whenAttemptingUndo();

      // Assert
      api.thenUndoRemainsLockedAtTurnFour();
    });

    test(
      'should_refuse_consecutive_undo_even_when_turn_remains_above_minimum',
      () {
        // Arrange
        final api = MergeSetupTestApi()
            .givenEngineWith(minMovesForUndo: 0)
            .givenAcceptedMovesPlayed(2)
            .givenUndoneOnceAfterAcceptedMove();

        // Act
        api.whenAttemptingUndo();

        // Assert
        api.thenUndoIsLocked(expectedUsed: 1);
      },
    );

    test('should_spawn_identical_tile_at_identical_cell_when_replaying_undone_slide', () {
      // Arrange
      final api = MergeSetupTestApi()
          .givenEngineWith()
          .givenAcceptedMovesPlayed(5)
          .givenUndoneAfterFiveMoves();

      // Act
      api.whenReplayingSameFifthMoveAfterUndo();

      // Assert
      api.thenReplayedMoveMatchesOriginalOutcome();
    });

    test('should_not_count_rejected_slides_toward_five_move_unlock_when_slide_is_noop', () {
      // Arrange
      final api = MergeSetupTestApi()
          .givenEngineWith(initialState: MergeMother.blockedAtEastEdge())
          .givenNoOpEastSlideAttempted();

      // Act
      api.whenAttemptingUndo();

      // Assert
      api.thenUndoIsLocked(expectedUsed: 0, expectedTurn: 0);
    });

    test(
      'should_permanently_disable_undo_when_three_undos_have_been_consumed',
      () {
        // Arrange
        final api = MergeSetupTestApi()
            .givenEngineWith()
            .givenThreeUndosConsumedAndMovePlayed();

        // Act
        api.whenAttemptingUndo();

        // Assert
        api.thenUndoExhausted(expectedUsed: 3);
      },
    );

    test(
      'should_disable_undo_when_game_reaches_defeat_even_with_undos_remaining',
      () {
        // Arrange
        final api = MergeSetupTestApi().givenEngineWith(
          initialState: MergeMother.fullBoardWithNoMerges(),
          minMovesForUndo: 0,
        );

        // Act
        api.whenAttemptingUndo();

        // Assert
        api.thenUndoDisabledOnDefeat();
      },
    );

    test('should_reject_negative_max_undos_when_constructing_engine', () {
      // Arrange
      final api = MergeSetupTestApi();

      // Act
      api.whenAttemptingEngineConstruction(maxUndos: -1);

      // Assert
      api.thenArgumentErrorWasThrown();
    });

    test('should_reject_negative_min_moves_when_constructing_engine', () {
      // Arrange
      final api = MergeSetupTestApi();

      // Act
      api.whenAttemptingEngineConstruction(minMovesForUndo: -1);

      // Assert
      api.thenArgumentErrorWasThrown();
    });
  });
}
