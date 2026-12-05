import 'package:test/test.dart';

import '../testing_api/in_memory_persistence_testing_api.dart';

void main() {
  group('UC-004 / UC-005 In-memory persistence', () {
    test('should_load_empty_progress_when_no_record_exists', () async {
      // Arrange
      final api = InMemoryPersistenceTestApi();

      // Act
      await api.whenLoadingLines();

      // Assert
      api.thenLinesProgressIsEmpty();
    });

    test('should_load_the_latest_record_when_a_game_was_saved_twice', () async {
      // Arrange
      final api = await InMemoryPersistenceTestApi()
          .givenTwoVersionsOfTheLinesRecord();

      // Act
      await api.whenLoadingLines();

      // Assert
      api.thenLinesRecordIsTheLatest();
    });

    test(
      'should_list_only_lines_scores_in_order_when_other_games_are_queued',
      () async {
        // Arrange
        final api = await InMemoryPersistenceTestApi().givenScoresForTwoGames();

        // Act
        await api.whenListingLinesScores();

        // Assert
        api.thenOnlyLinesScoresAreListedInOrder();
      },
    );

    test(
      'should_remove_only_the_confirmed_score_when_its_id_is_acknowledged',
      () async {
        // Arrange
        final api = await InMemoryPersistenceTestApi().givenScoresForTwoGames();

        // Act
        await api.whenAcknowledgingFirstLinesScore();

        // Assert
        await api.thenOnlyTheAcknowledgedScoreWasRemoved();
      },
    );
  });
}
