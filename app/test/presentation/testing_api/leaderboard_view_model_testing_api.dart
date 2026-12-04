import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_view_model.dart';

import '../../fakes/controlled_use_case.dart';
import '../../fakes/scripted_use_case.dart';
import '../mothers/leaderboard_mother.dart';

/// Scenarios for the leaderboard view model (UC-005 flow 5, FR-017). The
/// leaderboard use case is a hand-written fake, so no request leaves the
/// test. Most scenarios use [ScriptedUseCase]; the ones that need answers
/// out of order, or a use case that breaks, use [ControlledUseCase].
final class LeaderboardViewModelTestApi {
  final ScriptedUseCase<LeaderboardQuery, Leaderboard> _scripted =
      ScriptedUseCase(LeaderboardMother.threeRankedPlayers());
  final ControlledUseCase<LeaderboardQuery, Leaderboard> _controlled =
      ControlledUseCase();
  bool _answersAreControlled = false;
  List<LeaderboardGame> _games = LeaderboardMother.linesThenSort();
  LeaderboardViewModel? _vm;
  LeaderboardStatus? _statusWhilePending;
  int _requestsBeforeAct = 0;
  Object? _thrown;
  bool _actCompleted = false;
  final Object _defect = LeaderboardMother.defect();

  LeaderboardViewModel get _viewModel => _vm ??= LeaderboardViewModel(
    getLeaderboard: _answersAreControlled ? _controlled : _scripted,
    games: _games,
  );

  List<LeaderboardQuery> get _queries =>
      _answersAreControlled ? _controlled.inputs : _scripted.inputs;

  // Given

  LeaderboardViewModelTestApi givenTheGames(List<LeaderboardGame> games) {
    _games = games;
    return this;
  }

  LeaderboardViewModelTestApi givenTheServerHasThreeRankedPlayers() {
    _scripted.answer(LeaderboardMother.threeRankedPlayers());
    return this;
  }

  LeaderboardViewModelTestApi givenNobodyHasScored() {
    _scripted.answer(LeaderboardMother.nobodyScored());
    return this;
  }

  LeaderboardViewModelTestApi givenTheRequestFailsWith(FailureKind kind) {
    _scripted.answer(LeaderboardMother.failure(kind));
    return this;
  }

  /// From here on the server answers each request only when the scenario
  /// says so.
  LeaderboardViewModelTestApi givenTheAnswersArriveWhenTheTestSays() {
    _answersAreControlled = true;
    return this;
  }

  Future<LeaderboardViewModelTestApi> givenTheBoardIsShown() async {
    await _viewModel.load();
    return this;
  }

  Future<LeaderboardViewModelTestApi> givenTheBoardFailedWith(
    FailureKind kind,
  ) async {
    _scripted.answer(LeaderboardMother.failure(kind));
    await _viewModel.load();
    return this;
  }

  Future<LeaderboardViewModelTestApi> givenThePlayerSwitchedToGame(
    int index,
  ) async {
    await _viewModel.selectGame(index);
    return this;
  }

  Future<LeaderboardViewModelTestApi> givenThePlayerPickedLevel(
    LevelId level,
  ) async {
    await _viewModel.selectLevel(level);
    return this;
  }

  LeaderboardViewModelTestApi givenTheServerRecovers() {
    _scripted.answer(LeaderboardMother.threeRankedPlayers());
    return this;
  }

  // When

  Future<LeaderboardViewModelTestApi> whenTheBoardLoads() async {
    await _viewModel.load();
    return this;
  }

  Future<LeaderboardViewModelTestApi> whenThePlayerPicksLevel(
    LevelId level,
  ) async {
    _requestsBeforeAct = _queries.length;
    await _viewModel.selectLevel(level);
    return this;
  }

  /// The player taps the tab of the game at [index].
  Future<LeaderboardViewModelTestApi> whenThePlayerPicksTheGame(
    int index,
  ) async {
    _requestsBeforeAct = _queries.length;
    await _viewModel.selectGame(index);
    return this;
  }

  /// The player opens another game, then comes back to [index].
  Future<LeaderboardViewModelTestApi> whenThePlayerLeavesAndReturnsToGame(
    int index,
  ) async {
    await _viewModel.selectGame(index == 0 ? 1 : 0);
    await _viewModel.selectGame(index);
    return this;
  }

  Future<LeaderboardViewModelTestApi> whenThePlayerRetries() async {
    _requestsBeforeAct = _queries.length;
    await _viewModel.retry();
    return this;
  }

  /// Looks at the board of the second game while its answer has not
  /// arrived yet.
  Future<LeaderboardViewModelTestApi>
  whenThePlayerSwitchesGameWhileTheAnswerIsOnItsWay() async {
    _scripted.hold();
    final pending = _viewModel.selectGame(1);
    _statusWhilePending = _viewModel.state.status;
    _scripted.release();
    await pending;
    return this;
  }

  Future<LeaderboardViewModelTestApi>
  whenTheSameBoardIsRequestedTwiceWhileLoading() async {
    _scripted.hold();
    final first = _viewModel.load();
    final second = _viewModel.load();
    _scripted.release();
    await Future.wait([first, second]);
    return this;
  }

