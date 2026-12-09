import 'package:flutter_test/flutter_test.dart';

import '../testing_api/progress_summary_testing_api.dart';

void main() {
  group('UC-004 Home shows the stored records', () {
    // Flow C: Home reads each game's progress from the store
    testWidgets(
      'should_show_the_best_score_and_completed_levels_when_progress_is_saved',
      (tester) async {
        // Arrange
        final api = ProgressSummaryTestApi(tester)
            .givenSavedProgressInEveryGame();

        // Act
        await api.whenHomeOpens();

        // Assert
        api.thenHomeShowsTheStoredRecords();
      },
    );

    // A8 (BR-004-9): an empty store, the fresh-install state, shows the defaults
    testWidgets('should_show_the_defaults_when_nothing_is_stored_yet', (
      tester,
    ) async {
      // Arrange
      final api = ProgressSummaryTestApi(tester);

      // Act
      await api.whenHomeOpens();

      // Assert
      api.thenHomeShowsTheDefaults();
    });

    // A11 (BR-004-12): a storage failure shows the defaults too
    testWidgets('should_show_the_defaults_when_the_store_is_unavailable', (
      tester,
    ) async {
      // Arrange
      final api = ProgressSummaryTestApi(tester).givenTheStoreIsUnavailable();

      // Act
      await api.whenHomeOpens();

      // Assert
      api.thenHomeShowsTheDefaults();
    });

    // A10 (BR-004-11): stored data the models cannot read shows the defaults
    testWidgets(
      'should_show_the_defaults_when_the_stored_progress_is_corrupted',
      (tester) async {
        // Arrange
        final api = ProgressSummaryTestApi(tester)
            .givenCorruptedProgressInEveryGame();

        // Act
        await api.whenHomeOpens();

        // Assert
        api.thenHomeShowsTheDefaults();
      },
    );

    // AGENTS.md, NFR-006: the read goes through the LoggingUseCase aspect
    testWidgets('should_log_every_progress_read_through_the_logging_aspect', (
      tester,
    ) async {
      // Arrange
      final api = ProgressSummaryTestApi(tester)
          .givenSavedProgressInEveryGame();

      // Act
      await api.whenHomeOpens();

      // Assert
      api.thenEveryReadWasLogged();
    });
  });
}
