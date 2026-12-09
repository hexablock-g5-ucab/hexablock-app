import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/features/levels/sort_levels_screen.dart';
import 'package:hexablock/features/levels/sort_levels_view_model.dart';
import 'package:hexablock/features/sort/hexa_sort_module.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:hexablock/platform/flutter_level_asset_loader.dart';
import 'package:material_ui/material_ui.dart';

import '../mothers/sort_levels_mother.dart';

/// Testing API for [FlutterLevelAssetLoader] + [AssetLevelSource] integration.
final class FlutterLevelAssetLoaderTestingApi {
  late FlutterLevelAssetLoader _loader;
  List<String>? _jsonStrings;
  Result<List<GameSetup>, AppFailure>? _sourceResult;

  FlutterLevelAssetLoaderTestingApi givenDefaultLoader() {
    _loader = const FlutterLevelAssetLoader();
    return this;
  }

  FlutterLevelAssetLoaderTestingApi givenLoaderWithFakeBundle(
    Map<String, String> entries,
  ) {
    _loader = FlutterLevelAssetLoader(bundle: FakeAssetBundle(entries));
    return this;
  }

  Future<FlutterLevelAssetLoaderTestingApi> whenLoadingJsonStrings(
    GameId game,
  ) async {
    _jsonStrings = await _loader.loadLevelJsonStrings(game);
    return this;
  }

  Future<FlutterLevelAssetLoaderTestingApi> whenLoadingThroughAssetSource(
    GameId game,
  ) async {
    final catalog = GameCatalog()
      ..register(
        HexaSortModule(
          clockFactory: StopwatchClock.new,
          levelParser: const SortLevelParser(),
        ),
      );
    final source = AssetLevelSource(catalog: catalog, loader: _loader);
    _sourceResult = await source.levels(game);
    return this;
  }

  FlutterLevelAssetLoaderTestingApi thenJsonStringsEqual(
    List<String> expected,
  ) {
    expect(_jsonStrings, orderedEquals(expected));
    return this;
  }

  FlutterLevelAssetLoaderTestingApi thenLoadedSetupsHaveIds(
    List<String> expectedIds,
  ) {
    expect(_sourceResult, isA<Success<List<GameSetup>, AppFailure>>());
    final setups =
        (_sourceResult as Success<List<GameSetup>, AppFailure>).value;
    expect(
      setups.map((s) => (s.levelId as Some<LevelId>).value.value).toList(),
      orderedEquals(expectedIds),
    );
    return this;
  }
}

/// The real UC-004 Flow C read over the [store] fake, with Sort registered,
/// so the levels screen shows what the store holds.
UseCase<GameId, IProgressModel> _loadProgressFrom(IProgressRepository store) =>
    LoadProgressUseCase(
      repo: store,
      catalog: GameCatalog()
        ..register(
          const HexaSortModule(
            clockFactory: StopwatchClock.new,
            levelParser: SortLevelParser(),
          ),
        ),
    );

/// Testing API for [SortLevelsViewModel].
final class SortLevelsViewModelTestingApi {
  late FakeProgressRepository _progressRepo;
  late FakeLoadLevelsUseCase _loadLevels;
  late SortLevelsViewModel _vm;
  GameSetup? _nextSetup;

  SortLevelsViewModelTestingApi givenViewModel({
    Progress? storedProgress,
    AppFailure? progressFailure,
    List<Result<List<GameSetup>, AppFailure>>? responses,
  }) {
    _progressRepo = FakeProgressRepository(
      stored: storedProgress,
      loadFailure: progressFailure,
    );
    _loadLevels = FakeLoadLevelsUseCase(
      responses ??
          <Result<List<GameSetup>, AppFailure>>[
            Success<List<GameSetup>, AppFailure>(
              SortLevelsMother.sampleSetups(),
            ),
          ],
    );
    _vm = SortLevelsViewModel(
      loadLevels: _loadLevels,
      loadProgress: _loadProgressFrom(_progressRepo),
    );
    return this;
  }

  Future<SortLevelsViewModelTestingApi> whenLoading() async {
    await _vm.load();
    return this;
  }

  SortLevelsViewModelTestingApi whenQueryingNextLevel(LevelId current) {
    _nextSetup = _vm.nextLevelAfter(current);
    return this;
  }

  SortLevelsViewModelTestingApi thenLoadingFinishedWithoutError() {
    expect(_vm.isLoading, isFalse);
    expect(_vm.failure, isNull);
    return this;
  }

  SortLevelsViewModelTestingApi thenFailureIs(FailureKind expectedKind) {
    expect(_vm.isLoading, isFalse);
    expect(_vm.failure?.kind, expectedKind);
    expect(_vm.items, isEmpty);
    return this;
  }

  SortLevelsViewModelTestingApi thenCompletedCountIs(int expected) {
    expect(_vm.completedCount, expected);
    return this;
  }

  SortLevelsViewModelTestingApi thenItemStatesMatch(
    List<({String id, bool unlocked, bool completed})> expected,
  ) {
    expect(_vm.items.length, expected.length);
    for (var i = 0; i < expected.length; i++) {
      final actual = _vm.items[i];
      final target = expected[i];
      expect(actual.levelId.value, target.id);
      expect(actual.isUnlocked, target.unlocked);
      expect(actual.isCompleted, target.completed);
    }
    return this;
  }

