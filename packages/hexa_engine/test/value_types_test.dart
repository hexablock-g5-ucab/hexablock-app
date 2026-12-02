import 'package:test/test.dart';

import 'testing_api/value_types_testing_api.dart';

// Identifiers, optional values and the result of a game, as in the class
// model (GameId, LevelId, Optional, GameResult).
void main() {
  group('FR-012 Identifiers and optional values', () {
    // Class model: an optional level that is given holds it.
    test('should_hold_the_level_when_a_level_is_given', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenALevelIsGiven();

      // Assert
      values.thenTheLevelIsPresent();
    });

    // Class model: an optional level that is not given holds nothing.
    test('should_hold_no_level_when_no_level_is_given', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenNoLevelIsGiven();

      // Assert
      values.thenNoLevelIsPresent();
    });

    // Class model: two optionals holding equal levels are equal.
    test('should_be_equal_when_two_optionals_hold_the_same_level', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenTwoSomesWithTheSameLevelAreCompared();

      // Assert
      values.thenTheyAreEqualWithTheSameHash();
    });

    // Class model: two optionals holding different levels are different.
    test('should_be_different_when_two_optionals_hold_different_levels', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenTwoSomesWithDifferentLevelsAreCompared();

      // Assert
      values.thenTheyAreDifferent();
    });

    // FR-012: a game is identified by its value.
    test('should_be_equal_when_two_game_ids_hold_the_same_value', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenTwoGameIdsWithTheSameValueAreCompared();

      // Assert
      values.thenTheyAreEqualWithTheSameHash();
    });

    test('should_be_different_when_two_game_ids_hold_different_values', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenTwoDifferentGameIdsAreCompared();

      // Assert
      values.thenTheyAreDifferent();
    });

    // FR-012: a level is identified by its value.
    test('should_be_equal_when_two_level_ids_hold_the_same_value', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenTwoLevelIdsWithTheSameValueAreCompared();

      // Assert
      values.thenTheyAreEqualWithTheSameHash();
    });

    test('should_be_different_when_two_level_ids_hold_different_values', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenTwoDifferentLevelIdsAreCompared();

      // Assert
      values.thenTheyAreDifferent();
    });

    // Class model: the identifiers exist so they cannot be confused.
    test(
      'should_be_different_when_a_game_id_and_a_level_id_hold_the_same_value',
      () {
        // Arrange
        final values = ValueTypesTestApi();

        // Act
        values.whenAGameIdIsComparedWithALevelIdOfTheSameValue();

        // Assert
        values.thenTheyAreDifferent();
      },
    );
  });

  group('FR-012 Result of a game', () {
    // FR-012: a result without a level keeps its data and has no level.
    test('should_keep_its_data_and_have_no_level_when_none_is_given', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenAResultWithoutALevelIsCreated();

      // Assert
      values.thenTheResultIsAccepted().thenTheResultHasNoLevel();
    });

    // FR-012 (boundary): a game can end with no moves and no time.
    test(
      'should_accept_the_result_when_no_move_was_played_and_no_time_passed',
      () {
        // Arrange
        final values = ValueTypesTestApi();

        // Act
        values.whenAResultWithNoMovesAndNoTimeIsCreated();

        // Assert
        values.thenTheResultIsAccepted();
      },
    );

    // FR-012: a move count cannot be negative.
    test('should_reject_the_result_when_the_moves_are_negative', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenAResultWithNegativeMovesIsCreated();

      // Assert
      values.thenTheResultIsRejected();
    });

    // FR-012: an elapsed time cannot be negative.
    test('should_reject_the_result_when_the_time_is_negative', () {
      // Arrange
      final values = ValueTypesTestApi();

      // Act
      values.whenAResultWithNegativeTimeIsCreated();

      // Assert
      values.thenTheResultIsRejected();
    });
  });
}
