import 'package:flutter_test/flutter_test.dart';

import '../testing_api/auth_composition_testing_api.dart';

void main() {
  group('UC-003 / FR-015 · Auth composition', () {
    // Main flow 1-4, then D3: the session is kept and progress synced
    test('should_store_the_session_and_sync_progress_with_its_token_when_the_player_signs_in', () async {
      // Arrange
      final api = AuthCompositionTestApi()
          .givenTheApiAcceptsTheSignInAndMergesTheProgress();

      // Act
      await api.whenThePlayerSignsIn();

      // Assert
      await api.thenTheIssuedSessionIsStored();
      api.thenTheLinesProgressWasSentWithTheIssuedToken();
    });

    // A1 resolved decision: registering does not sign the player in
    test('should_store_no_session_when_the_player_registers', () async {
      // Arrange
      final api = AuthCompositionTestApi().givenTheApiCreatesTheAccount();

      // Act
      await api.whenThePlayerRegisters();

      // Assert
      await api.thenNoSessionIsStored();
      api.thenOnlyTheRegistrationWasSent();
    });

    // BR-003-6: the password never reaches the logs
    test(
      'should_log_the_sign_in_without_the_password_when_the_player_signs_in',
      () async {
        // Arrange
        final api = AuthCompositionTestApi()
            .givenTheApiAcceptsTheSignInAndMergesTheProgress();

        // Act
        await api.whenThePlayerSignsIn();

        // Assert
        api.thenTheSignInWasLogged().thenNoLogLineContainsThePassword();
      },
    );

    // A11 + logging aspect: sign out is logged and clears the session
    test(
      'should_log_the_sign_out_and_store_no_session_when_the_player_signs_out',
      () async {
        // Arrange
        final api = await AuthCompositionTestApi()
            .givenTheApiMergesTheProgressOnSignOut()
            .givenThePlayerIsSignedIn();

        // Act
        await api.whenThePlayerSignsOut();

        // Assert
        await api.thenNoSessionIsStored();
        api.thenTheSignOutWasLogged().thenNoLogLineContainsTheStoredToken();
      },
    );

    // A11 / BR-003-13: the next account gets nothing of the one that left
    test('should_upload_nothing_of_player_a_when_player_b_signs_in_after_a_signed_out', () async {
      // Arrange
      final api = AuthCompositionTestApi().givenEveryGameOfTheSuite();
      await api.givenPlayerAIsSignedInWithProgress();
      await api.givenPlayerASignedOut();
      api.givenTheApiSignsInANewAccount();

      // Act
      await api.whenThePlayerSignsIn();

      // Assert
      await api.thenTheIssuedSessionIsStored();
      api.thenNothingOfPlayerAWasUploaded();
    });

    // Regression, sync after sign-in: a guest keeps their progress
    test('should_upload_the_guest_progress_when_a_guest_signs_in_for_the_first_time', () async {
      // Arrange
      final api = await AuthCompositionTestApi()
          .givenTheApiAcceptsTheSignInAndMergesTheProgress()
          .givenAGuestHasLinesProgress();

      // Act
      await api.whenThePlayerSignsIn();

      // Assert
      api.thenTheGuestBestWasUploaded();
    });
  });
}
