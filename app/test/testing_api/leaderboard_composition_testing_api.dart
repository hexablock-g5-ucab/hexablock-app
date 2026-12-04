import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/composition/leaderboard_composition.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_view_model.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/recording_leaderboard_gateway.dart';
import '../presentation/mothers/leaderboard_mother.dart';

/// Scenarios for the leaderboard side of the composition root. The gateway
/// is a hand-written recording fake of the out-of-process API, so no
/// request leaves the test; the use case and its logging aspect are real.
class LeaderboardCompositionTestApi {
  final RecordingLeaderboardGateway _gateway = RecordingLeaderboardGateway(
    LeaderboardMother.threeRankedPlayers(),
  );
  final List<String> _logLines = [];
  List<LeaderboardGame> _games = LeaderboardMother.linesThenSort();
  LeaderboardComposition? _built;
  LeaderboardViewModel? _vm;

  LeaderboardComposition get _composition => _built ??= LeaderboardComposition(
    gateway: _gateway,
    games: _games,
    logger: DebugLogger(_logLines.add),
  );

  // Given

  LeaderboardCompositionTestApi givenTheGames(List<LeaderboardGame> games) {
    _games = games;
    return this;
  }

  LeaderboardCompositionTestApi givenTheGatewayCannotReachTheServer() {
    _gateway.answer(LeaderboardMother.failure(FailureKind.unavailable));
    return this;
  }

  // When

  /// Opens the screen through the `WidgetBuilder` that `AppProviders`
  /// takes as `leaderboardScreenBuilder`.
  Future<LeaderboardCompositionTestApi> whenTheScreenOpensFromTheSlot(
    WidgetTester tester,
  ) async {
    final WidgetBuilder slot = _composition.buildScreen;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Builder(builder: slot),
      ),
    );
    await tester.pumpAndSettle();
    return this;
  }

  Future<LeaderboardCompositionTestApi> whenTheBoardLoads() async {
    final vm = _vm = _composition.createViewModel();
    await vm.load();
    return this;
  }

  // Then

  LeaderboardCompositionTestApi thenTheGatewayWasAskedForTheGameWideBoardOf(
    GameId game,
  ) {
    expect(_gateway.queries, hasLength(1));
    expect(_gateway.queries.single.gameId, game);
    expect(_gateway.queries.single.levelId, isA<None<LevelId>>());
    return this;
  }

  LeaderboardCompositionTestApi thenTheGatewayWasAskedForTheLevelBoard(
    GameId game,
    LevelId level,
  ) {
    expect(_gateway.queries, hasLength(1));
    expect(_gateway.queries.single.gameId, game);
    expect(_gateway.queries.single.levelId, Some(level));
    return this;
  }

  /// D8: opening the leaderboard never sends pending scores.
  LeaderboardCompositionTestApi thenNoScoreWasSubmitted() {
    expect(_gateway.submitted, isEmpty);
    return this;
  }

  LeaderboardCompositionTestApi thenTheQueryWasLogged() {
    expect(_logLines, anyElement(contains('GetLeaderboardUseCase')));
    return this;
  }

  LeaderboardCompositionTestApi thenTheBoardShowsTheError(
    LeaderboardError error,
  ) {
    expect(_vm!.state.status, LeaderboardStatus.failed);
    expect(_vm!.state.error, error);
    return this;
  }
}
