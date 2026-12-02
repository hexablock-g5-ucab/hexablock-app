import 'package:test/test.dart';

import 'testing_api/progress_testing_api.dart';

void main() {
  group('UC-003 · FR-016 Progress exchanged with the server', () {
    // BR-003-3: the progress holds exactly the data it was given.
    test(
      'should_keep_the_original_data_when_the_caller_later_changes_its_map',
      () {
        // Arrange
        final progress = ProgressTestApi()
            .givenTheLinesProgressFromAMapTheCallerKeeps();

        // Act
        progress.whenTheCallerChangesItsMap();

        // Assert
        progress.thenTheProgressStillHoldsTheOriginalData();
      },
    );

    // BR-003-3
    test('should_refuse_the_edit_when_someone_changes_the_progress_data', () {
      // Arrange
      final progress = ProgressTestApi()
          .givenTheLinesProgressFromAMapTheCallerKeeps();

      // Act
      progress.whenSomeoneEditsTheProgressData();

      // Assert
      progress
          .thenTheEditIsRefused()
          .thenTheProgressStillHoldsTheOriginalData();
    });
  });
}
