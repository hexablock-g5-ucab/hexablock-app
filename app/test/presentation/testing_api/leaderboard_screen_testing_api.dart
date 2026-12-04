import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_ui_models.dart';
import 'package:hexablock/presentation/leaderboard/leaderboard_view_model.dart';
import 'package:hexablock/presentation/screens/leaderboard_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scripted_use_case.dart';
import '../mothers/leaderboard_mother.dart';

/// Scenarios for the leaderboard screen (UC-005 flow 5, FR-017, FR-014).
/// The use case is a hand-written fake, so no request leaves the test.
/// Widgets are found by key, so the scenarios hold in every language.
///
/// Keys the screen exposes: `leaderboard-game-<gameId>` for each tab,
/// `leaderboard-level-picker` around the level chips,
/// `leaderboard-level-<levelId>` for each chip, `leaderboard-row-<rank>`
/// for each row, `leaderboard-row-name-<rank>` for the name in it,
/// `leaderboard-loading`, `leaderboard-empty`, `leaderboard-error` and
/// `leaderboard-retry`.
final class LeaderboardScreenTestApi {
  LeaderboardScreenTestApi(this._tester);

  final WidgetTester _tester;

  final ScriptedUseCase<LeaderboardQuery, Leaderboard> _getLeaderboard =
      ScriptedUseCase(LeaderboardMother.threeRankedPlayers());
  List<LeaderboardGame> _games = LeaderboardMother.linesThenSort();
  int _requestsBeforeAct = 0;
  final List<String> _messages = [];

  static const _levelPicker = Key('leaderboard-level-picker');
  static const _empty = Key('leaderboard-empty');
  static const _error = Key('leaderboard-error');
  static const _retry = Key('leaderboard-retry');

  static Key _gameTab(GameId game) => Key('leaderboard-game-${game.value}');

  static Key _levelChip(LevelId level) =>
      Key('leaderboard-level-${level.value}');

  static Key _row(int rank) => Key('leaderboard-row-$rank');

  static Key _rowName(int rank) => Key('leaderboard-row-name-$rank');

  // Given

  LeaderboardScreenTestApi givenTheGames(List<LeaderboardGame> games) {
    _games = games;
    return this;
  }

  LeaderboardScreenTestApi givenTheServerHasThreeRankedPlayers() {
    _getLeaderboard.answer(LeaderboardMother.threeRankedPlayers());
    return this;
  }

  LeaderboardScreenTestApi givenNobodyHasScored() {
    _getLeaderboard.answer(LeaderboardMother.nobodyScored());
    return this;
  }

  LeaderboardScreenTestApi givenTheRequestFailsWith(FailureKind kind) {
    _getLeaderboard.answer(LeaderboardMother.failure(kind));
    return this;
  }

  LeaderboardScreenTestApi givenAPlayerWithAFiftyCharacterName() {
    _getLeaderboard.answer(LeaderboardMother.playerWithAFiftyCharacterName());
    return this;
  }

  LeaderboardScreenTestApi givenTheServerRecovers() {
    _getLeaderboard.answer(LeaderboardMother.threeRankedPlayers());
    return this;
  }

