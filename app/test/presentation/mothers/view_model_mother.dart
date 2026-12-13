import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';
import 'package:hexablock/presentation/game/game_view_model.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';
import 'package:material_ui/material_ui.dart';

final class ViewModelMother {
  const ViewModelMother._();

  static ISeedProvider fixedSeeds() => const _FixedSeeds(42);

  static ILogger silentLogger() => DebugLogger((_) {});

  static RecordingLogger recordingLogger() => RecordingLogger();

  static FixedClock fixedClock([Duration initial = Duration.zero]) =>
      FixedClock(initial);

  static BoardGesture centerTap() =>
      const BoardGesture(kind: GestureKind.tap, to: HexCoord(0, 0));

  static BoardGesture tapAt(int q, int r) =>
      BoardGesture(kind: GestureKind.tap, to: HexCoord(q, r));

  static HexaLinesModule singleCellLinesModule() => HexaLinesModule(
    factory: HexaLinesFactory(
      catalog: [
        Piece({const HexCoord(0, 0): TileColor.red}),
      ],
    ),
  );

  /// Radius-1 board (7 cells) with 3-cell horizontal bars: placing one bar on
  /// row `r = -1` (2 cells -> invalid) vs `r = 0` (3 cells -> clears `r = 0`),
  /// or using 4-cell pieces that leave the match in defeat after one placement.
  static DefeatAfterOneTurnLinesModule defeatAfterOneTurnLinesModule() =>
      const DefeatAfterOneTurnLinesModule();

  static Progress storedLinesBestScore(int bestScore) => Progress(
    gameId: HexaLinesFactory.gameId,
    data: <String, Object>{'bestScore': bestScore},
  );

  static TestLinesUiModule undoableModule() =>
      const TestLinesUiModule(undoable: true, emitGoal: false);

  static TestLinesUiModule milestoneModule() =>
      const TestLinesUiModule(undoable: false, emitGoal: true);
}

final class RecordingLogger implements ILogger {
  final List<String> entries = <String>[];

  @override
  void info(String message) => entries.add(message);

  @override
  void error(String message, Type errorType, StackTrace stackTrace) =>
      entries.add('$message:$errorType');
}

final class FixedClock implements IClock {
  FixedClock(this._elapsed);

  Duration _elapsed;

  void advanceBy(Duration delta) {
    _elapsed += delta;
  }

  @override
  Duration elapsed() => _elapsed;
}

/// Radius-1 board (7 cells) with 4-cell parallelograms (`(0,0), (1,0), (0,1),
/// (-1,1)`). No axis reaches 3 cells, so placing one piece scores `4 *
/// scorePerCell` without clearing a line and leaves only 3 free cells, causing
/// immediate `GameOutcome.defeat`.
final class DefeatAfterOneTurnLinesModule
    implements GameModule, IGameUiModule<PlacePiece> {
  const DefeatAfterOneTurnLinesModule({this.scorePerCell = 10});

  final int scorePerCell;

  static final Piece<TileColor> _fourCellBlock = Piece({
    const HexCoord(0, 0): TileColor.red,
    const HexCoord(1, 0): TileColor.red,
    const HexCoord(0, 1): TileColor.red,
    const HexCoord(-1, 1): TileColor.red,
  });

  HexaLinesFactory get _factory =>
      HexaLinesFactory(catalog: <Piece<TileColor>>[_fourCellBlock]);

  @override
  GameId get id => HexaLinesFactory.gameId;

  @override
  String get name => 'Hexa Lines';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 1;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  Key get scoreKey => const Key('lines-score');

  @override
  String title(BuildContext context) => 'Hexa Lines';

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<PlacePiece> vm) =>
      null;

  @override
  Widget? buildPreview() => null;

  @override
  Widget buildBoard(GameViewModel<PlacePiece> vm) =>
      const HexaLinesModule().buildBoard(vm);

  @override
  IMoveInput<PlacePiece> createMoveInput() => LinesMoveInput();

  @override
  Widget? buildControls(BuildContext context, GameViewModel<PlacePiece> vm) =>
      const HexaLinesModule().buildControls(context, vm);

  @override
  Map<Type, String> get sounds => const HexaLinesModule().sounds;

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) {
    final engine = GameEngine<TileColor, PlacePiece, LinesState>(
      rules: _factory.createRules(setup),
      scoring: _FixedCellScoring(scorePerCell),
      initialState: _factory.createInitialState(setup),
    );
    return GameSession<TileColor, PlacePiece, LinesState>(engine);
  }
}

final class _FixedCellScoring implements IScoringPolicy<LinesState> {
  const _FixedCellScoring(this._perCell);

  final int _perCell;

  @override
  int pointsFor(LinesState before, LinesState after, List<GameEvent> events) =>
      events.whereType<PiecePlaced>().first.cells * _perCell;
}

final class _FixedSeeds implements ISeedProvider {
  const _FixedSeeds(this._seed);
  final int _seed;

  @override
  int newSeed() => _seed;
}

final class _MilestoneGoalReached extends GoalReached {}

final class _MilestoneRules
    extends AbstractGameRules<TileColor, PlacePiece, LinesState> {
  _MilestoneRules(this._inner);
  final IGameRules<TileColor, PlacePiece, LinesState> _inner;

  @override
  bool isValid(LinesState state, PlacePiece move) =>
      _inner.isValid(state, move);

  @override
  LinesState apply(LinesState state, PlacePiece move, List<GameEvent> events) {
    final placed = _inner.playTurn(state, move);
    events
      ..addAll(placed.events)
      ..add(_MilestoneGoalReached());
    return placed.state;
  }

  @override
  LinesState resolve(LinesState state, List<GameEvent> events) => state;

  @override
  GameOutcome evaluate(LinesState state) => _inner.evaluate(state);
}

final class TestLinesUiModule implements GameModule, IGameUiModule<PlacePiece> {
  const TestLinesUiModule({required this.undoable, required this.emitGoal});

  final bool undoable;
  final bool emitGoal;

  static final HexaLinesFactory _factory = HexaLinesFactory(
    catalog: [
      Piece({const HexCoord(0, 0): TileColor.blue}),
    ],
  );

  @override
  GameId get id => GameId(undoable ? 'test-undoable' : 'test-milestone');

  @override
  String get name => 'Test Variant';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 2;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  Key get scoreKey => const Key('test-score');

  @override
  String title(BuildContext context) => name;

  @override
  Widget? buildHeader(BuildContext context, GameViewModel<PlacePiece> vm) =>
      null;

  @override
  Widget? buildPreview() => null;

  @override
  Widget buildBoard(GameViewModel<PlacePiece> vm) => const SizedBox.shrink();

  @override
  IMoveInput<PlacePiece> createMoveInput() => LinesMoveInput();

  @override
  Widget? buildControls(BuildContext context, GameViewModel<PlacePiece> vm) =>
      null;

  @override
  Map<Type, String> get sounds => const <Type, String>{};

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) {
    final baseRules = _factory.createRules(setup);
    final rules = emitGoal ? _MilestoneRules(baseRules) : baseRules;
    final scoring = _factory.createScoring(setup);
    final initialState = _factory.createInitialState(setup);
    final engine = undoable
        ? UndoableGameEngine<TileColor, PlacePiece, LinesState>(
            rules: rules,
            scoring: scoring,
            initialState: initialState,
          )
        : GameEngine<TileColor, PlacePiece, LinesState>(
            rules: rules,
            scoring: scoring,
            initialState: initialState,
          );
    return GameSession<TileColor, PlacePiece, LinesState>(engine);
  }
}
