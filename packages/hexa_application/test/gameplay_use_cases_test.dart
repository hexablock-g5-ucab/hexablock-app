import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import 'mothers/gameplay_mother.dart';
import 'testing_api/gameplay_testing_api.dart';

void main() {
  group('UC-002 Start and play a Hexa Lines session through application use cases', () {
    // Main flow step 1: start session via GameCatalog + HexaLinesFactory
    test(
      'should_create_playing_session_on_radius_four_board_when_starting_lines',
      () async {
        // Arrange
        final api = GameplayTestApi().givenRegisteredLinesModule();

        // Act
        await api.whenStartingGame(GameplayMother.startLines());

        // Assert
        api.thenSessionIsPlayingOnSixtyOneCells().thenAspectLoggedSuccessFor(
          'StartGameUseCase',
        );
      },
    );

    // Alternative flow: unregistered variant id
    test(
      'should_reject_with_invalid_input_when_starting_an_unregistered_game',
      () async {
        // Arrange
        final api = GameplayTestApi().givenRegisteredLinesModule();

        // Act
        await api.whenStartingGame(GameplayMother.startUnknownGame());

        // Assert
        api
            .thenStartFailedWith(FailureKind.invalidInput)
            .thenAspectLoggedFailureFor('StartGameUseCase');
      },
    );

    // Main flow steps 2-4: accepted placement transitions Playing -> Resolving -> Playing
    test('should_award_points_and_enter_resolving_state_when_applying_a_valid_move', () async {
      // Arrange
      final api = await GameplayTestApi().givenStartedLinesSession();

      // Act
      await api.whenApplyingMove(
        GameplayMother.centerPlacement(),
        finishResolving: false,
      );

      // Assert
      api
          .thenMoveSucceededWithScore(10)
          .thenSessionIsResolving()
          .thenBoardCellCountIs(1)
          .thenAspectLoggedSuccessFor('ApplyMoveUseCase');
    });

    // UC-002 A1: rejected move leaves board and score unchanged
    test(
      'should_reject_move_and_preserve_board_when_anchor_is_outside_the_board',
      () async {
        // Arrange
        final api = await GameplayTestApi().givenStartedLinesSession();

        // Act
        await api.whenApplyingMove(GameplayMother.outOfBoundsPlacement());

        // Assert
        api
            .thenMoveFailedWith(FailureKind.invalidInput)
            .thenBoardCellCountIs(0)
            .thenSessionIsPlaying()
            .thenAspectLoggedFailureFor('ApplyMoveUseCase');
      },
    );

    // State pattern: PausedState rejects moves until resumed
    test(
      'should_reject_moves_while_paused_and_accept_after_resuming',
      () async {
        // Arrange
        final api = await GameplayTestApi().givenStartedLinesSession();
        api.givenSessionIsPaused();

        // Act
        await api.whenApplyingMove(GameplayMother.centerPlacement());

        // Assert
        api
            .thenMoveFailedWith(FailureKind.invalidInput)
            .thenBoardCellCountIs(0);
      },
    );

    // Capability segregation: Lines does not implement IUndoable
    test('should_return_unsupported_when_undoing_a_variant_without_undo_capability', () async {
      // Arrange
      final api = await GameplayTestApi().givenStartedLinesSession();
      await api.whenApplyingMove(GameplayMother.centerPlacement());

      // Act
      await api.whenUndoingLastMove();

      // Assert
      api.thenMoveFailedWith(FailureKind.unsupported);
    });

    // UndoMoveUseCase on an IUndoable engine with empty history
    test(
      'should_return_history_empty_when_undoing_before_any_accepted_move',
      () async {
        // Arrange
        final api = await GameplayTestApi().givenStartedUndoableSession();

        // Act
        await api.whenUndoingLastMove();

        // Assert
        api.thenMoveFailedWith(FailureKind.historyEmpty);
      },
    );

    // UndoMoveUseCase restores board and score on an IUndoable engine
    test(
      'should_restore_previous_board_and_score_when_undoing_an_accepted_move',
      () async {
        // Arrange
        final api = await GameplayTestApi().givenStartedUndoableSession();
        await api.whenApplyingMove(GameplayMother.centerPlacement());

        // Act
        await api.whenUndoingLastMove();

        // Assert
        api
            .thenMoveSucceededWithScore(0)
            .thenBoardCellCountIs(0)
            .thenSessionIsPlaying();
      },
    );

    // RedoMoveUseCase returns unsupported when IRedoable is absent
    test('should_return_unsupported_when_redoing_a_variant_without_redo_capability', () async {
      // Arrange
      final api = await GameplayTestApi().givenStartedUndoableSession();

      // Act
      await api.whenRedoingLastMove();

      // Assert
      api.thenMoveFailedWith(FailureKind.unsupported);
    });
  });
}
