import 'package:test/test.dart';

import 'mothers/level_progress_mother.dart';
import 'testing_api/level_progress_testing_api.dart';

// FR-002 / FR-012: LevelProgress tracks completed levels (no stars) and
// progressive unlocking using value-typed LevelId and Optional<LevelId>.
void main() {
  group('FR-002 / FR-012 Level progress', () {
    // Boundary: fresh progress starts with only the first level unlocked.
    test(
      'should_unlock_only_first_level_and_save_empty_list_when_progress_is_new',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenANewProgress();

        // Act
        api.whenSaved();

        // Assert
        api
            .thenLevelIsUnlocked(LevelProgressMother.sortOne)
            .thenLevelIsLocked(LevelProgressMother.sortTwo)
            .thenCompletedEquals(const [])
            .thenSavedDataEquals(const []);
      },
    );

    // Fix 1 (56668ca): preserve zero-padding (sort-001 -> sort-002).
    test('should_record_completion_and_unlock_zero_padded_next_level_when_victory_is_recorded', () {
      // Arrange
      final api = LevelProgressTestApi().givenANewProgress();

      // Act
      api.whenResultIsRecorded(
        LevelProgressMother.wonLevel(LevelProgressMother.sortOne),
      );

      // Assert
      api
          .thenDeltaChangedWithCompleted(['sort-001'])
          .thenCompletedEquals([LevelProgressMother.sortOne])
          .thenLevelIsUnlocked(LevelProgressMother.sortTwo)
          .thenLevelIsLocked(LevelProgressMother.sortThree);
    });

    // Zero-padding across 9 -> 10 boundary and strict zero-prefix matching.
    test('should_unlock_sort_ten_when_sort_nine_is_completed_and_ignore_unpadded_predecessor', () {
      // Arrange
      final paddedApi = LevelProgressTestApi().givenANewProgress();
      final unpaddedApi = LevelProgressTestApi().givenANewProgress();

      // Act
      paddedApi.whenResultIsRecorded(
        LevelProgressMother.wonLevel(LevelProgressMother.sortNine),
      );
      unpaddedApi.whenResultIsRecorded(
        LevelProgressMother.wonLevel(LevelProgressMother.unpaddedSortOne),
      );

      // Assert
      paddedApi
          .thenLevelIsUnlocked(LevelProgressMother.sortTen)
          .thenLevelIsLocked(LevelProgressMother.sortEleven);
      unpaddedApi.thenLevelIsLocked(LevelProgressMother.sortTwo);
    });

    // Unpadded power-of-10 boundary: level-9 -> level-10.
    test(
      'should_unlock_double_digit_level_when_unpadded_predecessor_is_completed',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenANewProgress(
          firstLevelId: LevelProgressMother.levelOne,
        );

        // Act
        api.whenResultIsRecorded(
          LevelProgressMother.wonLevel(LevelProgressMother.levelNine),
        );

        // Assert
        api
            .thenLevelIsUnlocked(LevelProgressMother.levelOne)
            .thenLevelIsUnlocked(LevelProgressMother.levelTen);
      },
    );

    // Idempotency: replaying a won level does not change progress.
    test(
      'should_report_no_change_when_completing_an_already_completed_level',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenCompletedSortOne();

        // Act
        api.whenResultIsRecorded(
          LevelProgressMother.wonLevel(LevelProgressMother.sortOne),
        );

        // Assert
        api
            .thenDeltaDidNotChange()
            .thenCompletedEquals([LevelProgressMother.sortOne])
            .thenToJsonEquals(['sort-001']);
      },
    );

    // Non-victory outcomes or results without a level leave progress unchanged.
    test(
      'should_ignore_result_when_outcome_is_defeat_ongoing_or_level_is_absent',
      () {
        // Arrange
        final defeatApi = LevelProgressTestApi().givenANewProgress();
        final ongoingApi = LevelProgressTestApi().givenANewProgress();
        final noLevelApi = LevelProgressTestApi().givenANewProgress();

        // Act
        defeatApi.whenResultIsRecorded(
          LevelProgressMother.lostLevel(LevelProgressMother.sortOne),
        );
        ongoingApi.whenResultIsRecorded(
          LevelProgressMother.ongoingLevel(LevelProgressMother.sortOne),
        );
        noLevelApi.whenResultIsRecorded(LevelProgressMother.wonWithoutLevel());

        // Assert
        defeatApi
            .thenDeltaDidNotChange()
            .thenCompletedEquals(const [])
            .thenLevelIsLocked(LevelProgressMother.sortTwo);
        ongoingApi
            .thenDeltaDidNotChange()
            .thenCompletedEquals(const [])
            .thenLevelIsLocked(LevelProgressMother.sortTwo);
        noLevelApi.thenDeltaDidNotChange().thenCompletedEquals(const []);
      },
    );

    // Explicit levelOrder: unlocks in catalog sequence including non-numeric IDs.
    test(
      'should_follow_explicit_level_order_when_custom_sequence_is_configured',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenANewProgress(
          levelOrder: LevelProgressMother.customOrder(),
        );
        final emptyOrderApi = LevelProgressTestApi().givenANewProgress(
          levelOrder: const [],
        );

        // Act
        api.whenResultIsRecorded(
          LevelProgressMother.wonLevel(LevelProgressMother.introLevel),
        );

        // Assert
        api
            .thenLevelIsUnlocked(LevelProgressMother.introLevel)
            .thenLevelIsUnlocked(LevelProgressMother.bridgeLevel)
            .thenLevelIsLocked(LevelProgressMother.bossLevel)
            .thenLevelIsLocked(LevelProgressMother.unknownLevel);
        emptyOrderApi
            .thenLevelIsUnlocked(LevelProgressMother.sortOne)
            .thenLevelIsLocked(LevelProgressMother.sortTwo);
      },
    );

    // Fix 2 (56668ca): completed levels are always unlocked even without predecessor.
    test(
      'should_keep_completed_level_unlocked_when_predecessor_is_not_completed',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenANewProgress(
          completed: [LevelProgressMother.sortThree],
        );

        // Act
        api.whenSaved();

        // Assert
        api
            .thenLevelIsUnlocked(LevelProgressMother.sortThree)
            .thenLevelIsLocked(LevelProgressMother.sortTwo);
      },
    );

    // Non-numeric and <= 1 uncompleted levels stay locked by default.
    test(
      'should_keep_non_numeric_and_zero_indexed_uncompleted_levels_locked',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenANewProgress();

        // Act
        api.whenSaved();

        // Assert
        api
            .thenLevelIsLocked(LevelProgressMother.zeroIndexLevel)
            .thenLevelIsLocked(LevelProgressMother.namedBonusLevel);
      },
    );

    // Fix 3 (56668ca): internal collection and serialized outputs are unmodifiable.
    test(
      'should_reject_external_mutation_on_completed_toJson_and_delta_changes',
      () {
        // Arrange
        final api = LevelProgressTestApi().givenANewProgress();
        api.whenResultIsRecorded(
          LevelProgressMother.wonLevel(LevelProgressMother.sortOne),
        );

        // Act & Assert
        api
            .whenTryingToMutateCompletedSet()
            .thenMutationWasRejected()
            .thenCompletedEquals([LevelProgressMother.sortOne]);

        LevelProgressTestApi()
            .givenCompletedSortOne()
            .whenTryingToMutateSavedList()
            .thenMutationWasRejected()
            .thenToJsonEquals(['sort-001']);

        api
            .whenTryingToMutateDeltaChangesList()
            .thenMutationWasRejected()
            .thenToJsonEquals(['sort-001']);
      },
    );

    // Round-trip save/restore and ignoring envelope keys like bestScore.
    test('should_preserve_completions_and_unlocks_when_saved_and_restored', () {
      // Arrange
      final roundTripApi = LevelProgressTestApi().givenCompletedSortOne();
      final envelopeApi = LevelProgressTestApi().givenCompletedSortOne();
      final clearedApi = LevelProgressTestApi().givenCompletedSortOne();

      // Act
      roundTripApi.whenSavedAndRestoredIntoFreshProgress();
      envelopeApi.whenRestored(
        LevelProgressMother.savedSortOneAndTwoWithEnvelope(),
      );
      clearedApi.whenRestored(LevelProgressMother.emptySavedData());

      // Assert
      roundTripApi
          .thenCompletedEquals([LevelProgressMother.sortOne])
          .thenLevelIsUnlocked(LevelProgressMother.sortTwo);
      envelopeApi
          .thenCompletedEquals([
            LevelProgressMother.sortOne,
            LevelProgressMother.sortTwo,
          ])
          .thenLevelIsUnlocked(LevelProgressMother.sortThree)
          .thenToJsonEquals(['sort-001', 'sort-002']);
      clearedApi
          .thenCompletedEquals(const [])
          .thenLevelIsLocked(LevelProgressMother.sortTwo);
    });

    // Fix 4 (56668ca): malformed restore throws FormatException atomically.
    for (final invalid in LevelProgressMother.malformed().entries) {
      test(
        'should_reject_data_and_preserve_progress_when_saved_data_has_${invalid.key}',
        () {
          // Arrange
          final api = LevelProgressTestApi().givenCompletedSortOne();

          // Act
          api.whenMalformedDataIsRestored(invalid.value);

          // Assert
          api
              .thenDataWasRejected()
              .thenCompletedEquals([LevelProgressMother.sortOne])
              .thenLevelIsUnlocked(LevelProgressMother.sortTwo);
        },
      );
    }
  });
}
