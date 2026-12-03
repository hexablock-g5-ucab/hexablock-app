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

    // BR-003-3, outside the level games
    test(
      'should_send_levels_and_game_data_apart_when_an_endless_game_saves_both',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerMergesTheEndlessProgressWithLevels();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.endlessWithLevels(),
        );

        // Assert
        gateway.thenTheRequestBodyWas(ProgressMother.endlessWithLevelsBody());
      },
    );

    // BR-003-4, outside the level games
    test('should_return_levels_and_game_data_when_the_merged_endless_progress_has_both', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerMergesTheEndlessProgressWithLevels();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.endlessWithLevels());

      // Assert
      gateway.thenTheMergedProgressIs(
        ProgressMother.endlessGame(),
        ProgressMother.mergedEndlessWithLevelsData(),
      );
    });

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

  group('UC-003 · FR-016 Synchronise completed levels', () {
    // BR-003-12, D5
    test(
      'should_send_completed_levels_as_levels_completed_at_the_sync',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenAnotherDeviceCompletedASecondSortLevel();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheRequestBodyWas(
          ProgressMother.sortCompletedFirstLevelBody(),
        );
      },
    );

    // BR-003-12, D5: a local clock reading still travels as UTC
    test(
      'should_send_the_completion_date_in_utc_when_the_device_clock_is_local',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheClockReadsLocalTime()
            .givenAnotherDeviceCompletedASecondSortLevel();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheCompletionWasSentInUtcAt(
          ProgressMother.localSyncInstant(),
        );
      },
    );

    // BR-003-12, boundary: nothing completed, so no levels are sent
    test(
      'should_send_no_levels_when_a_fresh_install_syncs_a_level_game',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerHasNoSortLevels();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortFreshInstall(),
        );

        // Assert
        gateway.thenTheRequestBodyWas(ProgressMother.sortFreshInstallBody());
      },
    );

    // BR-003-12: the bug this increment fixes
    test(
      'should_keep_a_level_completed_on_another_device_when_syncing',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenAnotherDeviceCompletedASecondSortLevel();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheMergedProgressIs(
          ProgressMother.sortGame(),
          ProgressMother.mergedSortDataFromTwoDevices(),
        );
      },
    );

    // BR-003-12, BR-004-5: the level model reads what the sync hands back
    test(
      'should_hand_back_completions_the_level_progress_can_restore',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenAnotherDeviceCompletedASecondSortLevel();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheLevelProgressRestores(
          ProgressMother.sortLevelsCompletedOnTwoDevices(),
        );
      },
    );

    // BR-003-12
    test(
      'should_leave_out_a_level_the_server_keeps_without_completion',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerKeepsASortLevelThatIsNotCompleted();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheMergedProgressIs(
          ProgressMother.sortGame(),
          ProgressMother.mergedSortDataWithOneCompletedLevel(),
        );
      },
    );

    // BR-003-12, boundary: the fresh-install bug this increment fixes
    test('should_hand_back_an_empty_completed_list_when_a_fresh_install_syncs_a_level_game', () async {
      // Arrange
      final gateway = ApiGatewayTestApi()
          .givenASignedInPlayer()
          .givenTheServerHasNoSortLevels();

      // Act
      await gateway.whenTheProgressIsSynced(ProgressMother.sortFreshInstall());

      // Assert
      gateway.thenTheMergedProgressIs(
        ProgressMother.sortGame(),
        ProgressMother.mergedSortDataWithoutCompletedLevels(),
      );
    });

    // D7
    test(
      'should_ignore_completed_levels_left_in_the_server_game_data',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerKeepsCompletedLevelsInTheGameData();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortFreshInstall(),
        );

        // Assert
        gateway.thenTheMergedProgressIs(
          ProgressMother.sortGame(),
          ProgressMother.mergedSortDataWithoutCompletedLevels(),
        );
      },
    );

    // BR-003-12
    test(
      'should_refuse_a_blank_completed_level_without_contacting_the_server',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi().givenASignedInPlayer();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortWithABlankCompletedLevel(),
        );

        // Assert
        gateway
            .thenTheFailureIs(FailureKind.invalidInput)
            .thenNoRequestWasSent();
      },
    );

    // A8
    test(
      'should_report_unavailable_when_a_merged_level_has_no_level_id',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithALevelWithoutId();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8, BR-003-12 (written after green): LevelProgress refuses a blank id
    test(
      'should_report_unavailable_when_a_merged_completed_level_id_is_blank',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithABlankCompletedLevel();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );

    // A8
    test(
      'should_report_unavailable_when_a_merged_completion_is_not_a_date',
      () async {
        // Arrange
        final gateway = ApiGatewayTestApi()
            .givenASignedInPlayer()
            .givenTheServerAnswersWithATextCompletionDate();

        // Act
        await gateway.whenTheProgressIsSynced(
          ProgressMother.sortCompletedFirstLevel(),
        );

        // Assert
        gateway.thenTheFailureIs(FailureKind.unavailable);
      },
    );
  });
}
