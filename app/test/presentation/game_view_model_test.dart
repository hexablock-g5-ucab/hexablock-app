import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';

import 'testing_api/game_view_model_testing_api.dart';

void main() {
  group('UC-002 / FR-009 / FR-011 · GameViewModel and LinesMoveInput', () {
    // Rotation and tray reset through LinesMoveInput
    test(
      'should_rotate_selected_piece_and_reset_selection_after_accepted_move',
      () async {
        // Arrange
        final api = await GameViewModelTestApi().givenStartedLinesMatch();
        api.givenSlotSelectedAndRotatedTwice(0);

        // Act
        await api.whenTappingCenterCell();

        // Assert
        api.thenSelectionWasReset().thenScoreIncreased();
      },
    );

    // FR-011: Undo restores board and score through GameViewModel
    test(
      'should_restore_zero_score_and_empty_board_when_undoing_last_move',
      () async {
        // Arrange
        final api = await GameViewModelTestApi().givenStartedUndoableMatch();
        api.givenSlotSelectedAndRotatedTwice(0);
        await api.whenTappingCenterCell();

        // Act
        await api.whenPressingUndo();

        // Assert
        api.thenScoreIsZero().thenCanUndoIsFalse();
      },
    );

    // FR-009: Endless milestone enters victory banner and continues play
    test('should_enter_victory_and_resume_play_when_goal_is_reached_in_ongoing_game', () async {
      // Arrange
      final api = await GameViewModelTestApi().givenStartedMilestoneMatch();

      // Act
      await api.whenTriggeringMilestoneAndContinuing();

      // Assert
      api.thenVictoryClearedAndMatchContinues();
    });

    // UC-004 / FR-004 / FR-012 / FR-017: Defeat saves best score and queues score once
    test(
      'should_save_best_score_and_enqueue_match_once_when_lines_ends_in_defeat',
      () async {
        // Arrange
        final api = await GameViewModelTestApi()
            .givenStartedDefeatInOneTurnLinesMatch(scorePerCell: 25);
        api.givenElapsedDuration(const Duration(seconds: 34));

        // Act
        await api.whenTriggeringDefeatAndRepeatingTerminalInteractions();

        // Assert
        api
            .thenMatchEndedInDefeatWithScore(100)
            .thenStoredLinesBestScoreIs(100)
            .thenProgressSaveCallCountIs(1)
            .thenQueuedScoresCountIs(1)
            .thenLastQueuedScoreMatches(
              score: 100,
              moves: 1,
              elapsed: const Duration(seconds: 34),
            )
            .thenSaveProgressAspectLoggedSuccess();
      },
    );

    // BR-004-3: Lower score preserves existing best score while queueing match
    test('should_preserve_higher_best_score_and_enqueue_result_when_defeat_scores_less', () async {
      // Arrange
      final api = await GameViewModelTestApi()
          .givenStoredLinesBestScore(250)
          .givenStartedDefeatInOneTurnLinesMatch(scorePerCell: 10);
      api.givenElapsedDuration(const Duration(seconds: 18));

      // Act
      await api.whenTriggeringDefeatAndRepeatingTerminalInteractions();
      await api.whenLoadingLinesBestScore();

      // Assert
      api
          .thenMatchEndedInDefeatWithScore(40)
          .thenStoredLinesBestScoreIs(250)
          .thenLoadedLinesBestScoreIs(250)
          .thenProgressSaveCallCountIs(0)
          .thenQueuedScoresCountIs(1);
    });

    // FR-009: Starting a new match on Retry enables saving the next finished match
    test(
      'should_record_second_finished_match_when_player_retries_after_defeat',
      () async {
        // Arrange
        final api = await GameViewModelTestApi()
            .givenStartedDefeatInOneTurnLinesMatch(scorePerCell: 15);
        api.givenElapsedDuration(const Duration(seconds: 20));
        await api.whenTriggeringDefeatAndRepeatingTerminalInteractions();

        // Act
        await api.whenRetryingAndFinishingSecondMatch(
          secondElapsed: const Duration(seconds: 9),
        );

        // Assert
        api
            .thenQueuedScoresCountIs(2)
            .thenLastQueuedScoreMatches(
              score: 60,
              moves: 1,
              elapsed: const Duration(seconds: 9),
            );
      },
    );

    test(
      'should_keep_finished_match_when_retry_cannot_queue_its_score',
      () async {
        // Arrange
        final api = await GameViewModelTestApi()
            .givenScoreQueueUnavailable()
            .givenStartedDefeatInOneTurnLinesMatch();
        await api.whenTriggeringDefeatAndRepeatingTerminalInteractions();

        // Act
        await api.whenPressingRetry();

        // Assert
        api
            .thenMatchEndedInDefeatWithScore(40)
            .thenProgressSaveCallCountIs(1)
            .thenQueuedScoresCountIs(0);
      },
    );

    // UC-004 A6 recovery: Retry after queue failure recovers enqueue without duplicating best-score save
    test('should_recover_score_enqueue_without_resaving_progress_when_retrying_failed_save', () async {
      // Arrange
      final api = await GameViewModelTestApi()
          .givenScoreQueueUnavailable()
          .givenStartedDefeatInOneTurnLinesMatch(scorePerCell: 30);
      api.givenElapsedDuration(const Duration(seconds: 15));
      await api.whenTriggeringDefeatAndRepeatingTerminalInteractions();

      // Act
      await api.whenRetryingPendingSaveAfterQueueRecovers();

      // Assert
      api
          .thenStoredLinesBestScoreIs(120)
          .thenProgressSaveCallCountIs(1)
          .thenQueuedScoresCountIs(1)
          .thenLastQueuedScoreMatches(
            score: 120,
            moves: 1,
            elapsed: const Duration(seconds: 15),
          );
    });

    test('should_preserve_rotation_when_dragging_preselected_lines_slot', () {
      // Arrange
      final input = LinesMoveInput()
        ..selectSlot(1)
        ..rotateClockwise();

      // Act
      final move = input.toMove(
        const BoardGesture(
          kind: GestureKind.drag,
          trayIndex: 1,
          to: HexCoord(0, 0),
        ),
        const UiState(),
      );

      // Assert
      expect(move?.trayIndex, 1);
      expect(move?.anchor, const HexCoord(0, 0));
      expect(move?.rotation, 1);
    });

    test(
      'should_use_dragged_slot_with_zero_rotation_when_dragging_different_slot',
      () {
        // Arrange
        final input = LinesMoveInput()
          ..selectSlot(0)
          ..rotateClockwise()
          ..rotateClockwise();

        // Act
        final move = input.toMove(
          const BoardGesture(
            kind: GestureKind.drag,
            trayIndex: 2,
            to: HexCoord(1, -1),
          ),
          const UiState(),
        );

        // Assert
        expect(move?.trayIndex, 2);
        expect(move?.anchor, const HexCoord(1, -1));
        expect(move?.rotation, 0);
      },
    );
  });
}