  Future<LeaderboardScreenTestApi> givenTheLeaderboardIsOpen() async {
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = const Size(360, 640);
    addTearDown(_tester.view.resetDevicePixelRatio);
    addTearDown(_tester.view.resetPhysicalSize);
    await _tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: LeaderboardScreen(
          createViewModel: () => LeaderboardViewModel(
            getLeaderboard: _getLeaderboard,
            games: _games,
          ),
        ),
      ),
    );
    await _tester.pumpAndSettle();
    return this;
  }

  // When

  Future<LeaderboardScreenTestApi> whenTheLeaderboardOpens() =>
      givenTheLeaderboardIsOpen();

  Future<LeaderboardScreenTestApi> whenThePlayerOpensTheTabOf(
    GameId game,
  ) async {
    await _tap(_gameTab(game));
    return this;
  }

  Future<LeaderboardScreenTestApi> whenThePlayerOpensTheTabAndLevel(
    GameId game,
    LevelId level,
  ) async {
    await _tap(_gameTab(game));
    await _tap(_levelChip(level));
    return this;
  }

  Future<LeaderboardScreenTestApi> whenThePlayerTapsRetry() async {
    _requestsBeforeAct = _getLeaderboard.inputs.length;
    await _tap(_retry);
    return this;
  }

  /// Resolves the text of every state message, the title, a level label
  /// and a row description.
  Future<LeaderboardScreenTestApi> whenEveryLeaderboardMessageIsShownIn(
    String language,
  ) async {
    await _tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Builder(
          builder: (context) {
            final text = context.l10n;
            _messages
              ..clear()
              ..addAll([
                text.common_leaderboardTitle,
                text.common_leaderboardEmpty,
                text.common_leaderboardLevelLabel(1),
                text.common_leaderboardRowSemantics(1, 'Ana', 120),
                for (final error in LeaderboardError.values)
                  text.leaderboardError(error),
              ]);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return this;
  }

  // Then

  LeaderboardScreenTestApi thenEveryPlayerIsListedWithRankNameAndScore(
    List<(int, String, int)> rows,
  ) {
    for (final (rank, name, score) in rows) {
      final row = find.byKey(_row(rank));
      expect(row, findsOneWidget, reason: 'row $rank');
      for (final shown in ['$rank', name, '$score']) {
        expect(
          find.descendant(of: row, matching: find.text(shown)),
          findsOneWidget,
          reason: 'row $rank shows $shown',
        );
      }
    }
    expect(find.byKey(_row(rows.length + 1)), findsNothing);
    return this;
  }

  LeaderboardScreenTestApi thenNoLevelPickerIsShown() {
    expect(find.byKey(_levelPicker), findsNothing);
    return this;
  }

  LeaderboardScreenTestApi thenTheLevelPickerOffers(List<LevelId> levels) {
    expect(find.byKey(_levelPicker), findsOneWidget);
    for (final level in levels) {
      expect(
        find.descendant(
          of: find.byKey(_levelPicker),
          matching: find.byKey(_levelChip(level)),
        ),
        findsOneWidget,
        reason: level.value,
      );
    }
    return this;
  }

  LeaderboardScreenTestApi thenTheLastRequestWasTheLevelBoard(
    GameId game,
    LevelId level,
  ) {
    final last = _getLeaderboard.inputs.last;
    expect(last.gameId, game);
    expect(last.levelId, Some(level));
    return this;
  }

  LeaderboardScreenTestApi thenTheEmptyMessageIsShown() {
    final shown = find.descendant(
      of: find.byKey(_empty),
      matching: find.byType(Text),
    );
    expect(
      _tester.widget<Text>(shown).data,
      _tester.element(shown).l10n.common_leaderboardEmpty,
    );
    return this;
  }

  LeaderboardScreenTestApi thenTheErrorIsShown(LeaderboardError error) {
    final shown = find.descendant(
      of: find.byKey(_error),
      matching: find.byType(Text),
    );
    expect(
      _tester.widget<Text>(shown.first).data,
      _tester.element(shown.first).l10n.leaderboardError(error),
    );
    expect(find.byKey(_retry), findsOneWidget);
    return this;
  }

  LeaderboardScreenTestApi thenNoErrorIsShown() {
    expect(find.byKey(_error), findsNothing);
    return this;
  }

  LeaderboardScreenTestApi thenTheSameBoardWasRequestedAgain() {
    final queries = _getLeaderboard.inputs;
    expect(queries, hasLength(_requestsBeforeAct + 1));
    expect(queries.last.gameId, queries[_requestsBeforeAct - 1].gameId);
    expect(queries.last.levelId, queries[_requestsBeforeAct - 1].levelId);
    return this;
  }

  /// The name stays on one line and is cut with an ellipsis; nothing
  /// overflows.
  LeaderboardScreenTestApi thenTheNameFitsOnOneLine(String name) {
    expect(_tester.takeException(), isNull);
    final shown = _tester.widget<Text>(find.byKey(_rowName(1)));
    expect(shown.data, name);
    expect(shown.maxLines, 1);
    expect(shown.overflow, TextOverflow.ellipsis);
    return this;
  }

  LeaderboardScreenTestApi thenEveryMessageIsPresentAndDistinct() {
    expect(_messages, isNotEmpty);
    for (final message in _messages) {
      expect(message.trim(), isNotEmpty);
    }
    expect(_messages.toSet(), hasLength(_messages.length));
    return this;
  }

  // Helpers

  Future<void> _tap(Key key) async {
    final target = find.byKey(key);
    await _tester.ensureVisible(target);
    await _tester.tap(target);
    await _tester.pumpAndSettle();
  }
}
