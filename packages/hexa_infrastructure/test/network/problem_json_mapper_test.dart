import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/http_status_mother.dart';
import '../testing_api/problem_json_mapper_testing_api.dart';

void main() {
  group('UC-003 · BR-003-5 Failure kind of an HTTP status', () {
    for (final status in HttpStatusMother.invalidInput()) {
      test('should_report_invalid_input_when_the_server_answers_$status', () {
        // Arrange
        final mapping = ProblemJsonMapperTestApi()
            .givenTheServerAnsweredWithAProblem(status);

        // Act
        mapping.whenTheErrorIsMapped();

        // Assert
        mapping.thenTheFailureIs(FailureKind.invalidInput);
      });
    }

    for (final status in HttpStatusMother.unauthorized()) {
      test('should_report_unauthorized_when_the_server_answers_$status', () {
        // Arrange
        final mapping = ProblemJsonMapperTestApi()
            .givenTheServerAnsweredWithAProblem(status);

        // Act
        mapping.whenTheErrorIsMapped();

        // Assert
        mapping.thenTheFailureIs(FailureKind.unauthorized);
      });
    }

    for (final status in HttpStatusMother.conflict()) {
      test('should_report_a_conflict_when_the_server_answers_$status', () {
        // Arrange
        final mapping = ProblemJsonMapperTestApi()
            .givenTheServerAnsweredWithAProblem(status);

        // Act
        mapping.whenTheErrorIsMapped();

        // Assert
        mapping.thenTheFailureIs(FailureKind.conflict);
      });
    }

    for (final status in HttpStatusMother.unsupported()) {
      test('should_report_unsupported_when_the_server_answers_$status', () {
        // Arrange
        final mapping = ProblemJsonMapperTestApi()
            .givenTheServerAnsweredWithAProblem(status);

        // Act
        mapping.whenTheErrorIsMapped();

        // Assert
        mapping.thenTheFailureIs(FailureKind.unsupported);
      });
    }

    for (final status in HttpStatusMother.unavailable()) {
      test('should_report_unavailable_when_the_server_answers_$status', () {
        // Arrange
        final mapping = ProblemJsonMapperTestApi()
            .givenTheServerAnsweredWithAProblem(status);

        // Act
        mapping.whenTheErrorIsMapped();

        // Assert
        mapping.thenTheFailureIs(FailureKind.unavailable);
      });
    }
  });

  group('UC-003 · BR-003-5 The body never changes the failure kind', () {
    test(
      'should_follow_the_http_status_when_the_problem_body_claims_another',
      () {
        // Arrange
        final mapping = ProblemJsonMapperTestApi()
            .givenAProblemWhoseBodyClaimsAnotherStatus(
              httpStatus: HttpStatusMother.badRequest(),
              bodyStatus: HttpStatusMother.internalServerError(),
            );

        // Act
        mapping.whenTheErrorIsMapped();

        // Assert
        mapping.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    test('should_report_unauthorized_when_a_401_comes_with_an_html_page', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi()
          .givenTheServerAnsweredWithAPage(
            HttpStatusMother.unauthorizedStatus(),
          );

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unauthorized);
    });

    test('should_report_a_conflict_when_a_409_comes_without_a_body', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi()
          .givenTheServerAnsweredWithoutABody(
            HttpStatusMother.conflictStatus(),
          );

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.conflict);
    });
  });

  group('UC-003 · BR-003-5 Failure kind of a transport error', () {
    test('should_report_unavailable_when_the_connection_times_out', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi().givenTheConnectionTimedOut();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });

    test('should_report_unavailable_when_sending_times_out', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi().givenSendingTimedOut();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });

    test('should_report_unavailable_when_receiving_times_out', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi().givenReceivingTimedOut();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });

    test('should_report_unavailable_when_there_is_no_connection', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi().givenThereWasNoConnection();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });

    test('should_report_unavailable_when_the_certificate_is_rejected', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi()
          .givenTheCertificateWasRejected();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });

    test('should_report_unavailable_when_the_request_is_cancelled', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi().givenTheRequestWasCancelled();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });

    test('should_report_unavailable_when_the_transport_error_is_unknown', () {
      // Arrange
      final mapping = ProblemJsonMapperTestApi().givenAnUnknownTransportError();

      // Act
      mapping.whenTheErrorIsMapped();

      // Assert
      mapping.thenTheFailureIs(FailureKind.unavailable);
    });
  });
}
