import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';

import 'mothers/leaderboard_mother.dart';
import 'testing_api/leaderboard_view_model_testing_api.dart';

void main() {
  group('UC-005 / FR-017 · Query the leaderboard from the app', () {
    // Flow 5.2: the server's order is the ranking, ranks start at 1
    test('should_show_the_players_ranked_from_one_in_the_server_order_when_the_board_loads', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi()
          .givenTheServerHasThreeRankedPlayers();

      // Act
      await api.whenTheBoardLoads();

      // Assert
      api
          .thenTheBoardShows(LeaderboardMother.threeRankedRows())
          .thenNoErrorIsShown();
    });

    // FR-017 per game / D6: a game without levels never sends a level
    test('should_ask_for_the_game_wide_board_without_a_level_when_the_game_has_no_levels', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi().givenTheGames(
        LeaderboardMother.linesThenSort(),
      );

      // Act
      await api.whenTheBoardLoads();

      // Assert
      api
          .thenTheLastRequestWasTheGameWideBoardOf(LeaderboardMother.lines())
          .thenTheSelectedLevelIs(null);
    });

    // FR-017 per level / D3: a game with levels opens on its first level
    test(
      'should_ask_for_the_first_level_when_a_game_with_levels_is_opened',
      () async {
        // Arrange
        final api = LeaderboardViewModelTestApi().givenTheGames(
          LeaderboardMother.sortThenLines(),
        );

        // Act
        await api.whenTheBoardLoads();

        // Assert
        api
            .thenTheLastRequestWasTheLevelBoard(
              LeaderboardMother.sort(),
              LeaderboardMother.firstSortLevel(),
            )
            .thenTheSelectedLevelIs(LeaderboardMother.firstSortLevel());
      },
    );

    // FR-017 per level / D3: the picked level is the one asked for
    test(
      'should_ask_for_the_chosen_level_when_the_player_picks_another_level',
      () async {
        // Arrange
        final api = await LeaderboardViewModelTestApi()
            .givenTheGames(LeaderboardMother.linesThenSort())
            .givenThePlayerSwitchedToGame(1);

        // Act
        await api.whenThePlayerPicksLevel(LeaderboardMother.thirdSortLevel());

        // Assert
        api
            .thenTheLastRequestWasTheLevelBoard(
              LeaderboardMother.sort(),
              LeaderboardMother.thirdSortLevel(),
            )
            .thenTheSelectedLevelIs(LeaderboardMother.thirdSortLevel());
      },
    );

    // D3: switching game starts that game from its first level
    test('should_ask_for_the_new_game_from_its_first_level_when_the_player_switches_game', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi().givenTheGames(
        LeaderboardMother.linesThenSort(),
      );
      await api.givenThePlayerSwitchedToGame(1);
      await api.givenThePlayerPickedLevel(LeaderboardMother.secondSortLevel());

      // Act
      await api.whenThePlayerLeavesAndReturnsToGame(1);

      // Assert
      api
          .thenTheSelectedGameIs(1)
          .thenTheLastRequestWasTheLevelBoard(
            LeaderboardMother.sort(),
            LeaderboardMother.firstSortLevel(),
          );
    });

    // D4: loading while the answer is on its way
    test('should_show_loading_while_the_next_board_is_on_its_way', () async {
      // Arrange
      final api = await LeaderboardViewModelTestApi()
          .givenTheGames(LeaderboardMother.linesThenSort())
          .givenTheBoardIsShown();

      // Act
      await api.whenThePlayerSwitchesGameWhileTheAnswerIsOnItsWay();

      // Assert
      api
          .thenTheStatusWhilePendingWas(LeaderboardStatus.loading)
          .thenTheStatusIs(LeaderboardStatus.loaded);
    });

    // D4: an empty board is not an error
    test('should_show_the_empty_state_when_nobody_has_scored_yet', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi().givenNobodyHasScored();

      // Act
      await api.whenTheBoardLoads();

      // Assert
      api
          .thenTheStatusIs(LeaderboardStatus.empty)
          .thenNoRowIsShown()
          .thenNoErrorIsShown();
    });

    // D5: retry asks again for the same board
    test('should_ask_again_for_the_same_board_when_the_player_retries_after_an_error', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi().givenTheGames(
        LeaderboardMother.sortThenLines(),
      );
      await api.givenTheBoardFailedWith(FailureKind.unavailable);
      api.givenTheServerRecovers();

      // Act
      await api.whenThePlayerRetries();

      // Assert
      api
          .thenTheSameBoardWasRequestedAgain()
          .thenTheBoardShows(LeaderboardMother.threeRankedRows())
          .thenNoErrorIsShown();
    });
  });

  group('UC-005 / FR-017 · Leaderboard failures and boundaries', () {
    // D4: no connection, or the server cannot be reached
    test(
      'should_show_no_connection_when_the_server_cannot_be_reached',
      () async {
        // Arrange
        final api = LeaderboardViewModelTestApi().givenTheRequestFailsWith(
          FailureKind.unavailable,
        );

        // Act
        await api.whenTheBoardLoads();

        // Assert
        api.thenTheErrorIs(LeaderboardError.noConnection).thenNoRowIsShown();
      },
    );

    // D4, D6, BR-005-2: every other failure shows the generic error
    for (final kind in LeaderboardMother.failuresOtherThanUnavailable()) {
      test(
        'should_show_the_generic_error_when_the_request_fails_with_${kind.name}',
        () async {
          // Arrange
          final api = LeaderboardViewModelTestApi().givenTheRequestFailsWith(
            kind,
          );

          // Act
          await api.whenTheBoardLoads();

          // Assert
          api.thenTheErrorIs(LeaderboardError.unexpected).thenNoRowIsShown();
        },
      );
    }

    // D4: a late answer for a board no longer selected is discarded
    test('should_ignore_an_older_answer_when_the_player_switched_game_before_it_arrived', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi()
          .givenTheGames(LeaderboardMother.linesThenSort())
          .givenTheAnswersArriveWhenTheTestSays();

      // Act
      await api.whenThePlayerSwitchesGameBeforeTheFirstAnswerArrives();

      // Assert
      api
          .thenTheSelectedGameIs(1)
          .thenTheBoardShows(LeaderboardMother.sortLevelRows());
    });

    // D5: one request per board while it is loading
    test('should_ask_only_once_when_the_same_board_is_requested_while_it_is_loading', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi()
          .givenTheServerHasThreeRankedPlayers();

      // Act
      await api.whenTheSameBoardIsRequestedTwiceWhileLoading();

      // Assert
      api
          .thenExactlyRequestsWereMade(1)
          .thenTheBoardShows(LeaderboardMother.threeRankedRows());
    });

    // D3: picking the level already shown asks nothing
    test(
      'should_ask_nothing_when_the_player_picks_the_level_already_shown',
      () async {
        // Arrange
        final api = await LeaderboardViewModelTestApi()
            .givenTheGames(LeaderboardMother.sortThenLines())
            .givenTheBoardIsShown();

        // Act
        await api.whenThePlayerPicksLevel(LeaderboardMother.firstSortLevel());

        // Assert
        api.thenNoNewRequestWasMade().thenTheSelectedLevelIs(
          LeaderboardMother.firstSortLevel(),
        );
      },
    );

    // D3: tapping the game already shown keeps its level and asks nothing
    test(
      'should_ask_nothing_when_the_player_picks_the_game_already_shown',
      () async {
        // Arrange
        final api = await LeaderboardViewModelTestApi()
            .givenTheGames(LeaderboardMother.sortThenLines())
            .givenTheBoardIsShown();
        await api.givenThePlayerPickedLevel(
          LeaderboardMother.secondSortLevel(),
        );

        // Act
        await api.whenThePlayerPicksTheGame(0);

        // Assert
        api
            .thenNoNewRequestWasMade()
            .thenTheSelectedGameIs(0)
            .thenTheSelectedLevelIs(LeaderboardMother.secondSortLevel());
      },
    );

    // D4: a defect does not leave the board loading forever
    test(
      'should_leave_loading_and_pass_the_defect_on_when_the_use_case_breaks',
      () async {
        // Arrange
        final api = LeaderboardViewModelTestApi()
            .givenTheAnswersArriveWhenTheTestSays();

        // Act
        await api.whenTheUseCaseBreaks();

        // Assert
        api.thenTheDefectWasPassedOn().thenTheErrorIs(
          LeaderboardError.unexpected,
        );
      },
    );

    // D4: closing the screen while loading is safe
    test(
      'should_stay_silent_when_an_answer_arrives_after_the_screen_closed',
      () async {
        // Arrange
        final api = LeaderboardViewModelTestApi()
            .givenTheServerHasThreeRankedPlayers();

        // Act
        await api.whenTheScreenClosesBeforeTheAnswerArrives();

        // Assert
        api.thenNothingWasThrown();
      },
    );

    // D3: a game with levels needs at least one level id
    test('should_refuse_a_game_with_levels_when_it_has_no_level_ids', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi();

      // Act
      api.whenAGameWithLevelsIsDescribedWithoutLevelIds();

      // Assert
      api.thenItWasRefused('levels');
    });

    // D2: the screen needs at least one game
    test('should_refuse_a_leaderboard_when_it_has_no_games', () async {
      // Arrange
      final api = LeaderboardViewModelTestApi();

      // Act
      api.whenAViewModelIsCreatedWithNoGames();

      // Assert
      api.thenItWasRefused('games');
    });
  });
}
