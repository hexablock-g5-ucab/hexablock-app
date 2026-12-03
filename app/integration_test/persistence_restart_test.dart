// Two-phase check on a phone that the record and the pending score survive
// a restart with no network (D8). From app/, with airplane mode on:
//
//   flutter test integration_test/persistence_restart_test.dart -d <device> --dart-define=PERSISTENCE_PHASE=write
//   adb shell am force-stop com.ucab.hexablock
//   flutter test integration_test/persistence_restart_test.dart -d <device> --dart-define=PERSISTENCE_PHASE=read
//
// Without PERSISTENCE_PHASE every test is skipped.
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'testing_api/persistence_restart_testing_api.dart';

const String _phase = String.fromEnvironment('PERSISTENCE_PHASE');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('UC-004 · FR-012, FR-017 Kept on the phone across a restart', () {
    // Phase write · UC-004 Flow A steps 5 and 6
    testWidgets(
      'should_store_the_record_and_the_score_when_a_lines_game_finishes',
      (tester) async {
        // Arrange
        final device = await PersistenceRestartTestApi()
            .givenTheDeviceHoldsNoLinesProgress();

        // Act
        await device.whenTheLinesGameFinishes();

        // Assert
        device.thenItIsConfirmed();
      },
      skip: _phase != 'write',
    );

    // Phase read · FR-012
    testWidgets('should_find_the_record_when_the_app_restarts', (tester) async {
      // Arrange
      final device = PersistenceRestartTestApi();

      // Act
      await device.whenTheLinesProgressIsLoaded();

      // Assert
      device.thenTheLinesRecordIsFound();
    }, skip: _phase != 'read');

    // Phase read · FR-017
    testWidgets('should_find_the_pending_score_when_the_app_restarts', (
      tester,
    ) async {
      // Arrange
      final device = PersistenceRestartTestApi();

      // Act
      await device.whenThePendingLinesScoresAreListed();

      // Assert
      device.thenOnlyTheFinishedGameIsPending();
    }, skip: _phase != 'read');
  });
}
