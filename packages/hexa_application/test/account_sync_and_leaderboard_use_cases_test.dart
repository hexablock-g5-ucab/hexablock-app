import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

import 'mothers/account_sync_mother.dart';
import 'mothers/progress_levels_mother.dart';
import 'testing_api/account_sync_testing_api.dart';

void main() {
  group('UC-003 / UC-005 Account sign-in and registration use cases', () {
    // Main flow 1: login stores issued token and returns Session
    test(
      'should_store_session_and_return_token_when_credentials_are_accepted',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenAuthAcceptsCredentials();

        // Act
        await api.whenSigningIn(AccountSyncMother.validLogin());

        // Assert
        api.thenLoginSucceededAndStoredToken().thenAspectLogged(
          'LoginUseCase',
          'succeeded',
        );
      },
    );

    // UC-003 A2 / BR-005-1: wrong credentials return unauthorized without storing session
    test(
      'should_return_unauthorized_and_store_nothing_when_login_is_rejected',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenAuthFailsWith(
          FailureKind.unauthorized,
        );

        // Act
        await api.whenSigningIn(AccountSyncMother.validLogin());

        // Assert
        api
            .thenLoginFailedWith(FailureKind.unauthorized)
            .thenNoSessionWasStored()
            .thenAspectLogged('LoginUseCase', 'failed');
      },
    );

    // UC-003 A10 / BR-005-1: session storage failure propagates
    test(
      'should_return_unavailable_when_session_store_fails_to_persist_token',
      () async {
        // Arrange
        final api = AccountSyncTestApi()
            .givenAuthAcceptsCredentials()
            .givenSessionStoreSaveFailsWith(FailureKind.unavailable);

        // Act
        await api.whenSigningIn(AccountSyncMother.validLogin());

        // Assert
        api.thenLoginFailedWith(FailureKind.unavailable);
      },
    );

    // BR-005-2: empty password rejected before calling auth gateway
    test('should_reject_with_invalid_input_before_network_when_login_password_is_empty', () async {
      // Arrange
      final api = AccountSyncTestApi().givenAuthAcceptsCredentials();

      // Act
      await api.whenSigningIn(AccountSyncMother.emptyPasswordLogin());

      // Assert
      api
          .thenLoginFailedWith(FailureKind.invalidInput)
          .thenAuthGatewayWasNeverCalled()
          .thenNoSessionWasStored();
    });

    // UC-003 A1: register creates account and stores no session
    test(
      'should_create_account_without_storing_session_when_registering',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenAuthAcceptsCredentials();

        // Act
        await api.whenRegistering(AccountSyncMother.validRegister());

        // Assert
        api.thenRegisterSucceeded().thenNoSessionWasStored().thenAspectLogged(
          'RegisterUseCase',
          'succeeded',
        );
      },
    );

    // UC-003 A1: duplicate email conflict propagates
    test(
      'should_return_conflict_when_registering_an_already_registered_email',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenAuthFailsWith(
          FailureKind.conflict,
        );

        // Act
        await api.whenRegistering(AccountSyncMother.validRegister());

        // Assert
        api.thenRegisterFailedWith(FailureKind.conflict);
      },
    );

    // BR-005-2: blank displayName rejected before network call
    test(
      'should_reject_with_invalid_input_when_register_display_name_is_blank',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenAuthAcceptsCredentials();

        // Act
        await api.whenRegistering(AccountSyncMother.blankDisplayNameRegister());

        // Assert
        api
            .thenRegisterFailedWith(FailureKind.invalidInput)
            .thenAuthGatewayWasNeverCalled();
      },
    );
  });

  group('UC-003 / UC-005 Progress synchronisation use case', () {
    // Main flow 3 (steps 6-8): sync sends local progress and saves merged response
    test(
      'should_save_and_return_merged_progress_when_server_synchronises_game',
      () async {
        // Arrange
        final api = AccountSyncTestApi()
            .givenLocalProgress(AccountSyncMother.localLinesProgress(400))
            .givenServerReturnsMergedProgress(
              AccountSyncMother.serverMergedLinesProgress(950),
            );

        // Act
        await api.whenSyncingProgress(AccountSyncMother.linesId);

        // Assert
        api
            .thenSyncProgressSucceededWithBest(950)
            .thenAspectLogged('SyncProgressUseCase', 'succeeded');
      },
    );

    test(
      'should_keep_the_new_record_when_a_match_finishes_during_sync',
      () async {
        // Arrange
        final api = AccountSyncTestApi()
            .givenLocalProgress(AccountSyncMother.localLinesProgress(400))
            .givenServerReturnsMergedProgress(
              AccountSyncMother.serverMergedLinesProgress(950),
            );

        // Act
        await api.whenSavingMatchDuringProgressSync(
          ProgressLevelsMother.finishedLinesWithScore(1200),
        );

        // Assert
        api.thenStoredLinesBestIs(1200);
      },
    );

    // UC-003 A6 + resolved open question: 401 reports unauthorized without clearing session or losing local progress
    test('should_report_unauthorized_and_preserve_local_progress_and_session_on_401', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenLocalProgress(AccountSyncMother.localLinesProgress(600))
          .givenProgressGatewayFailsWith(FailureKind.unauthorized);

      // Act
      await api.whenSyncingProgress(AccountSyncMother.linesId);

      // Assert
      api
          .thenSyncProgressFailedWith(FailureKind.unauthorized)
          .thenLocalProgressStayedAt(600)
          .thenExistingSessionRemainedIntact();
    });

    // UC-003 A7 / BR-005-3: offline unavailable keeps local progress untouched
    test(
      'should_preserve_local_progress_when_network_is_unavailable_during_sync',
      () async {
        // Arrange
        final api = AccountSyncTestApi()
            .givenLocalProgress(AccountSyncMother.localLinesProgress(720))
            .givenProgressGatewayFailsWith(FailureKind.unavailable);

        // Act
        await api.whenSyncingProgress(AccountSyncMother.linesId);

        // Assert
        api
            .thenSyncProgressFailedWith(FailureKind.unavailable)
            .thenLocalProgressStayedAt(720);
      },
    );
  });

  group('UC-003 Session status and sign out use cases', () {
    // A4: a stored session means the player is signed in
    test('should_report_signed_in_when_a_session_is_stored', () async {
      // Arrange
      final api = AccountSyncTestApi().givenExistingStoredSession();

      // Act
      await api.whenCheckingTheSession();

      // Assert
      api
          .thenTheSessionIsReportedAs(signedIn: true)
          .thenAspectLogged('HasSessionUseCase', 'succeeded');
    });

    // A4: no stored session means the player is signed out
    test('should_report_signed_out_when_no_session_is_stored', () async {
      // Arrange
      final api = AccountSyncTestApi();

      // Act
      await api.whenCheckingTheSession();

      // Assert
      api.thenTheSessionIsReportedAs(signedIn: false);
    });

    // A10: reading the device storage fails
    test('should_report_unavailable_when_the_session_cannot_be_read', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenSessionStoreReadFailsWith(FailureKind.unavailable);

      // Act
      await api.whenCheckingTheSession();

      // Assert
      api.thenTheSessionCheckFailedWith(FailureKind.unavailable);
    });

    // A11 main / BR-003-13: sync first, then nothing of the account stays
    test('should_sync_then_clear_every_game_the_queue_and_the_session_when_the_player_signs_out', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores();

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutSucceeded()
          .thenEveryGameProgressWasSentToTheServer()
          .thenLeaderboardSubmitCallsCountIs(2)
          .thenEveryGameProgressIsEmpty()
          .thenThePendingScoreQueueIsEmpty()
          .thenTheStoredSessionIsCleared()
          .thenAspectLogged('SignOutUseCase', 'succeeded');
    });

    // A11 + A7 / BR-003-13: progress cannot reach the server, nothing is lost
    test('should_keep_the_session_progress_and_queue_when_progress_cannot_reach_the_server', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores()
          .givenProgressGatewayFailsWith(FailureKind.unavailable);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutFailedWith(FailureKind.unavailable)
          .thenTheStoredSessionIsKept()
          .thenPlayerAProgressIsKept()
          .thenPlayerAPendingScoresAreKept();
    });

    // A11 + A7 / BR-003-13: a pending score cannot reach the server
    test('should_keep_the_session_progress_and_queue_when_a_score_cannot_reach_the_server', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores()
          .givenLeaderboardSubmitFailsOnCall(1, FailureKind.unavailable);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutFailedWith(FailureKind.unavailable)
          .thenTheStoredSessionIsKept()
          .thenPlayerAProgressIsKept()
          .thenPlayerAPendingScoresAreKept();
    });

    // A11 + A6 / BR-003-13: an expired session still signs out
    test('should_clear_every_game_the_queue_and_the_session_when_the_session_expired', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores()
          .givenProgressGatewayFailsWith(FailureKind.unauthorized);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutSucceeded()
          .thenEveryGameProgressIsEmpty()
          .thenThePendingScoreQueueIsEmpty()
          .thenTheStoredSessionIsCleared();
    });

    // A11 + A6 / BR-003-13: an expired session while sending the scores
    test('should_clear_every_game_the_queue_and_the_session_when_the_scores_are_refused_as_expired', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores()
          .givenLeaderboardSubmitFailsOnCall(1, FailureKind.unauthorized);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutSucceeded()
          .thenEveryGameProgressIsEmpty()
          .thenThePendingScoreQueueIsEmpty()
          .thenTheStoredSessionIsCleared();
    });

    // A11 + A3 / BR-003-13: a permanent refusal does not block sign out
    test('should_clear_every_game_the_queue_and_the_session_when_the_server_refuses_the_progress', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores()
          .givenProgressGatewayFailsWith(FailureKind.invalidInput);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutSucceeded()
          .thenEveryGameProgressIsEmpty()
          .thenThePendingScoreQueueIsEmpty()
          .thenTheStoredSessionIsCleared();
    });

    // A11 guest / BR-003-13: with no account on the device nothing is touched
    test(
      'should_keep_the_guest_progress_and_queue_when_no_session_is_stored',
      () async {
        // Arrange
        final api = AccountSyncTestApi()
            .givenPlayerAProgressInEveryGame()
            .givenPlayerAPendingScores();

        // Act
        await api.whenSigningOut();

        // Assert
        api
            .thenSignOutSucceeded()
            .thenTheStoredSessionIsCleared()
            .thenNothingWasSentToTheServer()
            .thenPlayerAProgressIsKept()
            .thenPlayerAPendingScoresAreKept();
      },
    );

    // A11 + A10: the session cannot be read, so nothing is sent or cleared
    test('should_report_unavailable_and_change_nothing_when_the_session_cannot_be_read', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenPlayerAPendingScores()
          .givenSessionStoreReadFailsWith(FailureKind.unavailable);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutFailedWith(FailureKind.unavailable)
          .thenNothingWasSentToTheServer()
          .thenTheStoredSessionIsKept()
          .thenPlayerAProgressIsKept()
          .thenPlayerAPendingScoresAreKept();
    });

    // A11 + A10 / BR-003-13: the device cannot empty a game's progress
    test('should_report_unavailable_and_keep_the_session_when_progress_cannot_be_cleared', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenTheProgressCannotBeCleared();

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutFailedWith(FailureKind.unavailable)
          .thenTheStoredSessionIsKept();
    });

    // A11 + A10 / BR-003-13: the device cannot read the queue to empty it
    test('should_report_unavailable_and_keep_the_session_when_the_queue_cannot_be_read', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenTheQueueCannotBeReadOnceSynced();

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutFailedWith(FailureKind.unavailable)
          .thenTheStoredSessionIsKept();
    });

    // A11 + A10 / BR-003-13: the device cannot drop the queued scores
    test('should_report_unavailable_and_keep_the_session_when_the_queue_cannot_be_emptied', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenExistingStoredSession()
          .givenPlayerAProgressInEveryGame()
          .givenQueueAcknowledgementFailsWith(FailureKind.unavailable);

      // Act
      await api.whenSigningOut();

      // Assert
      api
          .thenSignOutFailedWith(FailureKind.unavailable)
          .thenTheStoredSessionIsKept();
    });

    // A10: clearing the device storage fails
    test(
      'should_report_unavailable_and_keep_the_session_when_clearing_fails',
      () async {
        // Arrange
        final api = AccountSyncTestApi()
            .givenExistingStoredSession()
            .givenSessionStoreClearFailsWith(FailureKind.unavailable);

        // Act
        await api.whenSigningOut();

        // Assert
        api
            .thenSignOutFailedWith(FailureKind.unavailable)
            .thenTheStoredSessionIsKept();
      },
    );
  });

  group('UC-005 Leaderboard outbox sync and query use cases', () {
    // Main flow 4: submits pending scores for target game and marks them sent
    test('should_submit_pending_scores_for_game_and_mark_them_sent', () async {
      // Arrange
      final api = AccountSyncTestApi().givenQueuedScores([
        AccountSyncMother.linesScoreOf(350),
        AccountSyncMother.linesScoreOf(810),
        AccountSyncMother.mergeScoreOf(2048),
      ]);

      // Act
      await api.whenSyncingLeaderboard(AccountSyncMother.linesId);

      // Assert
      api
          .thenSyncLeaderboardSucceeded()
          .thenLeaderboardSubmitCallsCountIs(2)
          .thenPendingScoresForLinesCountIs(0)
          .thenAspectLogged('SyncLeaderboardUseCase', 'succeeded');
    });

    // Main flow 4 step 2: empty queue makes zero network calls
    test(
      'should_succeed_without_calling_gateway_when_score_queue_is_empty',
      () async {
        // Arrange
        final api = AccountSyncTestApi();

        // Act
        await api.whenSyncingLeaderboard(AccountSyncMother.linesId);

        // Assert
        api
            .thenSyncLeaderboardSucceeded()
            .thenLeaderboardGatewayWasNeverCalled();
      },
    );

    test('should_discard_an_invalid_score_and_submit_the_next_entry', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenQueuedScores([
            AccountSyncMother.linesScoreOf(2147483648),
            AccountSyncMother.linesScoreOf(700),
          ])
          .givenLeaderboardSubmitFailsOnCall(1, FailureKind.invalidInput);

      // Act
      await api.whenSyncingLeaderboard(AccountSyncMother.linesId);

      // Assert
      api
          .thenSyncLeaderboardSucceeded()
          .thenLeaderboardSubmitCallsCountIs(2)
          .thenPendingScoresForLinesCountIs(0);
    });

    // BR-005-4: partial batch marks already-accepted entries sent before returning failure
    test('should_mark_accepted_prefix_sent_and_keep_failed_rest_when_mid_batch_fails', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenQueuedScores([
            AccountSyncMother.linesScoreOf(300),
            AccountSyncMother.linesScoreOf(700),
          ])
          .givenLeaderboardSubmitFailsOnCall(2, FailureKind.unavailable);

      // Act
      await api.whenSyncingLeaderboard(AccountSyncMother.linesId);

      // Assert
      api
          .thenSyncLeaderboardFailedWith(FailureKind.unavailable)
          .thenLeaderboardSubmitCallsCountIs(2)
          .thenPendingScoresForLinesCountIs(1);
    });

    test('should_stop_submitting_when_local_acknowledgement_fails', () async {
      // Arrange
      final api = AccountSyncTestApi()
          .givenQueuedScores([
            AccountSyncMother.linesScoreOf(300),
            AccountSyncMother.linesScoreOf(700),
          ])
          .givenQueueAcknowledgementFailsWith(FailureKind.unavailable);

      // Act
      await api.whenSyncingLeaderboard(AccountSyncMother.linesId);

      // Assert
      api
          .thenSyncLeaderboardFailedWith(FailureKind.unavailable)
          .thenLeaderboardSubmitCallsCountIs(1)
          .thenPendingScoresForLinesCountIs(2);
    });

    // Main flow 5: query top scores
    test(
      'should_return_ranked_entries_when_querying_global_leaderboard',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenLeaderboardTopReturnsSample();

        // Act
        await api.whenQueryingLeaderboard(
          AccountSyncMother.validLinesLeaderboardQuery(),
        );

        // Assert
        api
            .thenGetLeaderboardReturnedTopEntries(2)
            .thenAspectLogged('GetLeaderboardUseCase', 'succeeded');
      },
    );

    // BR-005-2: blank LevelId rejected before calling leaderboard gateway
    test(
      'should_reject_with_invalid_input_when_leaderboard_level_id_is_blank',
      () async {
        // Arrange
        final api = AccountSyncTestApi().givenLeaderboardTopReturnsSample();

        // Act
        await api.whenQueryingLeaderboard(
          AccountSyncMother.blankLevelLeaderboardQuery(),
        );

        // Assert
        api
            .thenGetLeaderboardFailedWith(FailureKind.invalidInput)
            .thenLeaderboardGatewayWasNeverCalled();
      },
    );
  });
}