  SortLevelsViewModelTestingApi thenNextLevelIdIs(String? expectedId) {
    if (expectedId == null) {
      expect(_nextSetup, isNull);
      return this;
    }
    expect(_nextSetup, isNotNull);
    expect((_nextSetup!.levelId as Some<LevelId>).value.value, expectedId);
    return this;
  }
}

/// Testing API driving [SortLevelsScreen] inside a localized [MaterialApp].
final class SortLevelsScreenTestingApi {
  SortLevelsScreenTestingApi(this.tester);

  final WidgetTester tester;
  late FakeProgressRepository _progressRepo;
  late FakeLoadLevelsUseCase _loadLevels;
  final List<String> launchedLevelIds = <String>[];

  Future<SortLevelsScreenTestingApi> givenLevelsScreenLoaded({
    List<String> completed = const <String>[],
    List<Result<List<GameSetup>, AppFailure>>? responses,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    _progressRepo = FakeProgressRepository(
      stored: SortLevelsMother.completedProgress(completed),
    );
    _loadLevels = FakeLoadLevelsUseCase(
      responses ??
          <Result<List<GameSetup>, AppFailure>>[
            Success<List<GameSetup>, AppFailure>(
              SortLevelsMother.sampleSetups(),
            ),
          ],
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: SortLevelsScreen(
          createViewModel: () => SortLevelsViewModel(
            loadLevels: _loadLevels,
            loadProgress: _loadProgressFrom(_progressRepo),
          ),
          buildGameScreen: (setup, onNextLevel) {
            final id = (setup.levelId as Some<LevelId>).value.value;
            launchedLevelIds.add(id);
            return Scaffold(
              appBar: AppBar(title: Text('Playing $id')),
              body: Column(
                children: [
                  Text('Playing $id', key: const Key('mock-game-title')),
                  if (onNextLevel != null)
                    FilledButton(
                      key: const Key('mock-next-level'),
                      onPressed: onNextLevel,
                      child: const Text('Next'),
                    ),
                  OutlinedButton(
                    key: const Key('mock-win-and-back'),
                    onPressed: () {
                      _progressRepo.setCompleted(<String>[...completed, id]);
                      Navigator.of(
                        tester.element(
                          find.byKey(const Key('mock-game-title')),
                        ),
                      ).pop();
                    },
                    child: const Text('Finish'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    return this;
  }

  Future<SortLevelsScreenTestingApi> givenOpenedUnlockedLevel(
    String levelId,
  ) async {
    await whenTappingLevel(levelId);
    return this;
  }

  Future<SortLevelsScreenTestingApi> whenTappingLevel(String levelId) async {
    final finder = find.byKey(ValueKey('sort-level-$levelId'));
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
    return this;
  }

  Future<SortLevelsScreenTestingApi> whenTappingNextLevelOnGameScreen() async {
    await tester.tap(find.byKey(const Key('mock-next-level')));
    await tester.pumpAndSettle();
    return this;
  }

  Future<SortLevelsScreenTestingApi> whenReturningWithCompletedLevel() async {
    await tester.tap(find.byKey(const Key('mock-win-and-back')));
    await tester.pumpAndSettle();
    return this;
  }

  Future<SortLevelsScreenTestingApi> whenTappingRetry() async {
    await tester.tap(find.byKey(const Key('sort-levels-retry')));
    await tester.pumpAndSettle();
    return this;
  }

  SortLevelsScreenTestingApi thenProgressTextIs(String expected) {
    expect(find.byKey(const Key('sort-levels-progress')), findsOneWidget);
    expect(find.text(expected), findsOneWidget);
    return this;
  }

  SortLevelsScreenTestingApi thenLevelDoneBadgeVisible(String levelId) {
    expect(find.byKey(ValueKey('sort-level-done-$levelId')), findsOneWidget);
    return this;
  }

  SortLevelsScreenTestingApi thenLevelLockedBadgeVisible(String levelId) {
    expect(find.byKey(ValueKey('sort-level-locked-$levelId')), findsOneWidget);
    return this;
  }

  SortLevelsScreenTestingApi thenLaunchedLevelIs(String levelId) {
    final title = tester.widget<Text>(find.byKey(const Key('mock-game-title')));
    expect(title.data, 'Playing $levelId');
    expect(launchedLevelIds.last, levelId);
    return this;
  }

  SortLevelsScreenTestingApi thenStayedOnLevelsScreen() {
    expect(find.byKey(const Key('sort-levels-progress')), findsOneWidget);
    expect(launchedLevelIds, isEmpty);
    return this;
  }

  SortLevelsScreenTestingApi thenErrorVisible() {
    expect(find.byKey(const Key('sort-levels-error')), findsOneWidget);
    expect(find.byKey(const Key('sort-levels-retry')), findsOneWidget);
    return this;
  }

  SortLevelsScreenTestingApi thenReloadedCountIs(int expected) {
    expect(_loadLevels.callCount, expected);
    return this;
  }
}
