import 'package:test/test.dart';

import 'mothers/merge_mother.dart';
import 'testing_api/merge_testing_api.dart';

// UC-001 / FR-005 / FR-008 / FR-011 / NFR-008: Hexa Merge domain rules,
// tile invariants, progressive spawner, scoring, and undoable RNG replay.
void main() {
  group('UC-001 Hexa Merge tiles and spawner', () {
    // Boundary: only powers of two >= 2 are valid MergeTiles.
    for (final invalid in MergeMother.invalidTileValues().entries) {
      test('should_reject_tile_when_value_is_${invalid.key}', () {
        // Arrange
        final api = MergeTestApi();

        // Act
        api.whenConstructingTile(invalid.value);

        // Assert
        api.thenArgumentWasRejected();
      });
    }

    // Merging equal tiles doubles the value.
    test('should_double_value_when_merging_equal_tiles', () {
      // Arrange
      final api = MergeTestApi();

      // Act
      api.whenMergingTiles(4, 4);

      // Assert
      api.thenMergedTileValueIs(8);
    });

    // Merging tiles with different values is rejected.
    test('should_reject_merge_when_tiles_have_different_values', () {
      // Arrange
      final api = MergeTestApi();

      // Act
      api.whenMergingTiles(2, 4);

      // Assert
      api.thenArgumentWasRejected();
    });

    // TileSpawner validates pFour bounds [0, 1].
    for (final invalid in MergeMother.invalidSpawnerProbabilities().entries) {
      test('should_reject_spawner_when_probability_is_${invalid.key}', () {
        // Arrange
        final api = MergeTestApi();

        // Act
        api.whenConstructingSpawner(invalid.value);

        // Assert
        api.thenArgumentWasRejected();
      });
    }

    // TileSpawner probability schedule: 0.10 -> +0.05 per tier from 8 -> max 0.40.
    for (final entry in MergeMother.expectedPFourSchedule()) {
      test(
        'should_compute_pFour_for_max_tile_${entry.$1}_according_to_schedule',
        () {
          // Arrange
          final api = MergeTestApi();

          // Act
          api.whenAdaptingSpawnerForMaxTile(entry.$1);

          // Assert
          api.thenSpawnerProbabilityIs(entry.$2);
        },
      );
    }

    // Seeded TileSpawner only yields 2 or 4 and reproduces identical sequences.
    test('should_spawn_only_two_or_four_reproducibly_when_seeded', () {
      // Arrange
      final api = MergeTestApi();

      // Act
      api.whenDrawingTilesFromSpawner(pFour: 0.40, count: 16);

      // Assert
      api
          .thenAllDrawnTilesAreTwosOrFours()
          .thenDrawnTilesMatch(const [
            2,
            4,
            4,
            4,
            2,
            4,
            4,
            4,
            2,
            4,
            2,
            2,
            2,
            4,
            4,
            2,
          ])
          .thenMatchesDrawFromSameSeed(pFour: 0.40, count: 16);
    });
  });

  group('UC-001 Hexa Merge state, turns, victory and defeat', () {
    // Initial state starts on 19-cell radius-2 board with 2 seeded tiles.
    test(
      'should_create_reproducible_initial_board_with_two_tiles_when_seeded',
      () {
        // Arrange & Act
        final api = MergeTestApi().givenInitialState();

        // Assert
        api
            .thenInitialStateHasTwoSeededTiles()
            .thenMatchesInitialStateFromSameSeed(MergeMother.fixedSeed);
      },
    );

    // Invalid board radius is rejected during initialization.
    test('should_reject_initial_state_when_board_radius_is_invalid', () {
      // Arrange
      final api = MergeTestApi();

      // Act
      api.whenConstructingInvalidInitialState(boardRadius: 0);

      // Assert
      api.thenArgumentWasRejected();
    });

    // Invalid target tile is rejected during initialization.
    test('should_reject_initial_state_when_target_is_invalid', () {
      // Arrange
      final api = MergeTestApi();

      // Act
      api.whenConstructingInvalidInitialState(target: 6);

      // Assert
      api.thenArgumentWasRejected();
    });

    // UC-001 main flow + BR-001-1: 4-2-2 slide merges pair once, scores 4, spawns 1.
    test('should_merge_once_score_sum_and_spawn_one_tile_when_sliding_four_two_two', () {
      // Arrange
      final api = MergeTestApi().givenEngineWithState(
        MergeMother.rowOfFourTwoTwo(),
      );

      // Act
      api.whenSliding(MergeDirectionFixture.east);

      // Assert
      api
          .thenTilesMergedEmitted(4)
          .thenScoreEquals(4)
          .thenCellsContain({
            MergeCoordFixture.eastTwo: 4,
            MergeCoordFixture.eastOne: 4,
          })
          .thenTurnAddedOneSpawnedTile(expectedBeforeSpawn: 2);
    });

    // UC-001 main flow + BR-001-1: two parallel pairs merge and sum to 8, spawns 1.
    test(
      'should_sum_all_merges_and_spawn_one_tile_when_two_parallel_pairs_merge',
      () {
        // Arrange
        final api = MergeTestApi().givenEngineWithState(
          MergeMother.twoParallelPairsOfTwos(),
        );

        // Act
        api.whenSliding(MergeDirectionFixture.east);

        // Assert
        api
            .thenTilesMergedEmitted(8)
            .thenScoreEquals(8)
            .thenTurnAddedOneSpawnedTile(expectedBeforeSpawn: 2);
      },
    );

    // Three equal tiles merge edge pair first (`2, 2, 2` -> `4, 2`).
    test('should_merge_edge_pair_first_when_three_equal_tiles_slide', () {
      // Arrange
      final api = MergeTestApi().givenEngineWithState(
        MergeMother.threeTwosOnCenterRow(),
      );

      // Act
      api.whenSliding(MergeDirectionFixture.east);

      // Assert
      api
          .thenTilesMergedEmitted(4)
          .thenScoreEquals(4)
          .thenCellsContain({
            MergeCoordFixture.eastTwo: 4,
            MergeCoordFixture.eastOne: 2,
          })
          .thenTurnAddedOneSpawnedTile(expectedBeforeSpawn: 2);
    });

    // UC-001 A1: no-op slide emits MoveRejected and leaves RNG cursor and score intact.
    test(
      'should_reject_slide_and_keep_rng_score_and_board_when_no_tile_moves',
      () {
        // Arrange
        final api = MergeTestApi().givenEngineWithState(
          MergeMother.blockedAtEastEdge(),
        );

        // Act
        api.whenSliding(MergeDirectionFixture.east);

        // Assert
        api.thenMoveWasRejectedWithoutSideEffects();
      },
    );

    // UC-001 A2: TargetReached emitted when target is first formed; game stays ongoing.
    test(
      'should_emit_target_reached_and_keep_ongoing_when_target_is_first_formed',
      () {
        // Arrange
        final api = MergeTestApi().givenEngineWithState(
          MergeMother.aboutToReachTargetTwice(),
        );

        // Act
        api.whenSliding(MergeDirectionFixture.east);

        // Assert
        api.thenTargetReachedEmittedOnceAndGameRemainsOngoing().thenScoreEquals(
          48,
        );
      },
    );

    // UC-001 A2: subsequent turns above target do not re-emit TargetReached.
    test(
      'should_not_reemit_target_reached_when_target_was_already_reached',
      () {
        // Arrange
        final api = MergeTestApi()
            .givenEngineWithState(MergeMother.aboutToReachTargetTwice())
            .givenSlidePlayed(MergeDirectionFixture.east);

        // Act
        api.whenSliding(MergeDirectionFixture.west);

        // Assert
        api.thenTargetReachedWasNotReEmitted();
      },
    );

    // UC-001 A3: full board with no valid moves evaluates to defeat.
    test('should_evaluate_defeat_when_full_board_has_no_valid_slide', () {
      // Arrange
      final api = MergeTestApi().givenEngineWithState(
        MergeMother.fullBoardWithNoMerges(),
      );

      // Act & Assert
      api.thenOutcomeIsDefeat();
    });

    // UC-001 A3: full board with an adjacent mergeable pair stays ongoing.
    test(
      'should_stay_ongoing_when_full_board_still_has_adjacent_mergeable_pair',
      () {
        // Arrange
        final api = MergeTestApi().givenEngineWithState(
          MergeMother.fullBoardWithOneMergeablePair(),
        );

        // Act & Assert
        api.thenOutcomeIsOngoing();
      },
    );

    // UC-001 BR-001-2: undo restores exact pre-turn RNG cursor.
    test('should_restore_random_cursor_when_sliding_and_undoing', () {
      // Arrange
      final api = MergeTestApi().givenInitialState().givenSlidePlayed(
        MergeDirectionFixture.east,
      );

      // Act
      api.whenUndoing();

      // Assert
      api.thenRestoredPreTurnRandomCursor();
    });

    // UC-001 BR-001-2: replaying an undone slide produces the exact same spawn and score.
    test('should_spawn_identical_tile_at_identical_coord_when_slide_is_undone_and_replayed', () {
      // Arrange
      final api = MergeTestApi().givenInitialState().givenSlidePlayedAndUndone(
        MergeDirectionFixture.east,
      );

      // Act
      api.whenReplayingSlide(MergeDirectionFixture.east);

      // Assert
      api.thenReplayedTurnMatchesFirstTurnIdentically();
    });
  });
}
