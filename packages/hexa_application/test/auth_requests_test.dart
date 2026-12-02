import 'package:test/test.dart';

import 'testing_api/auth_requests_testing_api.dart';

void main() {
  group('UC-003 · FR-015 Credentials stay out of diagnostics', () {
    // BR-003-6
    test(
      'should_hide_the_password_when_a_sign_in_request_is_written_as_text',
      () {
        // Arrange
        final request = AuthRequestsTestApi().givenASignInRequest();

        // Act
        request.whenItIsWrittenAsText();

        // Assert
        request.thenThePasswordIsNotShown();
      },
    );

    // BR-003-6
    test(
      'should_hide_the_password_when_a_registration_request_is_written_as_text',
      () {
        // Arrange
        final request = AuthRequestsTestApi().givenARegistrationRequest();

        // Act
        request.whenItIsWrittenAsText();

        // Assert
        request.thenThePasswordIsNotShown();
      },
    );

    // BR-003-6
    test('should_hide_the_access_token_when_a_session_is_written_as_text', () {
      // Arrange
      final session = AuthRequestsTestApi().givenASignedInSession();

      // Act
      session.whenItIsWrittenAsText();

      // Assert
      session.thenTheAccessTokenIsNotShown();
    });
  });
}
