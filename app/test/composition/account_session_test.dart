import 'package:flutter_test/flutter_test.dart';

import '../testing_api/account_session_testing_api.dart';

void main() {
  group('UC-003 / FR-015 · Account session from Home', () {
    // A4: a stored session opens the account view, not the form
    testWidgets('should_open_the_account_view_when_the_player_is_signed_in', (
      tester,
    ) async {
      // Arrange
      final api = AccountSessionTestApi(tester);
      await api.givenThePlayerIsSignedIn();
      await api.givenHomeIsOpen();

      // Act
      await api.whenThePlayerOpensTheProfile();

      // Assert
      api.thenTheAccountViewIsVisible();
    });

    // A4: without a session the profile keeps the sign-in form
    testWidgets('should_open_the_sign_in_form_when_the_player_is_signed_out', (
      tester,
    ) async {
      // Arrange
      final api = await AccountSessionTestApi(tester).givenHomeIsOpen();

      // Act
      await api.whenThePlayerOpensTheProfile();

      // Assert
      api.thenTheSignInFormIsVisible();
    });

    // A11 main: sign out clears the session and returns to Home
    testWidgets(
      'should_clear_the_session_and_return_home_when_the_player_signs_out',
      (tester) async {
        // Arrange
        final api = AccountSessionTestApi(tester);
        await api.givenThePlayerIsSignedIn();
        await api.givenHomeIsOpen();
        await api.givenThePlayerOpenedTheProfile();

        // Act
        await api.whenThePlayerTapsSignOut();

        // Assert
        await api.thenNoSessionIsStored();
        api.thenHomeIsVisible().thenNothingWasSentToTheApi();
      },
    );

    // A11 then A4: after signing out the profile offers the form again
    testWidgets(
      'should_open_the_sign_in_form_when_the_profile_is_reopened_after_signing_out',
      (tester) async {
        // Arrange
        final api = AccountSessionTestApi(tester);
        await api.givenThePlayerIsSignedIn();
        await api.givenHomeIsOpen();
        await api.givenThePlayerOpenedTheProfile();
        await api.givenThePlayerSignedOut();

        // Act
        await api.whenThePlayerOpensTheProfile();

        // Assert
        api.thenTheSignInFormIsVisible();
      },
    );
  });
}
