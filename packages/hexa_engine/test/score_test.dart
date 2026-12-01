import 'package:test/test.dart';

import 'mothers/score_mother.dart';
import 'testing_api/score_testing_api.dart';

void main() {
  group('FR-008 Score', () {
    // FR-008: points add to the total.
    test('should_raise_the_total_when_points_are_added', () {
      // Arrange
      final score = ScoreTestApi().givenATotalOfTen();

      // Act
      score.whenPointsAreAdded();

      // Assert
      score.thenTheTotalIs(ScoreMother.tenPlusPoints());
    });

    // BR-001-2: the score is a value object, so a snapshot keeps its total.
    test('should_keep_the_original_total_when_points_are_added', () {
      // Arrange
      final score = ScoreTestApi().givenATotalOfTen();

      // Act
      score.whenPointsAreAdded();

      // Assert
      score.thenTheOriginalTotalIsUnchanged();
    });

    // FR-008: two totals with the same value are the same score.
    test('should_be_equal_when_two_totals_hold_the_same_value', () {
      // Arrange
      final score = ScoreTestApi().givenATotalOfTen();

      // Act
      score.whenComparedWithAnotherTotalOfTen();

      // Assert
      score.thenTheyAreEqualWithTheSameHash();
    });

    // FR-008: totals rank by value.
    test('should_rank_the_lower_total_first_when_totals_are_ranked', () {
      // Arrange
      final score = ScoreTestApi();

      // Act
      score.whenTotalsAreRanked();

      // Assert
      score.thenTheLowerTotalComesFirst();
    });

    // FR-008: a new game starts at zero.
    test('should_start_at_zero_when_no_total_is_given', () {
      // Arrange
      final score = ScoreTestApi();

      // Act
      score.whenNoTotalIsGiven();

      // Assert
      score.thenTheTotalIs(ScoreMother.zero());
    });
  });

  group('FR-008 Bonus multiplier', () {
    // FR-008: the bonus multiplies the points of the decorated policy.
    test('should_multiply_the_points_of_the_policy_it_decorates', () {
      // Arrange
      final score = ScoreTestApi()
          .givenAPolicyScoringThePlacedValue()
          .givenAFactorOf(ScoreMother.doubleBonus());

      // Act
      score.whenTheBonusScoresATurnPlacing(ScoreMother.fivePoints());

      // Assert
      score.thenThePointsAre(10);
    });

    // FR-008 (boundary): a half point rounds up (5 × 1.5 = 7.5).
    test('should_round_up_when_the_bonus_leaves_half_a_point', () {
      // Arrange
      final score = ScoreTestApi()
          .givenAPolicyScoringThePlacedValue()
          .givenAFactorOf(ScoreMother.oneAndAHalf());

      // Act
      score.whenTheBonusScoresATurnPlacing(ScoreMother.fivePoints());

      // Assert
      score.thenThePointsAre(8);
    });

    // FR-008 (boundary): less than half a point rounds down (3 × 1.1 = 3.3).
    test('should_round_down_when_the_bonus_leaves_less_than_half_a_point', () {
      // Arrange
      final score = ScoreTestApi()
          .givenAPolicyScoringThePlacedValue()
          .givenAFactorOf(ScoreMother.tenPercent());

      // Act
      score.whenTheBonusScoresATurnPlacing(ScoreMother.threePoints());

      // Assert
      score.thenThePointsAre(3);
    });

    // FR-008: the decorated policy sees the states before and after the turn.
    test(
      'should_score_from_the_states_of_the_turn_when_the_policy_uses_them',
      () {
        // Arrange
        final score = ScoreTestApi()
            .givenAPolicyScoringTheTilesAdded()
            .givenAFactorOf(ScoreMother.triple());

        // Act
        score.whenTheBonusScoresATurnFromOneTileToThree();

        // Assert
        score.thenThePointsAre(6);
      },
    );

    // FR-008: a bonus must be a positive, finite factor.
    for (final invalid in ScoreMother.invalidFactors().entries) {
      test('should_reject_the_bonus_when_the_factor_is_${invalid.key}', () {
        // Arrange
        final score = ScoreTestApi().givenAFactorOf(invalid.value);

        // Act
        score.whenTheBonusIsCreated();

        // Assert
        score.thenTheBonusIsRejected();
      });
    }
  });
}
