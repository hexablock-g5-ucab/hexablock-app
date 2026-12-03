import 'package:flutter_test/flutter_test.dart';

import '../mothers/api_address_mother.dart';
import '../testing_api/network_composition_testing_api.dart';

void main() {
  group('UC-003 · FR-015, FR-016 App composed against the API', () {
    // Precondition, BR-003-8
    test(
      'should_sign_in_against_the_deployed_api_when_no_address_is_configured',
      () async {
        // Arrange
        final app = NetworkCompositionTestApi()
            .givenNoAddressIsConfigured()
            .givenTheServerIssuesAToken();

        // Act
        await app.whenThePlayerSignsIn();

        // Assert
        app.thenItSucceeds().thenTheRequestWentTo(
          ApiAddressMother.deployedSignInEndpoint(),
        );
      },
    );

    // BR-003-8, boundary
    test(
      'should_keep_the_path_prefix_when_the_configured_address_has_one',
      () async {
        // Arrange
        final app = NetworkCompositionTestApi()
            .givenTheConfiguredAddressHasAPathPrefix()
            .givenTheServerIssuesAToken();

        // Act
        await app.whenThePlayerSignsIn();

        // Assert
        app.thenTheRequestWentTo(ApiAddressMother.signInEndpointUnderPrefix());
      },
    );

    // Precondition (D6), boundary: one test per kind of bad address
    for (final (condition, address) in ApiAddressMother.notWebAddresses()) {
      test('should_refuse_to_start_when_the_configured_address_$condition', () {
        // Arrange
        final app = NetworkCompositionTestApi().givenTheConfiguredAddressIs(
          address,
        );

        // Act
        app.whenTheAppIsComposed();

        // Assert
        app.thenTheAppRefusesTheAddress();
      });
    }

    // Precondition (D6), boundary
    test('should_accept_a_plain_http_address_for_local_development', () async {
      // Arrange
      final app = NetworkCompositionTestApi()
          .givenTheConfiguredAddressIsForLocalDevelopment()
          .givenTheServerIssuesAToken();

      // Act
      await app.whenThePlayerSignsIn();

      // Assert
      app.thenItSucceeds().thenTheRequestWentTo(
        ApiAddressMother.localSignInEndpoint(),
      );
    });

    // Precondition (D5), BR-003-2: the storage seam for the login tests
    test(
      'should_sync_with_the_session_saved_in_the_injected_device_storage',
      () async {
        // Arrange
        final saved = await NetworkCompositionTestApi()
            .givenASessionWasSavedInAnInjectedDeviceStorage();
        final app = saved.givenTheServerMergesTheLinesProgress();

        // Act
        await app.whenTheLinesProgressIsSynced();

        // Assert
        app.thenItSucceeds().thenTheRequestCarriedTheStoredSession();
      },
    );

    // Main flow steps 4 and 6, BR-003-2
    test(
      'should_sync_with_the_token_saved_on_the_device_when_the_app_is_composed',
      () async {
        // Arrange
        final saved = await NetworkCompositionTestApi()
            .givenNoAddressIsConfigured()
            .givenAPreviousRunSavedASession();
        final app = saved.givenTheServerMergesTheLinesProgress();

        // Act
        await app.whenTheLinesProgressIsSynced();

        // Assert
        app
            .thenItSucceeds()
            .thenTheRequestWentTo(
              ApiAddressMother.deployedLinesProgressEndpoint(),
            )
            .thenTheRequestCarriedTheStoredSession();
      },
    );

    // FR-017, BR-003-10: the composed app reads the public leaderboard
    test('should_read_the_leaderboard_from_the_deployed_api_when_no_address_is_configured', () async {
      // Arrange
      final app = NetworkCompositionTestApi()
          .givenNoAddressIsConfigured()
          .givenTheServerRanksTheLinesPlayers();

      // Act
      await app.whenTheLinesLeaderboardIsRead();

      // Assert
      app.thenItSucceeds().thenTheRequestWentTo(
        ApiAddressMother.deployedLinesLeaderboardEndpoint(),
      );
    });

    // A7: a silent server ends in unavailable after these timeouts
    test(
      'should_stop_waiting_for_a_silent_server_after_the_agreed_timeouts',
      () async {
        // Arrange
        final app = NetworkCompositionTestApi().givenTheServerIssuesAToken();

        // Act
        await app.whenThePlayerSignsIn();

        // Assert
        app.thenTheRequestWaitsNoLongerThanAgreed();
      },
    );
  });
}
