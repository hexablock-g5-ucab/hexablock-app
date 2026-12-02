import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../testing_api/local_session_store_testing_api.dart';

void main() {
  group('UC-003 · FR-015 Session kept on the device', () {
    // A4, BR-003-1
    test('should_keep_the_player_signed_in_when_the_app_restarts', () async {
      // Arrange
      final device = await LocalSessionStoreTestApi()
          .givenAPreviousRunSavedASession();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenTheStoredSessionIsFound();
    });

    // A4, BR-003-1
    test('should_find_no_session_when_nothing_was_stored', () async {
      // Arrange
      final device = LocalSessionStoreTestApi().givenNothingIsStored();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenNoSessionIsFound();
    });

    // BR-003-1, boundary
    test('should_find_no_session_when_the_stored_token_is_empty', () async {
      // Arrange
      final device = await LocalSessionStoreTestApi()
          .givenAPreviousRunSavedAnEmptyToken();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenNoSessionIsFound();
    });

    // Main scenario, step 4
    test(
      'should_confirm_the_save_when_the_device_stores_the_session',
      () async {
        // Arrange
        final device = LocalSessionStoreTestApi().givenNothingIsStored();

        // Act
        await device.whenASessionIsSaved();

        // Assert
        device.thenItIsConfirmed();
      },
    );

    // A11
    test('should_confirm_the_sign_out_when_the_session_is_cleared', () async {
      // Arrange
      final device = await LocalSessionStoreTestApi()
          .givenAPreviousRunSavedASession();

      // Act
      await device.whenTheSessionIsCleared();

      // Assert
      device.thenItIsConfirmed();
    });

    // A11
    test('should_find_no_session_when_the_player_signed_out', () async {
      // Arrange
      final saved = await LocalSessionStoreTestApi()
          .givenAPreviousRunSavedASession();
      final device = await saved.givenThePlayerSignedOut();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenNoSessionIsFound();
    });

    // A10
    test(
      'should_report_unavailable_when_the_device_cannot_read_the_session',
      () async {
        // Arrange
        final device = LocalSessionStoreTestApi().givenTheDeviceStorageFails();

        // Act
        await device.whenTheSessionIsRead();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A10
    test(
      'should_report_unavailable_when_the_device_cannot_save_the_session',
      () async {
        // Arrange
        final device = LocalSessionStoreTestApi().givenTheDeviceStorageFails();

        // Act
        await device.whenASessionIsSaved();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A10
    test(
      'should_report_unavailable_when_the_device_cannot_clear_the_session',
      () async {
        // Arrange
        final device = LocalSessionStoreTestApi().givenTheDeviceStorageFails();

        // Act
        await device.whenTheSessionIsCleared();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // BR-003-9
    test(
      'should_let_a_defect_propagate_when_the_storage_adapter_breaks',
      () async {
        // Arrange
        final device = LocalSessionStoreTestApi()
            .givenTheStorageAdapterHasADefect();

        // Act
        await device.whenTheSessionIsReadDespiteTheDefect();

        // Assert
        device.thenTheDefectPropagates();
      },
    );
  });
}
