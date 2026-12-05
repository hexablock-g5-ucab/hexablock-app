import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';
import 'package:hexablock/presentation/game/game_view_model.dart';
import 'package:hexablock/presentation/game/hex_board_view.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';
import 'package:material_ui/material_ui.dart';

final class SuiteNavigationMother {
  const SuiteNavigationMother._();

  static const GameId sortId = GameId('hexa-sort');
  static const GameId mergeId = GameId('hexa-merge');

  static ISeedProvider fixedSeeds() => const _FixedSeeds(7);

  static RecordingSuiteLogger recordingLogger() => RecordingSuiteLogger();

  static LoginRequest sampleLoginRequest() => LoginRequest(
    email: EmailAddress('ana@example.com'),
    password: 'secret-password',
  );

  static Progress storedSortCompletedTwoLevels() => Progress(
    gameId: sortId,
    data: const <String, Object>{
      'completed': <String>['sort-001', 'sort-002'],
    },
  );

  static Progress storedMergeBestScore(int best) =>
      Progress(gameId: mergeId, data: <String, Object>{'bestScore': best});

  static List<GameSetup> twoSortLevels() => <GameSetup>[
    GameSetup(
      seed: 11,
      boardRadius: 1,
      levelId: const Some(LevelId('sort-001')),
    ),
    GameSetup(
      seed: 12,
      boardRadius: 1,
      levelId: const Some(LevelId('sort-002')),
    ),
  ];

  static StubSortUiModule sortUiModule() => const StubSortUiModule();

  static StubMergeSwipeUiModule mergeSwipeUiModule() =>
      const StubMergeSwipeUiModule();
}

final class RecordingSuiteLogger implements ILogger {
  final List<String> entries = <String>[];

  @override
  void info(String message) => entries.add(message);

  @override
  void error(String message, Type errorType, StackTrace stackTrace) =>
      entries.add('$message:$errorType');
}

final class _FixedSeeds implements ISeedProvider {
  const _FixedSeeds(this._seed);

  final int _seed;

  @override
  int newSeed() => _seed;
}

final class _InstantVictoryRules
    extends AbstractGameRules<TileColor, PlacePiece, LinesState> {
  _InstantVictoryRules(this._inner);

  final IGameRules<TileColor, PlacePiece, LinesState> _inner;

  @override
  bool isValid(LinesState state, PlacePiece move) =>
      _inner.isValid(state, move);

  @override
  LinesState apply(LinesState state, PlacePiece move, List<GameEvent> events) {
    final placed = _inner.playTurn(state, move);
    events.addAll(placed.events);
    return placed.state;
  }

  @override
  LinesState resolve(LinesState state, List<GameEvent> events) => state;

  @override
  GameOutcome evaluate(LinesState state) =>
      state.board.cells.isEmpty ? GameOutcome.ongoing : GameOutcome.victory;
}

/// Level-based Sort stub module using [LevelProgress] and shared [HexBoardView]
/// so `HomeScreen` and `GameScreen` `onNextLevel` can be exercised end-to-end
/// before Role B's full Sort engine lands.
final class StubSortUiModule
    with TypedGameUiScreenMixin<PlacePiece>
    implements GameModule, IGameUiModule<PlacePiece> {
  const StubSortUiModule();

  static final HexaLinesFactory _factory = HexaLinesFactory(
    catalog: <Piece<TileColor>>[
      Piece({const HexCoord(0, 0): TileColor.green}),
    ],
  );

  @override
  GameId get id => SuiteNavigationMother.sortId;

  @override
  String get name => 'Hexa Sort';

  @override
  ProgressKind get progressKind => ProgressKind.levels;

  @override
  int get defaultBoardRadius => 1;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  Key get scoreKey => const Key('sort-score');

  @override
  String title(BuildContext context) => 'Hexa Sort';

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<PlacePiece> vm) {
    final levelText = switch (vm.currentLevelId) {
      Some(value: final levelId) => levelId.value,
      None() => 'free',
    };
    return Text(levelText, key: const Key('sort-active-level'));
  }

  @override
  Widget buildBoard(GameViewModel<PlacePiece> vm) =>
      const HexaLinesModule().buildBoard(vm);

  @override
  IMoveInput<PlacePiece> createMoveInput() => LinesMoveInput();

  @override
  Widget? buildControls(BuildContext context, GameViewModel<PlacePiece> vm) =>
      const HexaLinesModule().buildControls(context, vm);

  @override
  Map<Type, String> get sounds => const <Type, String>{
    PiecePlaced: 'audio/sort_place.wav',
  };

  @override
  IProgressModel createProgressModel() => LevelProgress();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) {
    final engine = GameEngine<TileColor, PlacePiece, LinesState>(
      rules: _InstantVictoryRules(_factory.createRules(setup)),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
    );
    return GameSession<TileColor, PlacePiece, LinesState>(engine);
  }
}

