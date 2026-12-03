import 'package:flutter_test/flutter_test.dart';

import '../testing_api/persistence_composition_testing_api.dart';

void main() {
  group(
    'UC-004 · FR-012, FR-017 Persistence built by the composition root',
    () {
      // A4, BR-004-4
      test(
        'should_find_empty_progress_when_the_app_is_freshly_installed',
        () async {
          // Arrange
          final app = PersistenceCompositionTestApi().givenAFreshInstall();

          // Act
          await app.whenTheLinesProgressIsLoaded();

          // Assert
          app.thenTheProgressIsEmpty();
        },
      );

      // UC-004 Flow A step 5, FR-012
      test('should_find_the_record_saved_through_the_composed_store', () async {
        // Arrange
        final app = await PersistenceCompositionTestApi()
            .givenTheLinesRecordWasSaved();

        // Act
        await app.whenTheLinesProgressIsLoaded();

        // Assert
        app.thenTheLinesRecordIsFound();
      });

      // UC-004 Flow A step 6, FR-017
      test('should_find_the_score_queued_through_the_composed_queue', () async {
        // Arrange
        final app = await PersistenceCompositionTestApi()
            .givenALinesScoreWasQueued();

        // Act
        await app.whenThePendingLinesScoresAreListed();

        // Assert
        app.thenTheLinesScoreIsPending();
      });

      // D2: one progress store per app, so saves and sync stay in order
      test('should_hand_every_use_case_the_same_progress_store', () {
        // Arrange
        final app = PersistenceCompositionTestApi().givenAFreshInstall();

        // Act
        app.whenTwoUseCasesAskForTheProgressStore();

        // Assert
        app.thenBothGetTheSameStore();
      });
    },
  );
}
