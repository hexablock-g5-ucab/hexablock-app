import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import '../mothers/http_status_mother.dart';
import '../mothers/leaderboard_mother.dart';
import '../mothers/score_entry_mother.dart';
import '../mothers/server_address_mother.dart';
import '../testing_api/api_gateway_testing_api.dart';

void main() {
  group('UC-003 · FR-017 Submit a finished score', () {
    // BR-003-10
    test('should_post_the_score_to_the_game_when_submitting', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerRecordsTheLinesScore();

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway
          .thenTheRequestWas('POST', ServerAddressMother.linesScoresEndpoint())
          .thenTheRequestBodyWas(LeaderboardMother.linesScoreBody());
    });

    // BR-003-10
    test('should_send_the_level_when_the_score_was_played_on_one', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerRecordsTheSortLevelScore();

      // Act
      await gateway.whenTheScoreIsSubmitted(
        ScoreEntryMother.sortLevelFinished(),
      );

      // Assert
      gateway
          .thenTheRequestWas('POST', ServerAddressMother.sortScoresEndpoint())
          .thenTheRequestBodyWas(LeaderboardMother.sortLevelScoreBody());
    });

    // BR-003-2
    test('should_send_the_stored_token_when_submitting', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerRecordsTheLinesScore();

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway.thenTheStoredTokenWasSent();
    });

    // BR-003-10
    test('should_accept_the_score_when_the_server_records_it', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerRecordsTheLinesScore();

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway.thenTheScoreIsAccepted();
    });

    // A5
    test('should_report_unauthorized_without_contacting_the_server_when_the_player_is_signed_out', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenASignedOutPlayer();

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unauthorized).thenNoRequestWasSent();
    });

    // A10
    test('should_report_the_session_failure_without_contacting_the_server_when_the_session_cannot_be_read', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenTheSessionCannotBeRead();

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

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
        await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unauthorized);
      },
    );

    // A3, BR-003-5
    test(
      'should_report_invalid_input_when_the_server_refuses_the_score',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithAProblem(HttpStatusMother.badRequest());

        // Act
        await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

        // Assert
        gateway.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A7
    test('should_report_unavailable_when_the_server_fails', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerAnswersWithAProblem(
            HttpStatusMother.serviceUnavailable(),
          );

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // A7
    test(
      'should_report_unavailable_when_there_is_no_connection_while_submitting',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenThereIsNoConnection();

        // Act
        await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8, D8: a page must not mark the score as sent
    test('should_report_unavailable_when_a_page_answers_instead_of_the_recorded_score', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenAPageIsAnswered(HttpStatusMother.ok());

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // A8, D8
    test('should_report_unavailable_when_the_recorded_score_belongs_to_another_game', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerAnswersWithAScoreOfAnotherGame();

      // Act
      await gateway.whenTheScoreIsSubmitted(ScoreEntryMother.linesFinished());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });
  });

  group('UC-003 · FR-017 Read the leaderboard', () {
    // BR-003-10, D1
    test(
      'should_ask_for_the_best_fifty_players_of_the_game_when_reading',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTwoPlayersAreRanked();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheRequestWas(
          'GET',
          ServerAddressMother.linesLeaderboardEndpoint(),
        );
      },
    );

    // BR-003-10
    test('should_ask_for_the_level_when_the_query_names_one', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenTwoPlayersAreRanked();

      // Act
      await gateway.whenTheLeaderboardIsRead(
        LeaderboardMother.sortLevelQuery(),
      );

      // Assert
      gateway.thenTheRequestWas(
        'GET',
        ServerAddressMother.sortLevelLeaderboardEndpoint(),
      );
    });

    // BR-003-2: the leaderboard is public
    test(
      'should_send_no_authorization_when_a_signed_in_player_reads_it',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTwoPlayersAreRanked();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenNoAuthorizationWasSent();
      },
    );

    // BR-003-8
    test('should_keep_the_path_prefix_when_reading_the_leaderboard', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenTheServerAddressHasAPathPrefix()
          .givenTwoPlayersAreRanked();

      // Act
      await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

      // Assert
      gateway.thenTheRequestWas(
        'GET',
        ServerAddressMother.linesLeaderboardEndpointUnderPrefix(),
      );
    });

    // BR-003-10
    test(
      'should_return_the_ranked_players_in_the_order_the_server_ranks_them',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTwoPlayersAreRanked();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheLeaderboardIs(LeaderboardMother.rankedLinesEntries());
      },
    );

    // D2, boundary
    test('should_return_an_empty_leaderboard_when_nobody_has_scored', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenNobodyHasScored();

      // Act
      await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

      // Assert
      gateway.thenTheLeaderboardIsEmpty();
    });

    // A3, BR-003-5
    test(
      'should_report_invalid_input_when_the_server_refuses_the_query',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheServerAnswersWithAProblem(
          HttpStatusMother.badRequest(),
        );

        // Act
        await gateway.whenTheLeaderboardIsRead(
          LeaderboardMother.sortLevelQuery(),
        );

        // Assert
        gateway.thenTheFailureIs(FailureKind.invalidInput);
      },
    );

    // A7
    test(
      'should_report_unavailable_when_the_connection_times_out_while_reading',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheConnectionTimesOut();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test(
      'should_report_unavailable_when_the_leaderboard_is_not_a_list',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenTheServerAnswersWithALeaderboardThatIsNotAList();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test(
      'should_report_unavailable_when_a_ranked_player_has_no_display_name',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenTheServerAnswersWithARowWithoutADisplayName();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test('should_report_unavailable_when_a_ranked_score_is_negative', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenTheServerAnswersWithANegativeRankedScore();

      // Act
      await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

      // Assert
      gateway.thenTheFailureIs(FailureKind.unavailable);
    });

    // D1, boundary
    test(
      'should_ask_for_one_hundred_players_when_the_limit_is_set_to_the_largest',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenTheLeaderboardLimitIs(LeaderboardMother.largestLimit())
            .givenTwoPlayersAreRanked();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheRequestWas(
          'GET',
          ServerAddressMother.linesLeaderboardEndpointForAHundred(),
        );
      },
    );

    // D1, boundary (written after green)
    test(
      'should_ask_for_one_player_when_the_limit_is_set_to_the_smallest',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenTheLeaderboardLimitIs(LeaderboardMother.smallestLimit())
            .givenTwoPlayersAreRanked();

        // Act
        await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

        // Assert
        gateway.thenTheRequestWas(
          'GET',
          ServerAddressMother.linesLeaderboardEndpointForOne(),
        );
      },
    );

    // BR-003-10, boundary (written after green)
    test('should_keep_a_ranked_player_who_finished_with_zero_points', () async {
      // Arrange
      final gateway = ApiGatewayTestApi().givenAPlayerIsRankedWithZeroPoints();

      // Act
      await gateway.whenTheLeaderboardIsRead(LeaderboardMother.linesQuery());

      // Assert
      gateway.thenTheLeaderboardIs(LeaderboardMother.zeroScoreEntry());
    });

    // D1, boundary: one test per limit the API refuses
    for (final (condition, limit) in LeaderboardMother.refusedLimits()) {
      test('should_refuse_to_build_the_gateway_when_the_limit_$condition', () {
        // Arrange
        final gateway = ApiGatewayTestApi().givenTheLeaderboardLimitIs(limit);

        // Act
        gateway.whenTheGatewayIsBuilt();

        // Assert
        gateway.thenTheGatewayIsRefused();
      });
    }
  });
}
