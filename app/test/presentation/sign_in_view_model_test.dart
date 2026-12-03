import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/presentation/auth/auth_ui_models.dart';

import 'mothers/auth_input_mother.dart';
import 'testing_api/sign_in_view_model_testing_api.dart';

void main() {
  group('UC-003 / FR-015 · Sign in from the app', () {
    // Main flow, steps 1-4
    test(
      'should_sign_the_player_in_when_the_api_accepts_the_credentials',
      () async {
        // Arrange
        final api = SignInViewModelTestApi().givenTheApiAcceptsTheCredentials();

        // Act
        await api.whenThePlayerSignsIn();

        // Assert
        api
            .thenThePlayerIsSignedIn()
            .thenTheFormShowsNoError()
            .thenTheFormIsNoLongerBusy();
      },
    );

    // D3: sync runs after sign-in, once per registered game
    test(
      'should_sync_the_progress_of_every_registered_game_when_sign_in_succeeds',
      () async {
        // Arrange
        final api = SignInViewModelTestApi()
            .givenTheApiAcceptsTheCredentials()
            .givenTheRegisteredGames(AuthInputMother.twoGames());

        // Act
        await api.whenThePlayerSignsIn();

        // Assert
        api.thenTheProgressOfEachGameWasSyncedOnce(AuthInputMother.twoGames());
      },
    );

    // D3 / A7: a failed sync keeps local progress and does not undo sign-in
    test(
      'should_still_sign_the_player_in_when_the_progress_sync_fails',
      () async {
        // Arrange
        final api = SignInViewModelTestApi()
            .givenTheApiAcceptsTheCredentials()
            .givenTheProgressSyncFailsWith(FailureKind.unavailable);

        // Act
        await api.whenThePlayerSignsIn();

        // Assert
        api.thenThePlayerIsSignedIn().thenTheFormShowsNoError();
      },
    );

    // A2: wrong credentials
    test('should_show_wrong_credentials_when_the_api_rejects_them', () async {
      // Arrange
      final api = SignInViewModelTestApi().givenTheSignInFailsWith(
        FailureKind.unauthorized,
      );

      // Act
      await api.whenThePlayerSignsIn();

      // Assert
      api
          .thenTheFormShows(AuthFormError.wrongCredentials)
          .thenThePlayerIsNotSignedIn()
          .thenNoProgressWasSynced()
          .thenTheFormIsNoLongerBusy();
    });

    // A7: no connection or server down
    test('should_show_no_connection_when_the_api_cannot_be_reached', () async {
      // Arrange
      final api = SignInViewModelTestApi().givenTheSignInFailsWith(
        FailureKind.unavailable,
      );

      // Act
      await api.whenThePlayerSignsIn();

      // Assert
      api
          .thenTheFormShows(AuthFormError.noConnection)
          .thenThePlayerIsNotSignedIn();
    });

    // A3: the API rejects the input
    test(
      'should_ask_to_check_the_details_when_the_api_rejects_the_input',
      () async {
        // Arrange
        final api = SignInViewModelTestApi().givenTheSignInFailsWith(
          FailureKind.invalidInput,
        );

        // Act
        await api.whenThePlayerSignsIn();

        // Assert
        api
            .thenTheFormShows(AuthFormError.checkDetails)
            .thenThePlayerIsNotSignedIn();
      },
    );

    // A9: the server does not offer the endpoint
    test(
      'should_show_not_supported_when_the_server_lacks_the_endpoint',
      () async {
        // Arrange
        final api = SignInViewModelTestApi().givenTheSignInFailsWith(
          FailureKind.unsupported,
        );

        // Act
        await api.whenThePlayerSignsIn();

        // Assert
        api
            .thenTheFormShows(AuthFormError.notSupported)
            .thenThePlayerIsNotSignedIn();
      },
    );

    // BR-003-7: the email is checked before anything is sent
    test(
      'should_mark_the_email_and_send_nothing_when_the_email_is_invalid',
      () async {
        // Arrange
        final api = SignInViewModelTestApi();

        // Act
        await api.whenThePlayerSignsIn(email: AuthInputMother.invalidEmail());

        // Assert
        api
            .thenTheFieldShows(AuthField.email, AuthFieldError.invalidEmail)
            .thenNoSignInWasAttempted()
            .thenThePlayerIsNotSignedIn();
      },
    );

    // API rule: the sign-in password is not empty
    test(
      'should_mark_the_password_and_send_nothing_when_the_password_is_empty',
      () async {
        // Arrange
        final api = SignInViewModelTestApi();

        // Act
        await api.whenThePlayerSignsIn(
          password: AuthInputMother.emptyPassword(),
        );

        // Assert
        api
            .thenTheFieldShows(
              AuthField.password,
              AuthFieldError.passwordRequired,
            )
            .thenNoSignInWasAttempted();
      },
    );

    // API rule boundary: 72 UTF-8 bytes is the bcrypt limit
    test(
      'should_send_the_password_when_it_is_exactly_seventy_two_bytes',
      () async {
        // Arrange
        final api = SignInViewModelTestApi().givenTheApiAcceptsTheCredentials();

        // Act
        await api.whenThePlayerSignsIn(
          password: AuthInputMother.seventyTwoBytePassword(),
        );

        // Assert
        api
            .thenTheSignInSentThePassword(
              AuthInputMother.seventyTwoBytePassword(),
            )
            .thenNoFieldShowsAnError();
      },
    );

    // API rule boundary: one byte over the bcrypt limit
    test('should_mark_the_password_and_send_nothing_when_it_is_over_seventy_two_bytes', () async {
      // Arrange
      final api = SignInViewModelTestApi();

      // Act
      await api.whenThePlayerSignsIn(
        password: AuthInputMother.seventyThreeBytePassword(),
      );

      // Assert
      api
          .thenTheFieldShows(AuthField.password, AuthFieldError.passwordTooLong)
          .thenNoSignInWasAttempted();
    });

    // D4: the email is trimmed, the password never is
    test('should_send_the_email_without_surrounding_spaces_when_the_player_typed_them', () async {
      // Arrange
      final api = SignInViewModelTestApi().givenTheApiAcceptsTheCredentials();

      // Act
      await api.whenThePlayerSignsIn(
        email: AuthInputMother.emailWithSurroundingSpaces(),
      );

      // Assert
      api
          .thenTheSignInSentTheEmail(AuthInputMother.email())
          .thenTheSignInSentThePassword(AuthInputMother.password());
    });

    // Busy state blocks a double submission
    test(
      'should_send_one_sign_in_when_the_player_submits_again_while_waiting',
      () async {
        // Arrange
        final api = SignInViewModelTestApi().givenTheApiAcceptsTheCredentials();

        // Act
        await api.whenThePlayerSubmitsTwiceWhileTheFirstIsPending();

        // Assert
        api
            .thenExactlyOneSignInWasAttempted()
            .thenTheFormWasBusyWhilePending()
            .thenTheFormIsNoLongerBusy();
      },
    );
  });
}
