import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/composition/network_composition.dart';
import 'package:hexablock/composition/suite_composition.dart';
import 'package:hexablock/features/settings/settings_screen.dart';
import 'package:hexablock/main.dart';
import 'package:hexablock/platform/flutter_level_asset_loader.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/in_memory_secret_storage.dart';
import '../../fakes/recording_transport.dart';
import '../../features/levels/mothers/sort_levels_mother.dart';

const _levelPath = 'assets/levels/sort/sort-001.json';
const _levelJson = '''
{
  "schemaVersion": 1, "gameId": "hexa-sort", "levelId": "sort-001",
  "order": 1, "board": {"shape": "hexagon", "radius": 2},
  "spec": {"goal": {"type": "score", "target": 100},
           "colors": ["red", "blue"], "seed": 42}
}
''';

final class SuiteIntegrationTestingApi {
  SuiteIntegrationTestingApi(this._tester);

  final WidgetTester _tester;
  final _transport = RecordingTransport();
  late final SuiteComposition _suite;

  Future<SuiteIntegrationTestingApi> givenTheSuiteIsOpen() async {
    givenTheSuiteIsConfigured();
    await whenStartingTheSuite();
    return this;
  }

  SuiteIntegrationTestingApi givenTheSuiteIsConfigured() {
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = const Size(900, 1000);
    addTearDown(_tester.view.resetPhysicalSize);
    addTearDown(_tester.view.resetDevicePixelRatio);
    _suite = SuiteComposition(
      network: NetworkComposition(
        storage: InMemorySecretStorage(),
        transport: _transport,
      ),
      progress: InMemoryProgressRepository(),
      scores: InMemoryScoreQueue(),
      audio: AudioManager(),
      levelAssets: FlutterLevelAssetLoader(
        bundle: FakeAssetBundle({_levelPath: _levelJson}),
        assetPathsByGame: const {
          'hexa-sort': [_levelPath],
        },
      ),
    );
    addTearDown(_suite.settings.dispose);
    return this;
  }

  Future<void> whenStartingTheSuite() async {
    await _tester.pumpWidget(
      MyApp(providers: _suite.providers, settings: _suite.settings),
    );
    await _tester.pumpAndSettle();
  }

  Future<SuiteIntegrationTestingApi> givenSettingsIsOpen() async {
    await givenTheSuiteIsOpen();
    await _tap('home-settings');
    return this;
  }

  Future<SuiteIntegrationTestingApi> givenRankingIsOpen() async {
    await givenTheSuiteIsOpen();
    _transport.replyWithJson(200, []); // No remote Sort levels.
    _transport.replyWithJson(200, []); // Lines ranking.
    await _tap('home-leaderboard');
    return this;
  }

  Future<void> whenOpeningTheFirstSortLevel() async {
    _transport.replyWithJson(200, []);
    await _tap('open-hexa-sort');
    await _tap('sort-level-sort-001');
  }

  Future<void> whenOpeningMerge() => _tap('open-hexa-merge');

  Future<void> whenChoosingSpanish() => _tap('settings-lang-es');

  Future<void> whenMutingAudio() => _tap('settings-mute-switch');

  Future<void> whenChoosingSortRanking() async {
    _transport.replyWithJson(200, []);
    await _tap('leaderboard-game-hexa-sort');
  }

  void thenSortIsPlayableFromTheBundledLevel() {
    expect(_transport.requests.single.uri.path, endsWith('/hexa-sort/levels'));
    expect(find.byKey(const Key('sort-goal')), findsOneWidget);
    expect(find.byKey(const Key('sort-slot-0')), findsOneWidget);
  }

  void thenMergeIsPlayable() {
    expect(find.byKey(const Key('merge-header')), findsOneWidget);
    expect(find.byKey(const Key('merge-score')), findsOneWidget);
  }

  void thenTheAppUsesSpanish() {
    final context = _tester.element(find.byType(SettingsScreen));
    expect(Localizations.localeOf(context).languageCode, 'es');
  }

  void thenMusicStartsWithTheSuite() =>
      expect(_suite.providers.audio.isMusicActive, isTrue);

  void thenGameAudioIsMuted() {
    expect(_suite.providers.isMuted, isTrue);
    expect(_suite.providers.audio.isMusicActive, isFalse);
  }

  void thenTheSortBoardUsesTheBundledLevel() {
    expect(
      find.byKey(const Key('leaderboard-game-hexa-lines')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('leaderboard-game-hexa-merge')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('leaderboard-level-sort-001')), findsOneWidget);
    final request = _transport.requests.last.uri;
    expect(request.path, endsWith('/hexa-sort/leaderboard'));
    expect(request.queryParameters['levelId'], 'sort-001');
  }

  Future<void> _tap(String key) async {
    final target = find.byKey(Key(key));
    await _tester.ensureVisible(target);
    await _tester.tap(target);
    await _tester.pumpAndSettle();
  }
}
