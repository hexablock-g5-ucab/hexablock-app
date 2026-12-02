import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import 'testing_api/slide_merge_testing_api.dart';

void main() {
  group('UC-001 Slide and merge resolver', () {
    for (final direction in HexDirection.values) {
      // Main flow step 2: every tile slides as far as possible toward the edge.
      test('should_move_tile_to_board_edge_when_sliding_${direction.name}', () {
        // Arrange
        final slide = SlideMergeTestApi().givenASingleCenterTile();

        // Act
        slide.whenSliding(direction);

        // Assert
        slide
            .thenTheSlideChangedTheBoard()
            .thenTheSingleTileLandedOnTheEdge(direction)
            .thenTheMergeCountIs(0)
            .thenTheMergedValueIs(0);
      });
    }

    // Main flow steps 3-4: colliding equal tiles merge and report produced value.
    test(
      'should_merge_pair_into_double_value_when_two_equal_tiles_collide',
      () {
        // Arrange
        final slide = SlideMergeTestApi().givenAPairOfEqualTiles();

        // Act
        slide.whenSliding(HexDirection.east);

        // Assert
        slide
            .thenTheSlideChangedTheBoard()
            .thenTheBoardHasTileValues({(2, 0): 4})
            .thenTheMergeCountIs(1)
            .thenTheMergedValueIs(4);
      },
    );

    // BR-001-1: a merged tile never merges again in the same slide (2,2,4 -> 4,4).
    test('should_merge_each_tile_once_when_two_two_four_slides_east', () {
      // Arrange
      final slide = SlideMergeTestApi().givenARowOfTwoTwoFour();

      // Act
      slide.whenSliding(HexDirection.east);

      // Assert
      slide
          .thenTheSlideChangedTheBoard()
          .thenTheBoardHasTileValues({(2, 0): 4, (1, 0): 4})
          .thenTheMergeCountIs(1)
          .thenTheMergedValueIs(4);
    });

    // BR-001-1: when the edge pair merges first (2,2 -> 4), a trailing 4 stops before it.
    test(
      'should_not_chain_merge_when_trailing_four_hits_newly_merged_four',
      () {
        // Arrange
        final slide = SlideMergeTestApi().givenARowOfFourTwoTwo();

        // Act
        slide.whenSliding(HexDirection.east);

        // Assert
        slide
            .thenTheSlideChangedTheBoard()
            .thenTheBoardHasTileValues({(2, 0): 4, (1, 0): 4})
            .thenTheMergeCountIs(1)
            .thenTheMergedValueIs(4);
      },
    );

    // BR-001-1: 4,4,8 -> 8,8 (not 16).
    test('should_merge_each_tile_once_when_four_four_eight_slides_east', () {
      // Arrange
      final slide = SlideMergeTestApi().givenARowOfFourFourEight();

      // Act
      slide.whenSliding(HexDirection.east);

      // Assert
      slide
          .thenTheSlideChangedTheBoard()
          .thenTheBoardHasTileValues({(2, 0): 8, (1, 0): 8})
          .thenTheMergeCountIs(1)
          .thenTheMergedValueIs(8);
    });

    // Edge-priority tie-break: 2,2,2 -> 4,2 with 4 closest to target edge.
    test('should_merge_edge_pair_first_when_three_equal_tiles_slide', () {
      // Arrange
      final slide = SlideMergeTestApi().givenARowOfThreeEqualTiles();

      // Act
      slide.whenSliding(HexDirection.east);

      // Assert
      slide
          .thenTheSlideChangedTheBoard()
          .thenTheBoardHasTileValues({(2, 0): 4, (1, 0): 2})
          .thenTheMergeCountIs(1)
          .thenTheMergedValueIs(4);
    });

    // Multiple merges in a single line: 2,2,2,2 -> 4,4 (sum = 8, count = 2).
    test(
      'should_sum_merged_values_when_four_equal_tiles_produce_two_merges',
      () {
        // Arrange
        final slide = SlideMergeTestApi().givenARowOfFourEqualTiles();

        // Act
        slide.whenSliding(HexDirection.east);

        // Assert
        slide
            .thenTheSlideChangedTheBoard()
            .thenTheBoardHasTileValues({(2, 0): 4, (1, 0): 4})
            .thenTheMergeCountIs(2)
            .thenTheMergedValueIs(8);
      },
    );

    // Regression against 56668ca: mergedValue must sum across distinct merges (4 + 8 = 12, not max 8).
    test(
      'should_sum_all_merges_instead_of_maximum_when_parallel_rows_merge',
      () {
        // Arrange
        final slide = SlideMergeTestApi().givenTwoParallelMergeablePairs();

        // Act
        slide.whenSliding(HexDirection.east);

        // Assert
        slide
            .thenTheSlideChangedTheBoard()
            .thenTheBoardHasTileValues({(2, 0): 4, (1, 1): 8})
            .thenTheMergeCountIs(2)
            .thenTheMergedValueIs(12);
      },
    );

    // Regression against 56668ca: omitting valueOf must return 0 deterministically, not hashCode.
    test('should_report_zero_merged_value_when_value_extractor_is_omitted', () {
      // Arrange
      final slide = SlideMergeTestApi().givenAPairOfEqualTiles();

      // Act
      slide.whenSlidingWithoutValueExtractor(HexDirection.east);

      // Assert
      slide
          .thenTheSlideChangedTheBoard()
          .thenTheBoardHasTileValues({(2, 0): 4})
          .thenTheMergeCountIs(1)
          .thenTheMergedValueIs(0);
    });

    // Non-mergeable tiles slide together without merging.
    test('should_stop_adjacent_without_merging_when_tiles_cannot_merge', () {
      // Arrange
      final slide = SlideMergeTestApi().givenNonMergeableTilesWithAGap();

      // Act
      slide.whenSliding(HexDirection.east);

      // Assert
      slide
          .thenTheSlideChangedTheBoard()
          .thenTheBoardHasTileValues({(1, 0): 2, (2, 0): 4})
          .thenTheMergeCountIs(0)
          .thenTheMergedValueIs(0);
    });

    // A1: no-op slide leaves board unchanged and reports changed = false.
    test('should_report_unchanged_when_tiles_are_blocked_at_target_edge', () {
      // Arrange
      final slide = SlideMergeTestApi().givenNonMergeableTilesAtTheEastEdge();

      // Act
      slide.whenSliding(HexDirection.east);

      // Assert
      slide
          .thenTheBoardIsUnchanged()
          .thenTheMergeCountIs(0)
          .thenTheMergedValueIs(0);
    });

    // A1: sliding an empty board is a no-op.
    test('should_report_unchanged_when_sliding_an_empty_board', () {
      // Arrange
      final slide = SlideMergeTestApi().givenAnEmptyBoard();

      // Act
      slide.whenSliding(HexDirection.east);

      // Assert
      slide
          .thenTheBoardIsUnchanged()
          .thenTheMergeCountIs(0)
          .thenTheMergedValueIs(0);
    });
  });
}
