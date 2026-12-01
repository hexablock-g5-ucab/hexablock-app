import 'package:test/test.dart';

import 'testing_api/random_testing_api.dart';

void main() {
  group('NFR-008 Reproducible random generation', () {
    // NFR-008: a seed fixes the sequence.
    test('should_draw_the_same_sequence_when_two_generators_share_a_seed', () {
      // Arrange
      final random = RandomTestApi().givenTwoGeneratorsWithTheSameSeed();

      // Act
      random.whenBothDrawASequence();

      // Assert
      random.thenBothSequencesMatch();
    });

    // NFR-008: the seed matters.
    test('should_draw_different_sequences_when_the_seeds_differ', () {
      // Arrange
      final random = RandomTestApi().givenTwoGeneratorsWithDifferentSeeds();

      // Act
      random.whenBothDrawASequence();

      // Assert
      random.thenTheSequencesDiffer();
    });

    // NFR-008: every bit of the seed matters (boundary).
    test(
      'should_draw_different_sequences_when_the_seeds_differ_only_above_bit_31',
      () {
        // Arrange
        final random = RandomTestApi()
            .givenTwoGeneratorsWhoseSeedsDifferOnlyAboveBit31();

        // Act
        random.whenBothDrawASequence();

        // Assert
        random.thenTheSequencesDiffer();
      },
    );

    // NFR-008, BR-001-2: seed and cursor restore the position (undo, resume).
    test('should_continue_the_original_sequence_when_rebuilt_from_its_seed_and_cursor', () {
      // Arrange
      final random = RandomTestApi()
          .givenAGeneratorRebuiltFromTheSeedAndCursorOfAnother();

      // Act
      random.whenBothDrawASequence();

      // Assert
      random.thenBothSequencesMatch();
    });

    // BR-001-2: a snapshot copy replays the same draws.
    test('should_continue_the_same_sequence_when_drawing_from_a_copy', () {
      // Arrange
      final random = RandomTestApi().givenAGeneratorAndItsCopyAfterSomeDraws();

      // Act
      random.whenBothDrawASequence();

      // Assert
      random.thenBothSequencesMatch();
    });

    // BR-001-2, UC-002 A1: drawing from a copy leaves the original as it was.
    test('should_leave_the_original_untouched_when_drawing_from_its_copy', () {
      // Arrange
      final random = RandomTestApi().givenAGeneratorAndItsCopyAfterSomeDraws();

      // Act
      random.whenOnlyTheCopyDrawsASequence();

      // Assert
      random.thenTheOriginalHasNotMoved();
    });

    // NFR-008: integers fall in [0, max).
    test('should_stay_between_zero_and_max_when_drawing_integers', () {
      // Arrange
      final random = RandomTestApi().givenAGenerator();

      // Act
      random.whenItDrawsManyIntegersBelowASmallMax();

      // Assert
      random
          .thenEveryIntegerIsBetweenZeroAndTheMax()
          .thenEveryValueBelowTheMaxAppears();
    });

    // NFR-008: integers fall in [0, max) (boundary max = 1).
    test('should_always_draw_zero_when_max_is_one', () {
      // Arrange
      final random = RandomTestApi().givenAGenerator();

      // Act
      random.whenItDrawsManyIntegersBelowOne();

      // Assert
      random.thenEveryIntegerIsZero();
    });

    // NFR-008: doubles fall in [0, 1).
    test('should_stay_in_the_unit_interval_when_drawing_doubles', () {
      // Arrange
      final random = RandomTestApi().givenAGenerator();

      // Act
      random.whenItDrawsManyDoubles();

      // Assert
      random
          .thenEveryDoubleIsInTheUnitInterval()
          .thenTheDoublesSpreadAcrossTheInterval();
    });

    // NFR-008: the cursor counts draws of both kinds.
    test('should_count_every_draw_when_drawing_integers_and_doubles', () {
      // Arrange
      final random = RandomTestApi().givenAGenerator();

      // Act
      random.whenItDrawsIntegersAndDoublesInTurn();

      // Assert
      random.thenTheCursorCountsEveryDraw();
    });

    // NFR-008: a new generator starts at the beginning of its sequence.
    test('should_start_at_cursor_zero_when_created_from_a_seed', () {
      // Arrange
      final random = RandomTestApi();

      // Act
      random.whenCreatedFromASeed();

      // Assert
      random.thenTheCursorIsZero();
    });

    // NFR-008: a bound of zero is rejected.
    test('should_reject_the_draw_when_max_is_zero', () {
      // Arrange
      final random = RandomTestApi().givenAGenerator();

      // Act
      random.whenItDrawsBelowZero();

      // Assert
      random.thenTheDrawIsRejected();
    });

    // NFR-008: a negative bound is rejected.
    test('should_reject_the_draw_when_max_is_negative', () {
      // Arrange
      final random = RandomTestApi().givenAGenerator();

      // Act
      random.whenItDrawsBelowANegativeMax();

      // Assert
      random.thenTheDrawIsRejected();
    });

    // UC-002 A1: a rejected draw does not consume randomness.
    test('should_keep_the_cursor_when_a_draw_is_rejected', () {
      // Arrange
      final random = RandomTestApi().givenAGeneratorThatHasDrawnSeveralTimes();

      // Act
      random.whenItDrawsBelowZero();

      // Assert
      random.thenTheCursorIsUnchanged();
    });

    // NFR-008: a position before the start does not exist.
    test('should_reject_the_generator_when_the_cursor_is_negative', () {
      // Arrange
      final random = RandomTestApi();

      // Act
      random.whenCreatedWithANegativeCursor();

      // Assert
      random.thenTheGeneratorIsRejected();
    });
  });
}
