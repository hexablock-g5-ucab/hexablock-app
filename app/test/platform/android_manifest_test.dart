import 'package:flutter_test/flutter_test.dart';

import '../testing_api/android_manifest_testing_api.dart';

void main() {
  group('UC-003 · Android backup of the account data', () {
    // BR-003-13: a restored backup must not bring back signed-out data
    test('should_disable_auto_backup_when_the_release_app_is_packaged', () {
      // Arrange
      final api = AndroidManifestTestApi();

      // Act
      api.whenReadingTheReleaseManifest();

      // Assert
      api.thenAutoBackupIsDisabled();
    });
  });
}
