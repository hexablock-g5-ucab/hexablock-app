import 'package:flutter_test/flutter_test.dart';

import '../testing_api/progress_summary_testing_api.dart';

void main() {
  group('UC-004 / FR-012 Best score summary', () {
    test('should_show_zero_when_game_is_unknown', () async {
      // Arrange
      final api = ProgressSummaryTestApi().givenUnknownGame();

      // Act
      await api.whenReadingBestScore();

      // Assert
      api.thenTheSummaryIs(0);
    });

    test('should_show_zero_when_storage_is_unavailable', () async {
      // Arrange
      final api = ProgressSummaryTestApi().givenStorageUnavailable();

      // Act
      await api.whenReadingBestScore();

      // Assert
      api.thenTheSummaryIs(0);
    });

    test('should_show_zero_when_there_is_no_saved_progress', () async {
      // Arrange
      final api = ProgressSummaryTestApi();

      // Act
      await api.whenReadingBestScore();

      // Assert
      api.thenTheSummaryIs(0);
    });

    test('should_show_zero_when_saved_progress_cannot_be_restored', () async {
      // Arrange
      final api = ProgressSummaryTestApi().givenStoredValue(
        'bestScore',
        'invalid',
      );

      // Act
      await api.whenReadingBestScore();

      // Assert
      api.thenTheSummaryIs(0);
    });

    test('should_show_zero_when_model_returns_a_non_integer_record', () async {
      // Arrange
      final api = ProgressSummaryTestApi().givenModelSummary(
        'bestScore',
        'invalid',
      );

      // Act
      await api.whenReadingBestScore();

      // Assert
      api.thenTheSummaryIs(0);
    });

    test('should_show_zero_when_model_returns_a_negative_record', () async {
      // Arrange
      final api = ProgressSummaryTestApi().givenModelSummary('bestScore', -1);

      // Act
      await api.whenReadingBestScore();

      // Assert
      api.thenTheSummaryIs(0);
    });
  });

  group('UC-004 / FR-012 Completed levels summary', () {
    test('should_show_zero_completed_levels_when_game_is_unknown', () async {
      // Arrange
      final api = ProgressSummaryTestApi().givenUnknownGame();

      // Act
      await api.whenReadingCompletedLevelCount();

      // Assert
      api.thenTheSummaryIs(0);
    });

    test(
      'should_show_zero_completed_levels_when_storage_is_unavailable',
      () async {
        // Arrange
        final api = ProgressSummaryTestApi()
            .givenSortModule()
            .givenStorageUnavailable();

        // Act
        await api.whenReadingCompletedLevelCount();

        // Assert
        api.thenTheSummaryIs(0);
      },
    );

    test(
      'should_show_zero_completed_levels_when_there_is_no_saved_progress',
      () async {
        // Arrange
        final api = ProgressSummaryTestApi().givenSortModule();

        // Act
        await api.whenReadingCompletedLevelCount();

        // Assert
        api.thenTheSummaryIs(0);
      },
    );

    test(
      'should_show_zero_completed_levels_when_saved_levels_cannot_be_restored',
      () async {
        // Arrange
        final api = ProgressSummaryTestApi().givenSortModule().givenStoredValue(
          'completed',
          'invalid',
        );

        // Act
        await api.whenReadingCompletedLevelCount();

        // Assert
        api.thenTheSummaryIs(0);
      },
    );

    test(
      'should_show_zero_completed_levels_when_model_returns_a_non_list',
      () async {
        // Arrange
        final api = ProgressSummaryTestApi()
            .givenSortModule()
            .givenModelSummary('completed', 'invalid');

        // Act
        await api.whenReadingCompletedLevelCount();

        // Assert
        api.thenTheSummaryIs(0);
      },
    );
  });
}
