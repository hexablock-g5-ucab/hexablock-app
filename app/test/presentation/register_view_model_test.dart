import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/presentation/auth/auth_ui_models.dart';

import 'mothers/auth_input_mother.dart';
import 'testing_api/register_view_model_testing_api.dart';

void main() {
  group('UC-003 / FR-015 · Register from the app', () {
    // A1: the account is created and the email goes back to sign-in
    test(
      'should_create_the_account_and_hand_back_the_email_when_the_api_accepts',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi().givenTheApiCreatesTheAccount();

        // Act
        await api.whenThePlayerRegisters();

        // Assert
        api
            .thenTheAccountWasCreatedFor(AuthInputMother.email())
            .thenTheRegistrationSent(
              email: AuthInputMother.email(),
              password: AuthInputMother.password(),
              displayName: AuthInputMother.displayName(),
            )
            .thenTheFormShowsNoError()
            .thenTheFormIsNoLongerBusy();
      },
    );

    // A1, 409: the email is already registered
    test(
      'should_mark_the_email_as_taken_when_the_api_answers_conflict',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi().givenTheRegistrationFailsWith(
          FailureKind.conflict,
        );

        // Act
        await api.whenThePlayerRegisters();

        // Assert
        api
            .thenTheFieldShows(
              AuthField.email,
              AuthFieldError.emailAlreadyRegistered,
            )
            .thenTheFormShowsNoError()
            .thenNoAccountWasCreated();
      },
    );

    // API rule boundary: a new password has at least 8 characters
    test(
      'should_mark_the_password_and_send_nothing_when_it_has_seven_characters',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi();

        // Act
        await api.whenThePlayerRegisters(
          password: AuthInputMother.sevenCharacterPassword(),
        );

        // Assert
        api
            .thenTheFieldShows(
              AuthField.password,
              AuthFieldError.passwordTooShort,
            )
            .thenNoRegistrationWasAttempted();
      },
    );

    // API rule boundary: exactly 8 characters is accepted
    test(
      'should_create_the_account_when_the_password_has_eight_characters',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi().givenTheApiCreatesTheAccount();

        // Act
        await api.whenThePlayerRegisters(
          password: AuthInputMother.eightCharacterPassword(),
        );

        // Assert
        api
            .thenTheAccountWasCreatedFor(AuthInputMother.email())
            .thenTheFieldShowsNoError(AuthField.password);
      },
    );

    // API rule boundary: one byte over the bcrypt limit
    test('should_mark_the_password_and_send_nothing_when_it_is_over_seventy_two_bytes', () async {
      // Arrange
      final api = RegisterViewModelTestApi();

      // Act
      await api.whenThePlayerRegisters(
        password: AuthInputMother.seventyThreeBytePassword(),
      );

      // Assert
      api
          .thenTheFieldShows(AuthField.password, AuthFieldError.passwordTooLong)
          .thenNoRegistrationWasAttempted();
    });

    // API rule: the display name is trimmed and not blank
    test(
      'should_mark_the_display_name_and_send_nothing_when_it_is_blank',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi();

        // Act
        await api.whenThePlayerRegisters(
          displayName: AuthInputMother.blankDisplayName(),
        );

        // Assert
        api
            .thenTheFieldShows(
              AuthField.displayName,
              AuthFieldError.displayNameRequired,
            )
            .thenNoRegistrationWasAttempted();
      },
    );

    // API rule boundary: 50 characters, an emoji counting as one
    test('should_create_the_account_when_the_display_name_has_fifty_characters_with_an_emoji', () async {
      // Arrange
      final api = RegisterViewModelTestApi().givenTheApiCreatesTheAccount();

      // Act
      await api.whenThePlayerRegisters(
        displayName: AuthInputMother.fiftyCharacterDisplayNameWithEmoji(),
      );

      // Assert
      api
          .thenTheAccountWasCreatedFor(AuthInputMother.email())
          .thenTheFieldShowsNoError(AuthField.displayName);
    });

    // API rule boundary: 51 characters is one too many
    test('should_mark_the_display_name_and_send_nothing_when_it_has_fifty_one_characters', () async {
      // Arrange
      final api = RegisterViewModelTestApi();

      // Act
      await api.whenThePlayerRegisters(
        displayName: AuthInputMother.fiftyOneCharacterDisplayName(),
      );

      // Assert
      api
          .thenTheFieldShows(
            AuthField.displayName,
            AuthFieldError.displayNameTooLong,
          )
          .thenNoRegistrationWasAttempted();
    });

    // D5: the confirmation must repeat the password
    test(
      'should_mark_the_confirmation_and_send_nothing_when_the_passwords_differ',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi();

        // Act
        await api.whenThePlayerRegisters(
          password: AuthInputMother.password(),
          confirmPassword: AuthInputMother.otherPassword(),
        );

        // Assert
        api
            .thenTheFieldShows(
              AuthField.confirmPassword,
              AuthFieldError.passwordsDoNotMatch,
            )
            .thenNoRegistrationWasAttempted();
      },
    );

    // BR-003-7: the email is checked before anything is sent
    test(
      'should_mark_the_email_and_send_nothing_when_the_email_is_invalid',
      () async {
        // Arrange
        final api = RegisterViewModelTestApi();

        // Act
        await api.whenThePlayerRegisters(email: AuthInputMother.invalidEmail());

        // Assert
        api
            .thenTheFieldShows(AuthField.email, AuthFieldError.invalidEmail)
            .thenNoRegistrationWasAttempted();
      },
    );

    // A7: no connection or server down
    test('should_show_no_connection_when_the_api_cannot_be_reached', () async {
      // Arrange
      final api = RegisterViewModelTestApi().givenTheRegistrationFailsWith(
        FailureKind.unavailable,
      );

      // Act
      await api.whenThePlayerRegisters();

      // Assert
      api
          .thenTheFormShows(AuthFormError.noConnection)
          .thenNoAccountWasCreated()
          .thenTheFormIsNoLongerBusy();
    });

    // Busy state blocks a double submission
    test('should_send_one_registration_when_the_player_submits_again_while_waiting', () async {
      // Arrange
      final api = RegisterViewModelTestApi().givenTheApiCreatesTheAccount();

      // Act
      await api.whenThePlayerSubmitsTwiceWhileTheFirstIsPending();

      // Assert
      api
          .thenExactlyOneRegistrationWasAttempted()
          .thenTheFormWasBusyWhilePending()
          .thenTheFormIsNoLongerBusy();
    });
  });
}
