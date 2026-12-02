import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/http_status_mother.dart';
import '../mothers/progress_mother.dart';
import '../mothers/server_address_mother.dart';
import '../testing_api/api_gateway_testing_api.dart';

void main() {
  group('UC-003 · FR-016 Synchronise progress', () {
    // Main scenario, steps 6-8; BR-003-4
    test(
      'should_return_the_merged_progress_when_the_server_merges_it',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerMergesTheLinesProgress();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.lines());

        // Assert
        gateway.thenTheMergedProgressIs(
          ProgressMother.linesGame(),
          ProgressMother.mergedLinesData(),
        );
      },
    );

    // Main scenario, step 6; BR-003-3
    test('should_put_the_progress_of_the_game_when_syncing', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerMergesTheLinesProgress();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway
          .thenTheRequestWas('PUT', ServerAddressMother.linesProgressEndpoint())
          .thenTheRequestBodyWas(ProgressMother.linesBody());
    });

    // BR-003-2
    test('should_send_the_stored_token_when_syncing', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerMergesTheLinesProgress();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheStoredTokenWasSent();
    });

    // BR-003-3
    test(
      'should_send_levels_and_game_data_apart_when_the_progress_has_them',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerMergesTheSortProgress();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.sortWithLevels());

        // Assert
        gateway.thenTheRequestBodyWas(ProgressMother.sortWithLevelsBody());
      },
    );

    // BR-003-4
    test(
      'should_return_levels_and_game_data_when_the_merged_progress_has_them',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerMergesTheSortProgress();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.sortWithLevels());

        // Assert
        gateway.thenTheMergedProgressIs(
          ProgressMother.sortGame(),
          ProgressMother.mergedSortData(),
        );
      },
    );

    // BR-003-3, boundary
    test(
      'should_send_a_best_score_of_zero_when_the_progress_has_none',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerMergesTheLinesProgress();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.mergeWithoutBestScore(),
        );

        // Assert
        gateway.thenTheRequestBodyWas(ProgressMother.zeroBestScoreBody());
      },
    );

    // BR-003-3, boundary
    test(
      'should_refuse_a_negative_best_score_without_contacting_the_server',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenASignedInPlayer();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.linesWithNegativeBestScore(),
        );

        // Assert
        gateway
            .thenTheFailureIs(FailureKind.invalidInput)
            .thenNoRequestWasSent();
      },
    );

    // BR-003-3
    test('should_refuse_a_best_score_that_is_not_a_whole_number_without_contacting_the_server', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenASignedInPlayer();

      // Act
      await gateway.whenTheProgressIsSynced(
        ProgressMother.linesWithTextBestScore(),
      );

      // Assert
      gateway.thenTheFailureIs(FailureKind.invalidInput).thenNoRequestWasSent();
    });

    // A5
    test('should_report_unauthorized_without_contacting_the_server_when_the_player_is_signed_out', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenASignedOutPlayer();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unauthorized).thenNoRequestWasSent();
    });

    // A10
    test('should_report_the_session_failure_without_contacting_the_server_when_the_session_cannot_be_read', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenTheSessionCannotBeRead();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable).thenNoRequestWasSent();
    });

    // A6
    test(
      'should_report_unauthorized_when_the_server_rejects_the_token',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithAProblem(
              HttpStatusMother.unauthorizedStatus(),
            );

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.lines());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unauthorized);
      },
    );

    // A9
    test('should_report_unsupported_when_the_server_does_not_offer_synchronisation', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerAnswersWithAProblem(HttpStatusMother.notImplemented());

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unsupported);
    });

    // A7
    test('should_report_unavailable_when_the_server_fails', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerAnswersWithAProblem(
            HttpStatusMother.serviceUnavailable(),
          );

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // A7
    test(
      'should_report_unavailable_when_the_connection_times_out_while_syncing',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheConnectionTimesOut();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.lines());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test('should_report_unavailable_when_a_page_answers_instead_of_the_merged_progress', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenAPageIsAnswered(HttpStatusMother.ok());

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // A8, BR-003-4
    test('should_report_unavailable_when_the_merged_progress_belongs_to_another_game', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerAnswersWithProgressOfAnotherGame();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.lines());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // A8
    test(
      'should_report_unavailable_when_the_merged_best_score_is_not_a_number',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithATextBestScore();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.lines());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test(
      'should_report_unavailable_when_the_merged_game_data_is_not_an_object',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithGameDataThatIsNotAnObject();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.lines());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test(
      'should_report_unavailable_when_the_merged_levels_are_not_a_list',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithLevelsThatAreNotAList();

        // Act
        await gateway.whenTheProgressIsSynced(ProgressMother.lines());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );
  });
}
