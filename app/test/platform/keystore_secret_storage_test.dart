import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';

import '../testing_api/keystore_storage_testing_api.dart';

void main() {
  group('UC-003 · FR-015 Session kept in the device keystore', () {
    // A4, BR-003-1
    test('should_keep_the_player_signed_in_when_the_app_restarts', () async {
      // Arrange
      final device = await KeystoreStorageTestApi()
          .givenAPreviousRunSavedASession();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenTheStoredSessionIsFound();
    });

    // A4, BR-003-1
    test('should_find_no_session_when_the_device_holds_none', () async {
      // Arrange
      final device = KeystoreStorageTestApi().givenNothingIsStored();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenNoSessionIsFound();
    });

    // A11
    test('should_find_no_session_after_the_player_signs_out', () async {
      // Arrange
      final saved = await KeystoreStorageTestApi()
          .givenAPreviousRunSavedASession();
      final device = await saved.givenThePlayerSignedOut();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenNoSessionIsFound();
    });

    // A10
    test('should_report_unavailable_when_the_keystore_fails_to_read', () async {
      // Arrange
      final device = KeystoreStorageTestApi().givenTheKeystoreFails();

      // Act
      await device.whenTheSessionIsRead();

      // Assert
      device.thenTheFailureIs(FailureKind.unavailable);
    });

    // A10
    test('should_report_unavailable_when_the_keystore_fails_to_save', () async {
      // Arrange
      final device = KeystoreStorageTestApi().givenTheKeystoreFails();

      // Act
      await device.whenASessionIsSaved();

      // Assert
      device.thenTheFailureIs(FailureKind.unavailable);
    });

    // A10, A11
    test(
      'should_report_unavailable_when_the_keystore_fails_to_clear',
      () async {
        // Arrange
        final device = KeystoreStorageTestApi().givenTheKeystoreFails();

        // Act
        await device.whenTheSessionIsCleared();

        // Assert
        device.thenTheFailureIs(FailureKind.unavailable);
      },
    );
  });
}