  /// The game-wide board of the first game is still on its way when the
  /// player switches to the second game; the second answer arrives first.
  Future<LeaderboardViewModelTestApi>
  whenThePlayerSwitchesGameBeforeTheFirstAnswerArrives() async {
    final first = _viewModel.load();
    final second = _viewModel.selectGame(1);
    _controlled.answer(1, LeaderboardMother.sortLevelBoard());
    await second;
    _controlled.answer(0, LeaderboardMother.linesBoard());
    await first;
    return this;
  }

  Future<LeaderboardViewModelTestApi> whenTheUseCaseBreaks() async {
    final pending = _viewModel.load();
    _controlled.breakWith(0, _defect);
    try {
      await pending;
    } catch (error) {
      _thrown = error;
    }
    return this;
  }

  Future<LeaderboardViewModelTestApi>
  whenTheScreenClosesBeforeTheAnswerArrives() async {
    _scripted.hold();
    final pending = _viewModel.load();
    _viewModel.dispose();
    _scripted.release();
    try {
      await pending;
      _actCompleted = true;
    } catch (error) {
      _thrown = error;
    }
    return this;
  }

  LeaderboardViewModelTestApi whenAViewModelIsCreatedWithNoGames() {
    try {
      LeaderboardViewModel(getLeaderboard: _scripted, games: const []);
    } catch (error) {
      _thrown = error;
    }
    return this;
  }

  LeaderboardViewModelTestApi whenAGameWithLevelsIsDescribedWithoutLevelIds() {
    try {
      LeaderboardGame.levels(
        id: LeaderboardMother.sort(),
        title: (text) => text.sort_title,
        levels: const [],
      );
    } catch (error) {
      _thrown = error;
    }
    return this;
  }

  // Then

  LeaderboardViewModelTestApi thenTheBoardShows(List<(int, String, int)> rows) {
    expect(_viewModel.state.status, LeaderboardStatus.loaded);
    expect([
      for (final row in _viewModel.state.rows)
        (row.rank, row.displayName, row.score),
    ], orderedEquals(rows));
    return this;
  }

  LeaderboardViewModelTestApi thenTheStatusIs(LeaderboardStatus status) {
    expect(_viewModel.state.status, status);
    return this;
  }

  LeaderboardViewModelTestApi thenTheStatusWhilePendingWas(
    LeaderboardStatus status,
  ) {
    expect(_statusWhilePending, status);
    return this;
  }

  LeaderboardViewModelTestApi thenNoRowIsShown() {
    expect(_viewModel.state.rows, isEmpty);
    return this;
  }

  LeaderboardViewModelTestApi thenTheErrorIs(LeaderboardError error) {
    expect(_viewModel.state.status, LeaderboardStatus.failed);
    expect(_viewModel.state.error, error);
    return this;
  }

  LeaderboardViewModelTestApi thenNoErrorIsShown() {
    expect(_viewModel.state.error, isNull);
    return this;
  }

  LeaderboardViewModelTestApi thenTheLastRequestWasTheGameWideBoardOf(
    GameId game,
  ) {
    expect(_queries, isNotEmpty);
    expect(_queries.last.gameId, game);
    expect(_queries.last.levelId, isA<None<LevelId>>());
    return this;
  }

  LeaderboardViewModelTestApi thenTheLastRequestWasTheLevelBoard(
    GameId game,
    LevelId level,
  ) {
    expect(_queries, isNotEmpty);
    expect(_queries.last.gameId, game);
    expect(_queries.last.levelId, Some(level));
    return this;
  }

  LeaderboardViewModelTestApi thenTheSelectedGameIs(int index) {
    expect(_viewModel.state.gameIndex, index);
    return this;
  }

  LeaderboardViewModelTestApi thenTheSelectedLevelIs(LevelId? level) {
    expect(_viewModel.state.level, level);
    return this;
  }

  LeaderboardViewModelTestApi thenExactlyRequestsWereMade(int count) {
    expect(_queries, hasLength(count));
    return this;
  }

  LeaderboardViewModelTestApi thenNoNewRequestWasMade() {
    expect(_queries, hasLength(_requestsBeforeAct));
    return this;
  }

  LeaderboardViewModelTestApi thenTheSameBoardWasRequestedAgain() {
    expect(_queries, hasLength(_requestsBeforeAct + 1));
    final again = _queries.last;
    final before = _queries[_requestsBeforeAct - 1];
    expect(again.gameId, before.gameId);
    expect(again.levelId, before.levelId);
    return this;
  }

  LeaderboardViewModelTestApi thenTheDefectWasPassedOn() {
    expect(_thrown, same(_defect));
    return this;
  }

  LeaderboardViewModelTestApi thenNothingWasThrown() {
    expect(_thrown, isNull);
    expect(_actCompleted, isTrue);
    return this;
  }

  /// Refused with an [ArgumentError] naming [argument].
  LeaderboardViewModelTestApi thenItWasRefused(String argument) {
    expect(
      _thrown,
      isA<ArgumentError>().having((e) => e.name, 'name', argument),
    );
    return this;
  }
}
