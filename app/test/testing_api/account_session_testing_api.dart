import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/composition/network_composition.dart';
import 'package:hexablock/composition/suite_composition.dart';
import 'package:hexablock/l10n/app_localizations.dart';
import 'package:hexablock/main.dart';
import 'package:hexablock/platform/flutter_level_asset_loader.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/in_memory_secret_storage.dart';
import '../fakes/recording_transport.dart';
import '../features/levels/mothers/sort_levels_mother.dart';
import '../mothers/account_data_mother.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the profile button of Home on the production suite (UC-003
/// A4, A11, BR-003-13). The device storage lives in memory and the recording
/// transport stands in for the API, so no request leaves the test.
final class AccountSessionTestApi {
  AccountSessionTestApi(this._tester);

  final WidgetTester _tester;
  final RecordingTransport _transport = RecordingTransport();
  final InMemoryProgressRepository _progress = InMemoryProgressRepository();
  late final NetworkComposition _network = NetworkComposition(
    storage: InMemorySecretStorage(),
    transport: _transport,
  );

  static const _homeProfile = Key('home-auth');
  static const _accountStatus = Key('account-status');
  static const _accountSignOut = Key('account-sign-out');
  static const _accountSignOutError = Key('account-sign-out-error');
  static const _signInSubmit = Key('sign-in-submit');
  static const _linesBest = Key('lines-best-score');
  static const _sortProgress = Key('progress-summary-hexa-sort');
  static const _mergeBest = Key('progress-summary-hexa-merge');
  static const _openSort = Key('open-hexa-sort');
  static const _firstSortLevel = ValueKey('sort-level-sort-001');
  static const _firstSortLevelDone = ValueKey('sort-level-done-sort-001');

  // Given

  Future<AccountSessionTestApi> givenThePlayerIsSignedIn() async {
    await _network.sessionStore.save(SessionMother.stored());
    return this;
  }

  /// Player A is signed in and has progress in every game on the device.
  Future<AccountSessionTestApi> givenPlayerAIsSignedInWithProgress() async {
    await givenThePlayerIsSignedIn();
    for (final progress in AccountDataMother.playerAProgress()) {
      await _progress.save(progress);
    }
    return this;
  }

  /// The API merges the progress that sign out sends for every game.
  AccountSessionTestApi givenTheApiIsReachable() {
    for (final game in AccountDataMother.everyGame()) {
      _transport.replyWithJson(200, AccountDataMother.playerAMergedReply(game));
    }
    return this;
  }

  /// The API answers `503` (A7).
  AccountSessionTestApi givenTheApiIsDown() {
    _transport.replyWithJson(503, AccountDataMother.serviceUnavailable());
    return this;
  }

  Future<AccountSessionTestApi> givenHomeIsOpen() async {
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = const Size(900, 1000);
    addTearDown(_tester.view.resetPhysicalSize);
    addTearDown(_tester.view.resetDevicePixelRatio);
    final suite = SuiteComposition(
      network: _network,
      progress: _progress,
      scores: InMemoryScoreQueue(),
      audio: AudioManager(),
      levelAssets: FlutterLevelAssetLoader(
        bundle: FakeAssetBundle({
          AccountDataMother.sortLevelPath(): AccountDataMother.sortLevelJson(),
        }),
        assetPathsByGame: {
          'hexa-sort': [AccountDataMother.sortLevelPath()],
        },
      ),
    );
    addTearDown(suite.settings.dispose);
    await _tester.pumpWidget(
      MyApp(providers: suite.providers, settings: suite.settings),
    );
    await _tester.pumpAndSettle();
    return this;
  }

  Future<AccountSessionTestApi> givenThePlayerOpenedTheProfile() async {
    await _tap(_homeProfile);
    return this;
  }

  Future<AccountSessionTestApi> givenThePlayerSignedOut() async {
    givenTheApiIsReachable();
    await _tap(_accountSignOut);
    return this;
  }

  // When

  Future<AccountSessionTestApi> whenThePlayerOpensTheProfile() async {
    await _tap(_homeProfile);
    return this;
  }

  Future<AccountSessionTestApi> whenThePlayerTapsSignOut() async {
    await _tap(_accountSignOut);
    return this;
  }

