import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';

import '../presentation/mothers/leaderboard_mother.dart';
import '../testing_api/leaderboard_composition_testing_api.dart';

void main() {
  group('UC-005 / FR-017 · Leaderboard composition', () {
    // Flow 5.2 / D1, D2, D8: the slot's screen asks the gateway for the
    // first game, without a level, and sends no score
    testWidgets(
      'should_send_the_first_game_without_a_level_to_the_gateway_when_the_screen_opens',
      (tester) async {
        // Arrange
        final api = LeaderboardCompositionTestApi().givenTheGames(
          LeaderboardMother.linesThenSort(),
        );

        // Act
        await api.whenTheScreenOpensFromTheSlot(tester);

        // Assert
        api
            .thenTheGatewayWasAskedForTheGameWideBoardOf(
              LeaderboardMother.lines(),
            )
            .thenNoScoreWasSubmitted();
      },
    );

    // FR-017 per level / D3: the level the builder passed in reaches the API
    test(
      'should_send_the_level_to_the_gateway_when_a_game_with_levels_is_shown',
      () async {
        // Arrange
        final api = LeaderboardCompositionTestApi().givenTheGames(
          LeaderboardMother.sortThenLines(),
        );

        // Act
        await api.whenTheBoardLoads();

        // Assert
        api.thenTheGatewayWasAskedForTheLevelBoard(
          LeaderboardMother.sort(),
          LeaderboardMother.firstSortLevel(),
        );
      },
    );

    // NFR-006: the query goes through the LoggingUseCase aspect
    test(
      'should_log_the_leaderboard_query_through_the_logging_aspect',
      () async {
        // Arrange
        final api = LeaderboardCompositionTestApi();

        // Act
        await api.whenTheBoardLoads();

        // Assert
        api.thenTheQueryWasLogged();
      },
    );

    // D4: an unreachable server shows the no-connection error
    test(
      'should_show_no_connection_when_the_gateway_cannot_reach_the_server',
      () async {
        // Arrange
        final api = LeaderboardCompositionTestApi()
            .givenTheGatewayCannotReachTheServer();

        // Act
        await api.whenTheBoardLoads();

        // Assert
        api.thenTheBoardShowsTheError(LeaderboardError.noConnection);
      },
    );
  });
}
