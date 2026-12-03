import 'package:flutter_test/flutter_test.dart';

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
  });
}
