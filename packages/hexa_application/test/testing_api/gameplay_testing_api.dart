import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/gameplay_mother.dart';

/// Testing API shielding gameplay use-case tests from constructor details.
final class GameplayTestApi {
  final GameCatalog _catalog = GameCatalog();
  final _RecordingLogger _logger = _RecordingLogger();
  final _FixedSeedProvider _seeds = const _FixedSeedProvider(
    GameplayMother.fixedSeed,
  );

  GameSession<Object, dynamic, GameState<Object>>? _session;
  Result<GameSession<Object, dynamic, GameState<Object>>, AppFailure>?
  _startOutcome;
  Result<MoveResult, AppFailure>? _moveOutcome;

  GameplayTestApi givenRegisteredLinesModule({
    List<Piece<TileColor>>? catalog,
  }) {
    _catalog.register(
      _LinesApplicationModule(
        HexaLinesFactory(
          catalog: catalog ?? GameplayMother.singleCellCatalog(),
        ),
      ),
    );
    return this;
  }

  GameplayTestApi givenRegisteredUndoableModule() {
    _catalog.register(
      _UndoableLinesModule(
        HexaLinesFactory(catalog: GameplayMother.singleCellCatalog()),
      ),
    );
    return this;
  }

  Future<GameplayTestApi> givenStartedLinesSession({
    List<Piece<TileColor>>? catalog,
  }) async {
    givenRegisteredLinesModule(catalog: catalog);
    return whenStartingGame(GameplayMother.startLines());
  }

  Future<GameplayTestApi> givenStartedUndoableSession() async {
    givenRegisteredUndoableModule();
    return whenStartingGame(GameplayMother.startUndoableVariant());
  }

  GameplayTestApi givenSessionIsPaused() {
    _session!.pause();
    return this;
  }

  GameplayTestApi givenSessionIsResumed() {
    _session!.resume();
    return this;
  }

  Future<GameplayTestApi> whenStartingGame(StartGameRequest request) async {
    final useCase = LoggingUseCase(
      'StartGameUseCase',
      StartGameUseCase(catalog: _catalog, seeds: _seeds),
      _logger,
    );
    _startOutcome = await useCase.execute(request);
    if (_startOutcome case Success(value: final started)) {
      _session = started;
    }
    return this;
  }

  Future<GameplayTestApi> whenApplyingMove(
    PlacePiece move, {
    bool finishResolving = true,
  }) async {
    final useCase = LoggingUseCase(
      'ApplyMoveUseCase',
      const ApplyMoveUseCase<PlacePiece>(),
      _logger,
    );
    _moveOutcome = await useCase.execute(
      MoveRequest<PlacePiece>(session: _session!, move: move),
    );
    if (finishResolving && _moveOutcome is Success<MoveResult, AppFailure>) {
      _session!.finishResolving();
    }
    return this;
  }

  Future<GameplayTestApi> whenUndoingLastMove() async {
    final useCase = LoggingUseCase(
      'UndoMoveUseCase',
      const UndoMoveUseCase(),
      _logger,
    );
    _moveOutcome = await useCase.execute(_session!);
    return this;
  }

  Future<GameplayTestApi> whenRedoingLastMove() async {
    final useCase = LoggingUseCase(
      'RedoMoveUseCase',
      const RedoMoveUseCase(),
      _logger,
    );
    _moveOutcome = await useCase.execute(_session!);
    return this;
  }

  GameplayTestApi thenSessionIsPlayingOnSixtyOneCells() {
    expect(_startOutcome, isA<Success<Object, AppFailure>>());
    expect(
      _session!.state,
      isA<PlayingState<Object, dynamic, GameState<Object>>>(),
    );
    expect(_session!.engine.state.board.shape.cells, hasLength(61));
    return this;
  }

  GameplayTestApi thenStartFailedWith(FailureKind expected) {
    expect(
      _startOutcome,
      isA<Failure<Object, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  GameplayTestApi thenMoveSucceededWithScore(int expectedPoints) {
    expect(
      _moveOutcome,
      isA<Success<MoveResult, AppFailure>>().having(
        (s) => s.value.score.value,
        'score',
        expectedPoints,
      ),
    );
    return this;
  }

  GameplayTestApi thenSessionIsResolving() {
    expect(
      _session!.state,
      isA<ResolvingState<Object, dynamic, GameState<Object>>>(),
    );
    return this;
  }

  GameplayTestApi thenSessionIsPlaying() {
    expect(
      _session!.state,
      isA<PlayingState<Object, dynamic, GameState<Object>>>(),
    );
    return this;
  }

  GameplayTestApi thenMoveFailedWith(FailureKind expected) {
    expect(
      _moveOutcome,
      isA<Failure<MoveResult, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  GameplayTestApi thenBoardCellCountIs(int expectedOccupied) {
    expect(_session!.engine.state.board.cells, hasLength(expectedOccupied));
    return this;
  }

  GameplayTestApi thenAspectLoggedSuccessFor(String operationName) {
    expect(
      _logger.entries.any(
        (line) => line.startsWith('$operationName succeeded in '),
      ),
      isTrue,
    );
    return this;
  }

  GameplayTestApi thenAspectLoggedFailureFor(String operationName) {
    expect(
      _logger.entries.any(
        (line) => line.startsWith('$operationName failed in '),
      ),
      isTrue,
    );
    return this;
  }
}

final class _FixedSeedProvider implements ISeedProvider {
  const _FixedSeedProvider(this._seed);
  final int _seed;

  @override
  int newSeed() => _seed;
}

final class _RecordingLogger implements ILogger {
  final List<String> entries = <String>[];

  @override
  void info(String message) => entries.add(message);

  @override
  void error(String message, Type errorType, StackTrace stackTrace) =>
      entries.add('$message:$errorType');
}

final class _LinesApplicationModule implements GameModule {
  const _LinesApplicationModule(this._factory);
  final HexaLinesFactory _factory;

  @override
  GameId get id => _factory.id;

  @override
  String get name => 'Hexa Lines';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 4;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) => GameSession<TileColor, PlacePiece, LinesState>(
    GameEngine<TileColor, PlacePiece, LinesState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
    ),
  );
}

final class _UndoableLinesModule implements GameModule {
  const _UndoableLinesModule(this._factory);
  final HexaLinesFactory _factory;

  @override
  GameId get id => GameplayMother.mergeLikeId;

  @override
  String get name => 'Undoable Test Variant';

  @override
  ProgressKind get progressKind => ProgressKind.highScore;

  @override
  int get defaultBoardRadius => 4;

  @override
  Optional<ILevelParser> get levelParser => const None();

  @override
  IProgressModel createProgressModel() => _factory.createProgressModel();

  @override
  GameSession<TileColor, PlacePiece, LinesState> createSession(
    GameSetup setup,
  ) => GameSession<TileColor, PlacePiece, LinesState>(
    UndoableGameEngine<TileColor, PlacePiece, LinesState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: _factory.createInitialState(setup),
    ),
  );
}
