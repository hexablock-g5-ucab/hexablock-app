import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/presentation/auth/auth_ui_models.dart';

import 'testing_api/auth_screens_testing_api.dart';

void main() {
  group('UC-003 / FR-015 · Sign-in and registration screens', () {
    // Main flow: sign-in success calls back to the caller's navigation
    testWidgets('should_tell_the_caller_when_the_player_signs_in', (
      tester,
    ) async {
      // Arrange
      final api = AuthScreensTestApi(tester).givenTheApiAcceptsTheCredentials();
      await api.givenTheSignInScreenIsOpen();
      await api.givenThePlayerTypedTheirCredentials();

      // Act
      await api.whenThePlayerTapsSignIn();

      // Assert
      api.thenTheCallerIsToldThePlayerSignedIn();
    });

    // A1 / D6: registration leads back to sign-in with the email filled in
    testWidgets(
      'should_return_to_sign_in_with_the_email_filled_when_the_account_is_created',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester).givenTheApiCreatesTheAccount();
        await api.givenTheSignInScreenIsOpen();
        await api.givenThePlayerOpenedTheRegisterForm();
        await api.givenThePlayerFilledTheRegisterForm();

        // Act
        await api.whenThePlayerTapsCreateAccount();

        // Assert
        api
            .thenTheRegisterFormIsClosed()
            .thenTheSignInEmailIsFilledWithTheNewAccount()
            .thenTheSignInNoticeSays(AuthNotice.accountCreated)
            .thenTheCallerIsNotToldAnything();
      },
    );

    // A2 / D4: a failure from the API shows in the form banner
    testWidgets('should_show_the_form_error_when_the_credentials_are_wrong', (
      tester,
    ) async {
      // Arrange
      final api = AuthScreensTestApi(tester)
          .givenTheSignInFailsWith(FailureKind.unauthorized);
      await api.givenTheSignInScreenIsOpen();
      await api.givenThePlayerTypedTheirCredentials();

      // Act
      await api.whenThePlayerTapsSignIn();

      // Assert
      api.thenTheFormErrorIsVisible().thenTheCallerIsNotToldAnything();
    });

    // D3: the game flow reopens sign-in after a 401 during sync
    testWidgets(
      'should_ask_to_sign_in_again_when_opened_after_the_session_expired',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester);

        // Act
        await api.whenTheSignInScreenOpensWith(AuthNotice.sessionExpired);

        // Assert
        api
            .thenTheSignInNoticeSays(AuthNotice.sessionExpired)
            .thenNoSignInWasAttempted();
      },
    );

    // Passwords are never shown
    testWidgets('should_hide_every_password_field_when_the_forms_are_shown', (
      tester,
    ) async {
      // Arrange
      final api = AuthScreensTestApi(tester);
      await api.givenTheSignInScreenIsOpen();

      // Act
      await api.whenThePlayerOpensTheRegisterForm();

      // Assert
      api.thenEveryPasswordFieldIsHidden();
    });

    // Regression: the account-created notice must not sit above an old error
    testWidgets(
      'should_clear_the_stale_form_error_when_the_account_is_created',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester)
            .givenTheSignInFailsWith(FailureKind.unauthorized)
            .givenTheApiCreatesTheAccount();
        await api.givenTheSignInScreenIsOpen();
        await api.givenThePlayerTypedTheirCredentials();
        await api.givenThePlayerTriedToSignIn();
        await api.givenThePlayerOpenedTheRegisterForm();
        await api.givenThePlayerFilledTheRegisterForm();

        // Act
        await api.whenThePlayerTapsCreateAccount();

        // Assert
        api
            .thenTheSignInNoticeSays(AuthNotice.accountCreated)
            .thenNoFormErrorIsVisible();
      },
    );

    // Regression: field errors from before registering are cleared too
    testWidgets(
      'should_clear_the_stale_field_errors_when_the_account_is_created',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester).givenTheApiCreatesTheAccount();
        await api.givenTheSignInScreenIsOpen();
        await api.givenThePlayerTypedAnInvalidEmail();
        await api.givenThePlayerTriedToSignIn();
        await api.givenThePlayerOpenedTheRegisterForm();
        await api.givenThePlayerFilledTheRegisterForm();

        // Act
        await api.whenThePlayerTapsCreateAccount();

        // Assert
        api
            .thenTheSignInNoticeSays(AuthNotice.accountCreated)
            .thenNoSignInFieldShowsAnError();
      },
    );

    // A4: with a stored session the profile shows the account view
    testWidgets('should_show_the_account_view_when_a_session_is_stored', (
      tester,
    ) async {
      // Arrange
      final api = AuthScreensTestApi(tester);

      // Act
      await api.whenTheAccountScreenOpens();

      // Assert
      api.thenTheAccountViewIsVisible();
    });

    // A10: a session that cannot be read lets the player sign in again
    testWidgets(
      'should_open_the_sign_in_form_when_the_session_cannot_be_read',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester).givenTheSessionCannotBeRead();

        // Act
        await api.whenTheAccountScreenOpens();

        // Assert
        api.thenTheSignInFormIsVisible();
      },
    );

    // A10: clearing the device storage fails, so the player stays signed in
    testWidgets(
      'should_keep_the_account_view_and_show_an_error_when_signing_out_fails',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester)
            .givenSigningOutFailsWith(FailureKind.unavailable);
        await api.givenTheAccountScreenIsOpen();

        // Act
        await api.whenThePlayerTapsSignOut();

        // Assert
        api
            .thenTheAccountViewIsVisible()
            .thenTheSignOutErrorIsVisible()
            .thenTheCallerIsNotToldThePlayerSignedOut();
      },
    );

    // A11: the caller leaves; the form does not flash while it does
    testWidgets(
      'should_tell_the_caller_without_showing_the_form_when_the_player_signs_out',
      (tester) async {
        // Arrange
        final api = AuthScreensTestApi(tester);
        await api.givenTheAccountScreenIsOpen();

        // Act
        await api.whenThePlayerTapsSignOut();

        // Assert
        api
            .thenTheCallerIsToldThePlayerSignedOut()
            .thenTheAccountViewIsVisible();
      },
    );

    // A11: a pending sign out ignores another tap
    testWidgets('should_sign_out_once_when_the_player_taps_twice', (
      tester,
    ) async {
      // Arrange
      final api = AuthScreensTestApi(tester).givenSigningOutIsSlow();
      await api.givenTheAccountScreenIsOpen();

      // Act
      await api.whenThePlayerTapsSignOutTwice();

      // Assert
      api.thenSignOutWasRequestedOnce().thenTheCallerIsToldThePlayerSignedOut();
    });

    // FR-014 / D4: one localized message per error and notice
    for (final language in const ['en', 'es']) {
      testWidgets(
        'should_have_a_distinct_message_for_every_auth_error_when_the_language_is_$language',
        (tester) async {
          // Arrange
          final api = AuthScreensTestApi(tester);

          // Act
          await api.whenEveryAuthMessageIsShownIn(language);

          // Assert
          api.thenEveryMessageIsPresentAndDistinct();
        },
      );
    }
  });
}
