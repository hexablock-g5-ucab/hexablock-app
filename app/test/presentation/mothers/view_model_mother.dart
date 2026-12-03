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

  static BoardGesture centerTap() =>
      const BoardGesture(kind: GestureKind.tap, to: HexCoord(0, 0));

  static HexaLinesModule singleCellLinesModule() => HexaLinesModule(
    factory: HexaLinesFactory(
      catalog: [
        Piece({const HexCoord(0, 0): TileColor.red}),
      ],
    ),
  );

  static TestLinesUiModule undoableModule() =>
      const TestLinesUiModule(undoable: true, emitGoal: false);

  static TestLinesUiModule milestoneModule() =>
      const TestLinesUiModule(undoable: false, emitGoal: true);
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
