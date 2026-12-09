import 'package:test/test.dart';

import 'mothers/game_result_mother.dart';
import 'mothers/progress_data_mother.dart';
import 'testing_api/high_score_progress_testing_api.dart';

// HighScoreProgress is the progress of the endless modes (docs/RULES.md §3
// and §4, PR #22): it keeps the best score and never lowers it.
void main() {
  group('FR-012 High-score progress', () {
    // FR-012 (boundary): a new progress has a best of zero.
    test('should_save_a_best_of_zero_when_no_game_was_recorded', () {
      // Arrange
      final progress = HighScoreProgressTestApi().givenANewProgress();

      // Act
      progress.whenTheProgressIsSaved();

      // Assert
      progress.thenTheSavedDataHoldsABestOf(0);
    });

    // FR-012: a higher score becomes the best and is reported as a change.
    test('should_raise_the_best_when_a_higher_score_is_recorded', () {
      // Arrange
      final progress = HighScoreProgressTestApi().givenANewProgress();

      // Act
      progress.whenALostLinesGameIsRecorded();

      // Assert
      progress
          .thenTheBestIsRaisedTo(GameResultMother.linesScore())
          .thenTheBestIs(GameResultMother.linesScore());
    });

    // FR-012 (boundary): an equal score is not a new best.
    test('should_keep_the_best_when_an_equal_score_is_recorded', () {
      // Arrange
      final progress = HighScoreProgressTestApi()
          .givenABestFromALostLinesGame();

      // Act
      progress.whenAGameWithTheSameScoreIsRecorded();

      // Assert
      progress.thenTheBestIsNotChanged().thenTheBestIs(
        GameResultMother.linesScore(),
      );
    });

    // FR-012: a lower score never lowers the best.
    test('should_keep_the_best_when_a_lower_score_is_recorded', () {
      // Arrange
      final progress = HighScoreProgressTestApi()
          .givenABestFromALostLinesGame();

      // Act
      progress.whenAGameWithALowerScoreIsRecorded();

      // Assert
      progress.thenTheBestIsNotChanged().thenTheBestIs(
        GameResultMother.linesScore(),
      );
    });

    // FR-012: the best counts every game, won or lost, with or without a
    // level.
    test('should_raise_the_best_when_a_won_level_scores_higher', () {
      // Arrange
      final progress = HighScoreProgressTestApi()
          .givenABestFromALostLinesGame();

      // Act
      progress.whenAWonLevelWithAHigherScoreIsRecorded();

      // Assert
      progress
          .thenTheBestIsRaisedTo(GameResultMother.higherScore())
          .thenTheBestIs(GameResultMother.higherScore());
    });

    // FR-012: a lower score after a restore keeps the saved best.
    test('should_keep_the_restored_best_when_a_lower_score_is_recorded', () {
      // Arrange
      final progress = HighScoreProgressTestApi()
          .givenTheSavedBestWasRestored();

      // Act
      progress.whenALostLinesGameIsRecorded();

      // Assert
      progress.thenTheBestIsNotChanged().thenTheBestIs(
        ProgressDataMother.savedBest(),
      );
    });

    // FR-012: the best survives saving and loading.
    test(
      'should_keep_the_best_when_the_progress_is_saved_and_loaded_again',
      () {
        // Arrange
        final progress = HighScoreProgressTestApi()
            .givenABestFromALostLinesGame();

        // Act
        progress.whenTheProgressIsSavedAndLoadedAgain();

        // Assert
        progress.thenTheBestIs(GameResultMother.linesScore());
      },
    );

    // FR-012: restoring loads the saved best as it is.
    test('should_take_the_saved_best_when_the_progress_is_restored', () {
      // Arrange
      final progress = HighScoreProgressTestApi()
          .givenABestFromALostLinesGame();

      // Act
      progress.whenALowerSavedBestIsRestored();

      // Assert
      progress.thenTheBestIs(ProgressDataMother.savedLowerBest());
    });

    // FR-012, UC-004 Flow C: the restored best is readable without saving it,
    // so Home shows it with no JSON key.
    test('should_show_the_saved_best_when_the_progress_is_restored', () {
      // Arrange
      final progress = HighScoreProgressTestApi().givenANewProgress();

      // Act
      progress.whenALowerSavedBestIsRestored();

      // Assert
      progress.thenTheShownBestIs(ProgressDataMother.savedLowerBest());
    });

    // FR-012, decision Q4: malformed saved data is rejected and the current
    // best is kept.
    for (final invalid in ProgressDataMother.malformed().entries) {
      test(
        'should_reject_the_data_and_keep_the_best_when_the_saved_best_is_${invalid.key}',
        () {
          // Arrange
          final progress = HighScoreProgressTestApi()
              .givenABestFromALostLinesGame();

          // Act
          progress.whenMalformedDataIsRestored(invalid.value);

          // Assert
          progress.thenTheDataIsRejected().thenTheBestIs(
            GameResultMother.linesScore(),
          );
        },
      );
    }
  });
}
