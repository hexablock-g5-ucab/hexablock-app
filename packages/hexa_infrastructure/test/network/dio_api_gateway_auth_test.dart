import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/auth_request_mother.dart';
import '../mothers/http_status_mother.dart';
import '../mothers/server_address_mother.dart';
import '../testing_api/api_gateway_testing_api.dart';

void main() {
  group('UC-003 · FR-015 Sign in', () {
    // Main scenario, steps 2-3
    test(
      'should_return_the_issued_session_when_the_credentials_are_accepted',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerIssuesAToken();

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenTheSessionHoldsTheIssuedToken();
      },
    );

    // Main scenario, step 2
    test(
      'should_send_the_credentials_to_the_sign_in_endpoint_when_signing_in',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerIssuesAToken();

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway
            .thenTheRequestWas('POST', ServerAddressMother.signInEndpoint())
            .thenTheRequestBodyWas(AuthRequestMother.signInBody());
      },
    );

    // BR-003-2
    test(
      'should_send_no_authorization_when_a_signed_in_player_signs_in_again',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerIssuesAToken();

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenNoAuthorizationWasSent();
      },
    );

    // BR-003-8
    test(
      'should_keep_the_path_prefix_when_the_server_address_has_one',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenTheServerAddressHasAPathPrefix()
            .givenTheServerIssuesAToken();

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenTheRequestWas(
          'POST',
          ServerAddressMother.signInEndpointUnderPrefix(),
        );
      },
    );

    // A2
    test('should_report_unauthorized_when_the_credentials_are_wrong', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenTheServerAnswersWithAProblem(
        HttpStatusMother.unauthorizedStatus(),
      );

      // Act
      await gateway.whenThePlayerSignsIn();

      // Assert
      gateway.thenTheFailureIs(FailureKind.unauthorized);
    });

    // A3
    test(
      'should_report_invalid_input_when_the_server_rejects_the_sign_in',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerAnswersWithAProblem(
          HttpStatusMother.badRequest(),
        );

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A7
    test(
      'should_report_unavailable_when_there_is_no_connection_to_sign_in',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenThereIsNoConnection();

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test('should_report_unavailable_when_the_answer_has_no_token', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenTheServerAnswersWithoutAToken();

      // Act
      await gateway.whenThePlayerSignsIn();

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // A8, boundary
    test(
      'should_report_unavailable_when_the_answer_has_an_empty_token',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenTheServerAnswersWithAnEmptyToken();

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test(
      'should_report_unavailable_when_a_page_answers_instead_of_the_api',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenAPageIsAnswered(
          HttpStatusMother.ok(),
        );

        // Act
        await gateway.whenThePlayerSignsIn();

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );
  });

  group('UC-003 · FR-015 Register', () {
    // A1
    test(
      'should_create_the_account_when_the_server_accepts_the_registration',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerCreatesTheAccount();

        // Act
        await gateway.whenThePlayerRegisters();

        // Assert
        gateway.thenTheAccountIsCreated();
      },
    );

    // A1
    test(
      'should_send_the_registration_to_the_register_endpoint_when_registering',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerCreatesTheAccount();

        // Act
        await gateway.whenThePlayerRegisters();

        // Assert
        gateway
            .thenTheRequestWas('POST', ServerAddressMother.registerEndpoint())
            .thenTheRequestBodyWas(AuthRequestMother.registrationBody());
      },
    );

    // BR-003-2
    test(
      'should_send_no_authorization_when_a_signed_in_player_registers',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerCreatesTheAccount();

        // Act
        await gateway.whenThePlayerRegisters();

        // Assert
        gateway.thenNoAuthorizationWasSent();
      },
    );

    // A1
    test(
      'should_report_a_conflict_when_the_email_is_already_registered',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerAnswersWithAProblem(
          HttpStatusMother.conflictStatus(),
        );

        // Act
        await gateway.whenThePlayerRegisters();

        // Assert
        gateway.thenTheFailureIs(FailureKind.conflict);
      },
    );

    // A3
    test(
      'should_report_invalid_input_when_the_server_rejects_the_registration',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerAnswersWithAProblem(
          HttpStatusMother.badRequest(),
        );

        // Act
        await gateway.whenThePlayerRegisters();

        // Assert
        gateway.thenTheFailureIs(FailureKind.invalidInput);
      },
    );
  });
}
