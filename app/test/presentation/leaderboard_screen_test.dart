import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';

import 'mothers/leaderboard_mother.dart';
import 'testing_api/leaderboard_screen_testing_api.dart';

void main() {
  group('UC-005 / FR-017 · Leaderboard screen', () {
    // Flow 5.2: rank, name and score for every player
    testWidgets(
      'should_list_every_player_with_rank_name_and_score_when_the_board_loads',
      (tester) async {
        // Arrange
        final api = LeaderboardScreenTestApi(tester)
            .givenTheServerHasThreeRankedPlayers();

        // Act
        await api.whenTheLeaderboardOpens();

        // Assert
        api.thenEveryPlayerIsListedWithRankNameAndScore(
          LeaderboardMother.threeRankedRows(),
        );
      },
    );

    // D3: a game without levels has no level picker
    testWidgets('should_hide_the_level_picker_when_the_game_has_no_levels', (
      tester,
    ) async {
      // Arrange
      final api = LeaderboardScreenTestApi(tester)
          .givenTheGames(LeaderboardMother.linesThenSort());

      // Act
      await api.whenTheLeaderboardOpens();

      // Assert
      api.thenNoLevelPickerIsShown();
    });

    // D3: a game with levels offers one chip per level it was given
    testWidgets('should_offer_every_level_when_the_game_has_levels', (
      tester,
    ) async {
      // Arrange
      final api = await LeaderboardScreenTestApi(tester)
          .givenTheGames(LeaderboardMother.linesThenSort())
          .givenTheLeaderboardIsOpen();

      // Act
      await api.whenThePlayerOpensTheTabOf(LeaderboardMother.sort());

      // Assert
      api.thenTheLevelPickerOffers(LeaderboardMother.sortLevels());
    });

    // D2, D3: the tapped tab and level are the board asked for
    testWidgets('should_load_the_board_of_the_tab_and_level_the_player_taps', (
      tester,
    ) async {
      // Arrange
      final api = await LeaderboardScreenTestApi(tester)
          .givenTheGames(LeaderboardMother.linesThenSort())
          .givenTheLeaderboardIsOpen();

      // Act
      await api.whenThePlayerOpensTheTabAndLevel(
        LeaderboardMother.sort(),
        LeaderboardMother.secondSortLevel(),
      );

      // Assert
      api.thenTheLastRequestWasTheLevelBoard(
        LeaderboardMother.sort(),
        LeaderboardMother.secondSortLevel(),
      );
    });

    // D4: empty board
    testWidgets('should_show_the_empty_message_when_nobody_has_scored', (
      tester,
    ) async {
      // Arrange
      final api = LeaderboardScreenTestApi(tester).givenNobodyHasScored();

      // Act
      await api.whenTheLeaderboardOpens();

      // Assert
      api.thenTheEmptyMessageIsShown().thenNoErrorIsShown();
    });
  });

  group('UC-005 / FR-017 · Leaderboard screen failures and boundaries', () {
    // D4: the error and its retry button
    testWidgets(
      'should_show_no_connection_with_a_retry_button_when_the_server_cannot_be_reached',
      (tester) async {
        // Arrange
        final api = LeaderboardScreenTestApi(tester)
            .givenTheRequestFailsWith(FailureKind.unavailable);

        // Act
        await api.whenTheLeaderboardOpens();

        // Assert
        api.thenTheErrorIsShown(LeaderboardError.noConnection);
      },
    );

    // D5: retry asks for the same board again
    testWidgets('should_reload_the_same_board_when_the_player_taps_retry', (
      tester,
    ) async {
      // Arrange
      final api = LeaderboardScreenTestApi(tester)
          .givenTheRequestFailsWith(FailureKind.unavailable);
      await api.givenTheLeaderboardIsOpen();
      api.givenTheServerRecovers();

      // Act
      await api.whenThePlayerTapsRetry();

      // Assert
      api
          .thenTheSameBoardWasRequestedAgain()
          .thenNoErrorIsShown()
          .thenEveryPlayerIsListedWithRankNameAndScore(
            LeaderboardMother.threeRankedRows(),
          );
    });

    // Boundary: the API's longest display name on a narrow phone
    testWidgets(
      'should_fit_a_fifty_character_name_on_one_line_when_the_screen_is_narrow',
      (tester) async {
        // Arrange
        final api = LeaderboardScreenTestApi(tester)
            .givenAPlayerWithAFiftyCharacterName();

        // Act
        await api.whenTheLeaderboardOpens();

        // Assert
        api.thenTheNameFitsOnOneLine(LeaderboardMother.fiftyCharacterName());
      },
    );

    // FR-014 / D9: one localized message per state, in every language
    for (final language in const ['en', 'es']) {
      testWidgets(
        'should_have_a_distinct_message_for_every_leaderboard_state_when_the_language_is_$language',
        (tester) async {
          // Arrange
          final api = LeaderboardScreenTestApi(tester);

          // Act
          await api.whenEveryLeaderboardMessageIsShownIn(language);

          // Assert
          api.thenEveryMessageIsPresentAndDistinct();
        },
      );
    }
  });
}
