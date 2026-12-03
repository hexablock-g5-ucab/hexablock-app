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
