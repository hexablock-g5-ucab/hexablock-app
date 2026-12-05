import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/composition/network_composition.dart';
import 'package:hexablock/main.dart';
import 'package:hexablock/presentation/screens/game_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/in_memory_secret_storage.dart';
import '../../fakes/recording_transport.dart';
import '../mothers/suite_navigation_mother.dart';
import 'game_view_model_testing_api.dart';

final class SuiteNavigationTestApi {
  final TestProgressRepository _progressRepo = TestProgressRepository();
  final TestScoreQueue _scoreQueue = TestScoreQueue();
  final _TestLevelSource _levelSource = _TestLevelSource();
  final RecordingTransport _transport = RecordingTransport();
  final RecordingSuiteLogger _logger = SuiteNavigationMother.recordingLogger();
  final List<GameModule> _extraModules = <GameModule>[];

  WidgetBuilder? _settingsScreenBuilder;
  WidgetBuilder? _authScreenBuilder;
  WidgetBuilder? _leaderboardScreenBuilder;
  LevelSelectScreenBuilder? _levelSelectBuilder;

  late AppProviders _providers;
  Result<List<GameSetup>, AppFailure>? _loadedLevels;

  SuiteNavigationTestApi givenThreeVariantsRegistered() {
    _extraModules
      ..add(SuiteNavigationMother.sortUiModule())
      ..add(SuiteNavigationMother.mergeSwipeUiModule());
    return this;
  }

  SuiteNavigationTestApi givenStoredProgressForSortAndMerge() {
    _progressRepo
      ..seed(SuiteNavigationMother.storedSortCompletedTwoLevels())
      ..seed(SuiteNavigationMother.storedMergeBestScore(4096));
    return this;
  }

  SuiteNavigationTestApi givenBundledSortLevels() {
    _levelSource.seed(
      SuiteNavigationMother.sortId,
      SuiteNavigationMother.twoSortLevels(),
    );
    return this;
  }

  SuiteNavigationTestApi givenFeatureRouteSlotsRegistered() {
    _settingsScreenBuilder = (_) =>
        const Scaffold(key: Key('stub-settings-screen'));
    _authScreenBuilder = (_) => const Scaffold(key: Key('stub-auth-screen'));
    _leaderboardScreenBuilder = (_) =>
        const Scaffold(key: Key('stub-leaderboard-screen'));
    return this;
  }

  SuiteNavigationTestApi givenSortLevelRouteWithNextLevelProgression() {
    final levels = SuiteNavigationMother.twoSortLevels();
    final sortModule = SuiteNavigationMother.sortUiModule();
    _levelSelectBuilder = (context, providers, gameId) => _TwoLevelHost(
      levels: levels,
      uiModule: sortModule,
      providers: providers,
    );
    return this;
  }

  SuiteNavigationTestApi givenScoreQueueUnavailable() {
    _scoreQueue.enqueueFailure = const AppFailure(FailureKind.unavailable);
    return this;
  }

  AppProviders _buildProviders() {
    _providers = AppProviders(
      seeds: SuiteNavigationMother.fixedSeeds(),
      logger: _logger,
      progressRepository: _progressRepo,
      scoreQueue: _scoreQueue,
      levelSource: _levelSource,
      network: NetworkComposition(
        storage: InMemorySecretStorage(),
        transport: _transport,
      ),
      extraModules: _extraModules,
      settingsScreenBuilder: _settingsScreenBuilder,
      authScreenBuilder: _authScreenBuilder,
      leaderboardScreenBuilder: _leaderboardScreenBuilder,
      levelSelectScreenBuilder: _levelSelectBuilder,
    );
    return _providers;
  }

  Future<SuiteNavigationTestApi> whenExecutingDecoratedSuiteUseCases() async {
    final providers = _buildProviders();
    providers.setMuted(true);
    _loadedLevels = await providers.loadLevelsUseCase.execute(
      SuiteNavigationMother.sortId,
    );
    return this;
  }

  Future<SuiteNavigationTestApi> whenRenderingHome(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(MyApp(providers: _buildProviders()));
    await tester.pumpAndSettle();
    return this;
  }

  Future<SuiteNavigationTestApi> whenOpeningMergeAndSwipingVerticallyOnBoard(
    WidgetTester tester,
  ) async {
    await whenRenderingHome(tester);
    final mergeCard = find.byKey(const Key('open-hexa-merge'));
    await tester.ensureVisible(mergeCard);
    await tester.tap(mergeCard);
    await tester.pumpAndSettle();

    final board = find.byKey(const Key('merge-board'));
    await tester.fling(board, const Offset(120, -260), 900);
    await tester.pumpAndSettle();
    return this;
  }

