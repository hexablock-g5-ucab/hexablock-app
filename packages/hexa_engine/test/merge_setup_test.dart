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

  group('UndoableGameEngine · RULES.md §4 (1-move undo without limits)', () {
    test(
      'should_restore_previous_board_and_score_when_undoing_an_accepted_move',
      () {
        // Arrange
        final api = MergeSetupTestApi()
            .givenEngineWith()
            .givenAcceptedMovePlayed();

        // Act
        api.whenAttemptingUndo();

        // Assert
        api.thenMoveWasRestoredAndSecondUndoLocked();
      },
    );

    test('should_spawn_identical_tile_at_identical_cell_when_replaying_undone_slide', () {
      // Arrange
      final api = MergeSetupTestApi()
          .givenEngineWith()
          .givenAcceptedMovePlayed()
          .givenUndoneLastMove();

      // Act
      api.whenReplayingUndoneSlide();

      // Assert
      api.thenReplayedMoveMatchesOriginalOutcome();
    });

    test('should_disable_undo_when_game_reaches_defeat', () {
      // Arrange
      final api = MergeSetupTestApi().givenEngineWith(
        initialState: MergeMother.fullBoardWithNoMerges(),
      );

      // Act
      api.whenAttemptingUndo();

      // Assert
      api.thenUndoDisabledOnDefeat();
    });
  });
}
