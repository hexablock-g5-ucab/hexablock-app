import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import 'mothers/progress_levels_mother.dart';
import 'testing_api/progress_levels_testing_api.dart';

void main() {
  group('UC-004 Save finished game progress and queue score offline', () {
    // Main flow + A4: first finished match on clean install saves record and queues score
    test('should_save_new_best_score_and_enqueue_entry_when_no_progress_was_stored', () async {
      // Arrange
      final api = ProgressLevelsTestApi().givenRegisteredLinesVariant();

      // Act
      await api.whenSavingFinishedGame(
        ProgressLevelsMother.finishedLinesWithScore(450),
      );

      // Assert
      api
          .thenSaveSucceeded()
          .thenStoredBestScoreIs(450)
          .thenProgressRepositorySaveCountIs(1)
          .thenPendingScoresCountIs(1)
          .thenLastQueuedScoreIs(450)
          .thenAspectLoggedOutcome('SaveProgressUseCase', 'succeeded');
    });

    // Main flow: beating an existing record updates stored progress and queues score
    test(
      'should_raise_stored_best_score_when_finished_match_beats_the_record',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenStoredProgress(ProgressLevelsMother.storedLinesBestOf(300));

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedLinesWithScore(620),
        );

        // Assert
        api
            .thenSaveSucceeded()
            .thenStoredBestScoreIs(620)
            .thenProgressRepositorySaveCountIs(1)
            .thenPendingScoresCountIs(1);
      },
    );

    // BR-004-3 (A3): lower or tied score preserves record without redundant write, still queues score
    test(
      'should_keep_existing_record_without_rewriting_when_score_is_not_higher',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenStoredProgress(ProgressLevelsMother.storedLinesBestOf(800));

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedLinesWithScore(500),
        );

        // Assert
        api
            .thenSaveSucceeded()
            .thenStoredBestScoreIs(800)
            .thenProgressRepositorySaveCountIs(0)
            .thenPendingScoresCountIs(1)
            .thenLastQueuedScoreIs(500);
      },
    );

    // BR-004-1 (A1): ongoing game result is rejected
    test(
      'should_reject_with_invalid_input_when_game_outcome_is_still_ongoing',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi().givenRegisteredLinesVariant();

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.ongoingLinesResult(),
        );

        // Assert
        api
            .thenSaveFailedWith(FailureKind.invalidInput)
            .thenProgressRepositorySaveCountIs(0)
            .thenPendingScoresCountIs(0)
            .thenAspectLoggedOutcome('SaveProgressUseCase', 'failed');
      },
    );

    // BR-004-2 (A2): unregistered game id is rejected
    test(
      'should_reject_with_invalid_input_when_game_is_not_in_the_catalog',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi().givenRegisteredLinesVariant();

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedUnregisteredGame(),
        );

        // Assert
        api
            .thenSaveFailedWith(FailureKind.invalidInput)
            .thenProgressRepositorySaveCountIs(0)
            .thenPendingScoresCountIs(0);
      },
    );

    // BR-004-5 (A5): corrupted stored progress reports invalidInput without overwriting
    test(
      'should_fail_without_overwriting_when_stored_progress_data_is_corrupted',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenStoredProgress(ProgressLevelsMother.corruptedLinesProgress());

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedLinesWithScore(400),
        );

        // Assert
        api
            .thenSaveFailedWith(FailureKind.invalidInput)
            .thenProgressRepositorySaveCountIs(0)
            .thenPendingScoresCountIs(0);
      },
    );

    // BR-004-6 (A6): storage load failure propagates
    test(
      'should_propagate_unavailable_when_progress_repository_cannot_be_read',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenProgressLoadFailsWith(FailureKind.unavailable);

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedLinesWithScore(400),
        );

        // Assert
        api
            .thenSaveFailedWith(FailureKind.unavailable)
            .thenPendingScoresCountIs(0);
      },
    );

    // BR-004-6 (A6): score queue failure propagates
    test(
      'should_propagate_unavailable_when_score_queue_cannot_enqueue_result',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenScoreQueueFailsWith(FailureKind.unavailable);

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedLinesWithScore(400),
        );

        // Assert
        api.thenSaveFailedWith(FailureKind.unavailable);
      },
    );

    // BR-004-6 (A6): progress save failure aborts before queueing score
    test(
      'should_propagate_unavailable_without_queueing_when_progress_save_fails',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenProgressSaveFailsWith(FailureKind.unavailable);

        // Act
        await api.whenSavingFinishedGame(
          ProgressLevelsMother.finishedLinesWithScore(400),
        );

        // Assert
        api
            .thenSaveFailedWith(FailureKind.unavailable)
            .thenPendingScoresCountIs(0);
      },
    );
  });

  group('UC-004 Load stored progress', () {
    // Flow C: an endless game's stored best comes back in its own model
    test(
      'should_show_the_stored_best_score_when_an_endless_game_has_a_record',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenStoredProgress(ProgressLevelsMother.storedLinesBestOf(300));

        // Act
        await api.whenLoadingProgressFor(ProgressLevelsMother.linesId);

        // Assert
        api
            .thenLoadedBestScoreIs(300)
            .thenAspectLoggedOutcome('LoadProgressUseCase', 'succeeded');
      },
    );

    // Flow C: a level game's stored completions come back in its own model
    test(
      'should_show_the_completed_levels_when_a_level_game_has_progress',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredSortVariant()
            .givenStoredProgress(
              ProgressLevelsMother.storedSortCompleted(
                ProgressLevelsMother.firstTwoSortLevels(),
              ),
            );

        // Act
        await api.whenLoadingProgressFor(ProgressLevelsMother.sortId);

        // Assert
        api.thenLoadedCompletedLevelsAre(
          ProgressLevelsMother.firstTwoSortLevels(),
        );
      },
    );

    // A8 (BR-004-9): an empty store, the fresh-install state, gives a fresh model
    test('should_show_a_best_of_zero_when_nothing_was_stored_yet', () async {
      // Arrange
      final api = ProgressLevelsTestApi().givenRegisteredLinesVariant();

      // Act
      await api.whenLoadingProgressFor(ProgressLevelsMother.linesId);

      // Assert
      api.thenLoadedBestScoreIs(0);
    });

    // A8 (BR-004-9): the same for a level game, with no completed level
    test(
      'should_show_no_completed_level_when_nothing_was_stored_yet',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi().givenRegisteredSortVariant();

        // Act
        await api.whenLoadingProgressFor(ProgressLevelsMother.sortId);

        // Assert
        api.thenLoadedCompletedLevelsAre(const <String>[]);
      },
    );

    // A9 (BR-004-10): an unregistered game is rejected before reading the store
    test('should_reject_the_request_without_reading_the_store_when_the_game_is_unknown', () async {
      // Arrange
      final api = ProgressLevelsTestApi().givenRegisteredLinesVariant();

      // Act
      await api.whenLoadingProgressFor(ProgressLevelsMother.unregisteredId);

      // Assert
      api
          .thenLoadProgressFailedWith(FailureKind.invalidInput)
          .thenProgressStoreWasNeverRead();
    });

    // A10 (BR-004-11): stored data the model cannot read is rejected
    test(
      'should_reject_the_request_when_the_stored_progress_is_corrupted',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenStoredProgress(ProgressLevelsMother.corruptedLinesProgress());

        // Act
        await api.whenLoadingProgressFor(ProgressLevelsMother.linesId);

        // Assert
        api.thenLoadProgressFailedWith(FailureKind.invalidInput);
      },
    );

    // A11 (BR-004-12): a storage failure is passed through unchanged
    test(
      'should_pass_the_storage_failure_through_when_the_store_is_unavailable',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi()
            .givenRegisteredLinesVariant()
            .givenProgressLoadFailsWith(FailureKind.unavailable);

        // Act
        await api.whenLoadingProgressFor(ProgressLevelsMother.linesId);

        // Assert
        api.thenLoadProgressFailedWith(FailureKind.unavailable);
      },
    );
  });

  group('UC-004 Load variant levels and guard leaderboard contracts', () {
    // Main flow B: load levels for a level-based variant
    test(
      'should_return_playable_setups_when_loading_levels_for_sort',
      () async {
        // Arrange
        final api = ProgressLevelsTestApi().givenAvailableSortLevels();

        // Act
        await api.whenLoadingLevelsFor(ProgressLevelsMother.sortId);

        // Assert
        api
            .thenLoadedLevelsMatchCount(2)
            .thenAspectLoggedOutcome('LoadLevelsUseCase', 'succeeded');
      },
    );

    // BR-004-7 (A7): blank game id rejected without calling level source
    test('should_reject_with_invalid_input_when_loading_levels_for_a_blank_game_id', () async {
      // Arrange
      final api = ProgressLevelsTestApi().givenAvailableSortLevels();

      // Act
      await api.whenLoadingLevelsFor(ProgressLevelsMother.blankId);

      // Assert
      api
          .thenLoadLevelsFailedWith(FailureKind.invalidInput)
          .thenLevelSourceWasNeverCalled();
    });

    // BR-004-7 (A7): level source failure propagates
    test('should_propagate_failure_when_level_source_is_unavailable', () async {
      // Arrange
      final api = ProgressLevelsTestApi().givenLevelSourceFailsWith(
        FailureKind.unavailable,
      );

      // Act
      await api.whenLoadingLevelsFor(ProgressLevelsMother.sortId);

      // Assert
      api.thenLoadLevelsFailedWith(FailureKind.unavailable);
    });

    // BR-004-8: Leaderboard defensive immutability and ScoreEntry validation
    test(
      'should_keep_entries_immutable_and_reject_negative_moves_in_score_entry',
      () {
        // Arrange
        final api = ProgressLevelsTestApi();

        // Act
        api
            .whenBuildingLeaderboardAndMutatingCallerList()
            .whenCreatingScoreEntryWithNegativeMoves();

        // Assert
        api.thenLeaderboardKeepsOriginalEntries().thenScoreEntryWasRejected();
      },
    );
  });
}