final class _MergeGoalReached extends GoalReached {}

final class _SwipeMoveInput implements IMoveInput<HexDirection> {
  @override
  HexDirection? toMove(BoardGesture gesture, UiState ui) =>
      gesture.kind == GestureKind.swipe ? gesture.direction : null;

  @override
  void reset() {}
}

final class _SwipeState implements GameState<TileColor> {
  const _SwipeState({
    required this.board,
    required this.random,
    this.lastDirection,
  });

  @override
  final HexBoard<TileColor> board;

  @override
  final IRandom random;

  final HexDirection? lastDirection;
}

final class _SwipeMilestoneRules
    extends AbstractGameRules<TileColor, HexDirection, _SwipeState> {
  _SwipeMilestoneRules();

  @override
  bool isValid(_SwipeState state, HexDirection move) => true;

  @override
  _SwipeState apply(
    _SwipeState state,
    HexDirection move,
    List<GameEvent> events,
  ) {
    events.add(_MergeGoalReached());
    return _SwipeState(
      board: state.board.put(const HexCoord(0, 0), TileColor.yellow),
      random: state.random.copy(),
      lastDirection: move,
    );
  }

  @override
  _SwipeState resolve(_SwipeState state, List<GameEvent> events) => state;

  @override
  GameOutcome evaluate(_SwipeState state) => GameOutcome.ongoing;
}

final class _ConstantSwipeScoring implements IScoringPolicy<_SwipeState> {
  const _ConstantSwipeScoring();

  @override
  int pointsFor(
    _SwipeState before,
    _SwipeState after,
    List<GameEvent> events,
  ) => 2048;
}

/// Swipe-driven endless Merge stub module using shared [HexBoardView] and
/// emitting [GoalReached] while staying [GameOutcome.ongoing], matching Merge's
/// 2048 milestone contract on vertical/diagonal swipes inside `GameScreen`.
final class StubMergeSwipeUiModule
    with TypedGameUiScreenMixin<HexDirection>
    implements GameModule, IGameUiModule<HexDirection> {
  const StubMergeSwipeUiModule();

  @override
  GameId get id => SuiteNavigationMother.mergeId;

  @override
  String get name => 'Hexa Merge';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 2;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  Key get scoreKey => const Key('merge-score');

  @override
  String title(BuildContext context) => 'Hexa Merge';

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<HexDirection> vm) {
    final state = vm.gameState;
    final dirName = state is _SwipeState ? state.lastDirection?.name : null;
    return dirName == null
        ? null
        : Text(dirName, key: Key('merge-swipe-$dirName'));
  }

  @override
  Widget buildBoard(GameViewModel<HexDirection> vm) {
    final ended = vm.state.outcome == GameOutcome.defeat || vm.state.isVictory;
    final typedCells = [
      for (final cell in vm.board)
        CellVM<TileColor>(
          coord: cell.coord,
          content: switch (cell.content) {
            Some(value: final TileColor color) => Some<TileColor>(color),
            _ => const None<TileColor>(),
          },
        ),
    ];
    return HexBoardView<TileColor>(
      key: const Key('merge-board'),
      enableSwipes: true,
      cells: typedCells,
      renderer: const LinesCellRenderer(),
      onGesture: ended ? null : vm.onGesture,
    );
  }

  @override
  IMoveInput<HexDirection> createMoveInput() => _SwipeMoveInput();

  @override
  Widget? buildControls(BuildContext context, GameViewModel<HexDirection> vm) =>
      null;

  @override
  Map<Type, String> get sounds => const <Type, String>{
    _MergeGoalReached: 'audio/merge_2048.wav',
  };

  @override
  IProgressModel createProgressModel() => HighScoreProgress();

  @override
  GameSession<Object, dynamic, GameState<Object>> createSession(
    GameSetup setup,
  ) {
    final engine = UndoableGameEngine<TileColor, HexDirection, _SwipeState>(
      rules: _SwipeMilestoneRules(),
      scoring: const _ConstantSwipeScoring(),
      initialState: _SwipeState(
        board: HexBoard<TileColor>(HexagonShape(setup.boardRadius)),
        random: SeededRandom(setup.seed),
      ),
      historyCapacity: 1,
    );
    return GameSession<TileColor, HexDirection, _SwipeState>(engine);
  }
}