  /// Opens Sort's level list; the API offers no remote level, so the
  /// bundled one is shown.
  Future<AccountSessionTestApi> whenThePlayerOpensSort() async {
    _transport.replyWithJson(200, <Object>[]);
    await _tap(_openSort);
    return this;
  }

  // Then

  AccountSessionTestApi thenTheAccountViewIsVisible() {
    expect(find.byKey(_accountStatus), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsOneWidget);
    expect(find.byKey(_signInSubmit), findsNothing);
    return this;
  }

  AccountSessionTestApi thenTheSignInFormIsVisible() {
    expect(find.byKey(_signInSubmit), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsNothing);
    return this;
  }

  AccountSessionTestApi thenHomeIsVisible() {
    expect(find.byKey(_homeProfile), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsNothing);
    expect(find.byKey(_signInSubmit), findsNothing);
    return this;
  }

  Future<AccountSessionTestApi> thenNoSessionIsStored() async {
    final stored = await _network.sessionStore.read();
    expect(
      stored,
      isA<Success<Optional<Session>, AppFailure>>().having(
        (s) => s.value,
        'session',
        isA<None<Session>>(),
      ),
    );
    return this;
  }

  Future<AccountSessionTestApi> thenTheSessionIsKept() async {
    final stored = await _network.sessionStore.read();
    expect(
      stored,
      isA<Success<Optional<Session>, AppFailure>>().having(
        (s) => s.value,
        'session',
        isA<Some<Session>>(),
      ),
    );
    return this;
  }

  /// Sign out synced each game's progress before clearing it.
  AccountSessionTestApi thenEveryGameWasSyncedBeforeSigningOut() {
    expect(
      [
        for (final request in _transport.requests)
          '${request.method} ${request.uri.path}',
      ],
      [
        for (final game in AccountDataMother.everyGame())
          'PUT /progress/${game.value}',
      ],
    );
    return this;
  }

  Future<AccountSessionTestApi> thenNoProgressIsLeftOnTheDevice() async {
    for (final game in AccountDataMother.everyGame()) {
      final stored = await _progress.load(game);
      expect(
        stored,
        isA<Success<Progress, AppFailure>>().having(
          (s) => s.value.data,
          'data',
          isEmpty,
        ),
      );
    }
    return this;
  }

  Future<AccountSessionTestApi> thenPlayerAProgressIsKept() async {
    for (final progress in AccountDataMother.playerAProgress()) {
      final stored = await _progress.load(progress.gameId);
      expect(
        stored,
        isA<Success<Progress, AppFailure>>().having(
          (s) => s.value.data,
          'data',
          progress.data,
        ),
      );
    }
    return this;
  }

  AccountSessionTestApi thenTheSignOutErrorIsVisible() {
    expect(find.byKey(_accountSignOutError), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsOneWidget);
    return this;
  }

  /// Home's records read like a fresh install: no best and no level.
  AccountSessionTestApi thenHomeShowsNoProgress() {
    final text = AppLocalizations.of(_tester.element(find.byKey(_linesBest)))!;
    expect(_textOf(_linesBest), text.common_bestScore(0));
    expect(_textOf(_sortProgress), text.common_levelsProgress(0));
    expect(_textOf(_mergeBest), text.common_bestScore(0));
    return this;
  }

  AccountSessionTestApi thenNoSortLevelIsCompleted() {
    expect(find.byKey(_firstSortLevel), findsOneWidget);
    expect(find.byKey(_firstSortLevelDone), findsNothing);
    return this;
  }

  Future<void> whenOpeningAccountSettings() =>
      _tap(const Key('account-settings'));

  void thenSettingsAreVisible() {
    expect(find.byKey(const Key('settings-mute-switch')), findsOneWidget);
    expect(find.byKey(const Key('settings-lang-system')), findsOneWidget);
  }

  // Helpers

  String? _textOf(Key key) => (_tester.widget(find.byKey(key)) as Text).data;

  Future<void> _tap(Key key) async {
    final target = find.byKey(key);
    await _tester.ensureVisible(target);
    await _tester.tap(target);
    await _tester.pumpAndSettle();
  }
}
