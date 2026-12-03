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

    // Merging equal tiles doubles the value; mismatched tiles are rejected.
    test(
      'should_double_value_when_merging_equal_tiles_and_reject_mismatched',
      () {
        // Arrange
        final equalApi = MergeTestApi();
        final mismatchApi = MergeTestApi();

        // Act
        equalApi.whenMergingTiles(4, 4);
        mismatchApi.whenMergingTiles(2, 4);

        // Assert
        equalApi.thenMergedTileValueIs(8);
        mismatchApi.thenArgumentWasRejected();
      },
    );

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
      final firstApi = MergeTestApi();
      final secondApi = MergeTestApi();

      // Act
      firstApi.whenDrawingTilesFromSpawner(pFour: 0.40, count: 16);
      secondApi.whenDrawingTilesFromSpawner(pFour: 0.40, count: 16);

      // Assert
      firstApi.thenAllDrawnTilesAreTwosOrFours();
      secondApi.thenDrawnTilesMatch(const [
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
      ]);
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

    // Invalid board radius or target is rejected during initialization.
    test('should_reject_initial_state_when_radius_or_target_is_invalid', () {
      // Arrange
      final badRadiusApi = MergeTestApi();
      final badTargetApi = MergeTestApi();

      // Act
      badRadiusApi.whenConstructingInvalidInitialState(boardRadius: 0);
      badTargetApi.whenConstructingInvalidInitialState(target: 6);

      // Assert
      badRadiusApi.thenArgumentWasRejected();
      badTargetApi.thenArgumentWasRejected();
    });

    // UC-001 main flow + BR-001-1: slide merges edge pair once, scores sum, spawns 1.
    test(
      'should_merge_once_score_sum_and_spawn_one_tile_when_sliding_validly',
      () {
        // Arrange
        final fourTwoTwoApi = MergeTestApi().givenEngineWithState(
          MergeMother.rowOfFourTwoTwo(),
        );
        final parallelApi = MergeTestApi().givenEngineWithState(
          MergeMother.twoParallelPairsOfTwos(),
        );

        // Act
        fourTwoTwoApi.whenSliding(MergeDirectionFixture.east);
        parallelApi.whenSliding(MergeDirectionFixture.east);

        // Assert
        fourTwoTwoApi
            .thenTilesMergedEmitted(4)
            .thenScoreEquals(4)
            .thenCellsContain({
              MergeCoordFixture.eastTwo: 4,
              MergeCoordFixture.eastOne: 4,
            })
            .thenTurnAddedOneSpawnedTile(expectedBeforeSpawn: 2);
        parallelApi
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

    // UC-001 A2: TargetReached emitted once; game stays ongoing and subsequent turns omit it.
    test(
      'should_emit_target_reached_once_and_keep_ongoing_when_target_is_formed',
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

        // Act again: reaching >= target on a later turn does not re-emit TargetReached.
        api.whenSliding(MergeDirectionFixture.west);
        api.thenTargetReachedWasNotReEmitted();
      },
    );

    // UC-001 A3: full board with no valid moves evaluates to defeat; adjacent pair stays ongoing.
    test('should_evaluate_defeat_only_when_full_board_has_no_valid_slide', () {
      // Arrange
      final defeatApi = MergeTestApi().givenEngineWithState(
        MergeMother.fullBoardWithNoMerges(),
      );
      final ongoingApi = MergeTestApi().givenEngineWithState(
        MergeMother.fullBoardWithOneMergeablePair(),
      );

      // Act & Assert
      defeatApi.thenOutcomeIsDefeat();
      ongoingApi.thenOutcomeIsOngoing();
    });

    // UC-001 BR-001-2: undo restores exact RNG cursor so replaying the slide gives identical spawn.
    test('should_spawn_identical_tile_at_identical_coord_when_slide_is_undone_and_replayed', () {
      // Arrange
      final api = MergeTestApi().givenInitialState();

      // Act
      api.whenSlidingAndUndoing(MergeDirectionFixture.east);
      api.thenRestoredPreTurnRandomCursor();
      api.whenReplayingSlide(MergeDirectionFixture.east);

      // Assert
      api.thenReplayedTurnMatchesFirstTurnIdentically();
    });
  });
}
