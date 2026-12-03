import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/progress_mother.dart';
import '../testing_api/drift_progress_repository_testing_api.dart';

void main() {
  group('UC-004 · FR-012 Progress kept on the device', () {
    // Flow A step 5, FR-012
    test('should_find_the_saved_record_when_the_app_restarts', () async {
      // Arrange
      final device = await DriftProgressRepositoryTestApi()
          .givenAPreviousRunSavedTheLinesRecord();

      // Act
      await device.whenTheLinesProgressIsLoaded();

      // Assert
      device.thenTheLinesRecordIsFound();
    });

    // A4, BR-004-4
    test('should_find_empty_progress_when_nothing_was_stored', () async {
      // Arrange
      final device = DriftProgressRepositoryTestApi().givenNothingIsStored();

      // Act
      await device.whenTheLinesProgressIsLoaded();

      // Assert
      device.thenTheProgressIsEmptyFor(ProgressMother.linesGame());
    });

    // Flow A step 5
    test('should_confirm_the_save_when_the_device_stores_progress', () async {
      // Arrange
      final device = DriftProgressRepositoryTestApi().givenNothingIsStored();

      // Act
      await device.whenTheLinesRecordIsSaved();

      // Assert
      device.thenItIsConfirmed();
    });

    // Flow A step 5: a new record replaces the stored one
    test(
      'should_keep_only_the_latest_record_when_a_game_is_saved_twice',
      () async {
        // Arrange
        final first = await DriftProgressRepositoryTestApi()
            .givenAPreviousRunSavedTheLinesRecord();
        final device = await first.givenALaterRunRaisedTheLinesRecord();

        // Act
        await device.whenTheLinesProgressIsLoaded();

        // Assert
        device.thenTheRaisedLinesRecordIsFound();
      },
    );

    // FR-012, boundary: progress is kept per game
    test(
      'should_find_empty_progress_for_a_game_when_only_another_game_was_saved',
      () async {
        // Arrange
        final device = await DriftProgressRepositoryTestApi()
            .givenAPreviousRunSavedTheLinesRecord();

        // Act
        await device.whenTheSortProgressIsLoaded();

        // Assert
        device.thenTheProgressIsEmptyFor(ProgressMother.sortGame());
      },
    );

    // FR-002, FR-012: level progress is JSON inside the game's row (D5)
    test('should_restore_the_completed_levels_when_the_app_restarts', () async {
      // Arrange
      final device = await DriftProgressRepositoryTestApi()
          .givenAPreviousRunSavedTheCompletedSortLevels();

      // Act
      await device.whenTheSortProgressIsLoaded();

      // Assert
      device.thenTheCompletedSortLevelsCanBeRestored();
    });

    // A5, BR-004-5 (D3)
    test(
      'should_report_corrupt_progress_when_the_stored_data_is_not_json',
      () async {
        // Arrange
        final device = await DriftProgressRepositoryTestApi()
            .givenTheStoredLinesProgressIsNotJson();

        // Act
        await device.whenTheLinesProgressIsLoaded();

        // Assert
        device.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A5, BR-004-5 (D3), boundary: valid JSON that is not an object
    test(
      'should_report_corrupt_progress_when_the_stored_data_is_a_json_list',
      () async {
        // Arrange
        final device = await DriftProgressRepositoryTestApi()
            .givenTheStoredLinesProgressIsAJsonList();

        // Act
        await device.whenTheLinesProgressIsLoaded();

        // Assert
        device.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A5, BR-004-5 (D3), boundary: Progress.data holds no null value
    test(
      'should_report_corrupt_progress_when_the_stored_object_holds_a_null',
      () async {
        // Arrange
        final device = await DriftProgressRepositoryTestApi()
            .givenTheStoredLinesProgressHoldsANull();

        // Act
        await device.whenTheLinesProgressIsLoaded();

        // Assert
        device.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A6, BR-004-6
    test(
      'should_report_unavailable_when_the_device_cannot_read_progress',
      () async {
        // Arrange
        final device = await DriftProgressRepositoryTestApi()
            .givenTheDeviceStorageFails();

        // Act
        await device.whenTheLinesProgressIsLoaded();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A6, BR-004-6
    test(
      'should_report_unavailable_when_the_device_cannot_save_progress',
      () async {
        // Arrange
        final device = await DriftProgressRepositoryTestApi()
            .givenTheDeviceStorageFails();

        // Act
        await device.whenTheLinesRecordIsSaved();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // An Error is a defect and propagates, as in LocalSessionStore
    test(
      'should_let_a_defect_propagate_when_the_database_adapter_breaks',
      () async {
        // Arrange
        final device = DriftProgressRepositoryTestApi()
            .givenTheDatabaseAdapterHasADefect();

        // Act
        await device.whenTheLinesProgressIsLoadedDespiteTheDefect();

        // Assert
        device.thenTheDefectPropagates();
      },
    );
  });
}