  Future<SuiteNavigationTestApi> whenContinuingMergeAfterMilestone(
    WidgetTester tester,
  ) async {
    final continueButton = find.byKey(const Key('victory-primary'));
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    return this;
  }

  Future<SuiteNavigationTestApi> whenOpeningSortWinningFirstLevelAndAdvancing(
    WidgetTester tester,
  ) async {
    await whenRenderingHome(tester);
    final sortCard = find.byKey(const Key('open-hexa-sort'));
    await tester.ensureVisible(sortCard);
    await tester.tap(sortCard);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('lines-slot-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('lines-cell-0-0')));
    await tester.pumpAndSettle();

    final nextLevelButton = find.byKey(const Key('victory-primary'));
    await tester.ensureVisible(nextLevelButton);
    await tester.tap(nextLevelButton);
    await tester.pumpAndSettle();
    return this;
  }

  Future<SuiteNavigationTestApi> whenOpeningHeaderAction(
    WidgetTester tester,
    Key actionKey,
  ) async {
    await tester.tap(find.byKey(actionKey));
    await tester.pumpAndSettle();
    return this;
  }

  SuiteNavigationTestApi thenDecoratedUseCasesSucceededAndLogged() {
    expect(_providers.isMuted, isTrue);
    expect(_loadedLevels, isA<Success<List<GameSetup>, AppFailure>>());
    expect(
      _logger.entries.any(
        (line) => line.startsWith('LoadLevelsUseCase succeeded in '),
      ),
      isTrue,
    );
    return this;
  }

  SuiteNavigationTestApi thenAllThreeCatalogCardsAndSummariesAreVisible() {
    expect(find.byKey(const Key('open-lines')), findsOneWidget);
    expect(find.byKey(const Key('open-hexa-sort')), findsOneWidget);
    expect(find.byKey(const Key('open-hexa-merge')), findsOneWidget);
    expect(find.byKey(const Key('progress-summary-hexa-sort')), findsOneWidget);
    expect(
      find.byKey(const Key('progress-summary-hexa-merge')),
      findsOneWidget,
    );
    return this;
  }

  SuiteNavigationTestApi
  thenMergeRecognizedNorthEastSwipeAndEnteredMilestone() {
    expect(find.byKey(const Key('merge-swipe-northEast')), findsOneWidget);
    expect(find.byKey(const Key('victory-panel')), findsOneWidget);
    return this;
  }

  SuiteNavigationTestApi thenMergeReturnedToActivePlayWithUndoAvailable() {
    expect(find.byKey(const Key('victory-panel')), findsNothing);
    expect(find.byKey(const Key('game-undo')), findsOneWidget);
    return this;
  }

  void thenSortRemainsOnFirstLevelWithSaveFeedback() {
    expect(find.byKey(const ValueKey('sort-level-0')), findsOneWidget);
    expect(find.byKey(const ValueKey('sort-level-1')), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  }

  SuiteNavigationTestApi thenSortAdvancedToSecondLevel() {
    final header = find.byKey(const Key('sort-active-level'));
    expect(header, findsOneWidget);
    final widget = header.evaluate().single.widget as Text;
    expect(widget.data, 'sort-002');
    return this;
  }

  void thenSortCardIsDisabled() {
    final card = find
        .byKey(const Key('open-hexa-sort'))
        .evaluate()
        .single
        .widget;
    expect((card as InkWell).onTap, isNull);
  }

  SuiteNavigationTestApi thenScreenIsVisible(Key screenKey) {
    expect(find.byKey(screenKey), findsOneWidget);
    return this;
  }
}

final class _TwoLevelHost extends StatefulWidget {
  const _TwoLevelHost({
    required this.levels,
    required this.uiModule,
    required this.providers,
  });

  final List<GameSetup> levels;
  final StubSortUiModule uiModule;
  final AppProviders providers;

  @override
  State<_TwoLevelHost> createState() => _TwoLevelHostState();
}

class _TwoLevelHostState extends State<_TwoLevelHost> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final current = widget.levels[_index];
    final hasNext = _index + 1 < widget.levels.length;
    return GameScreen<PlacePiece>(
      key: ValueKey('sort-level-$_index'),
      uiModule: widget.uiModule,
      setup: current,
      createViewModel: () => widget.providers.createViewModel(widget.uiModule),
      onNextLevel: hasNext ? () => setState(() => _index += 1) : null,
    );
  }
}

final class _TestLevelSource implements ILevelSource {
  final Map<GameId, List<GameSetup>> _levels = <GameId, List<GameSetup>>{};

  void seed(GameId gameId, List<GameSetup> setups) {
    _levels[gameId] = setups;
  }

  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async =>
      Success(
        List<GameSetup>.unmodifiable(_levels[game] ?? const <GameSetup>[]),
      );
}
