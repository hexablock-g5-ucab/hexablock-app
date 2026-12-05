import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/merge_mother.dart';

/// Deterministic DSL for testing [HexaMergeFactory] and [MergeUndoEngine].
final class MergeSetupTestApi {
  final HexaMergeFactory _factory = const HexaMergeFactory();

  late GameSetup _setup;
  late MergeState _initialState;
  late MergeState _secondInitialState;
  late MergeUndoEngine _engine;
  late BoardShape _shape;
  late IPieceSource<MergeTile> _pieceSource;
  late IGameRules<MergeTile, Slide, MergeState> _rules;
  late IScoringPolicy<MergeState> _scoring;
  late IProgressModel _progressModel;

  late MergeState _snapshotBoardBeforeFifth;
  late Score _snapshotScoreBeforeFifth;
  late MergeState _replayedState;
  late Score _replayedScore;
  late bool _lastUndoResult;

  Object? _capturedError;

  MergeSetupTestApi givenStandardSetup({
    int seed = MergeMother.fixedSeed,
    int boardRadius = MergeMother.defaultRadius,
    Map<String, Object> spec = const <String, Object>{},
  }) {
    _setup = GameSetup(seed: seed, boardRadius: boardRadius, spec: spec);
    return this;
  }

  MergeSetupTestApi givenEngineWith({
    MergeState? initialState,
    int maxUndos = MergeUndoEngine.defaultMaxUndos,
    int minMovesForUndo = MergeUndoEngine.defaultMinMovesForUndo,
  }) {
    final setup = GameSetup(
      seed: MergeMother.fixedSeed,
      boardRadius: MergeMother.defaultRadius,
    );
    _engine = MergeUndoEngine(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: initialState ?? _factory.createInitialState(setup),
      maxUndos: maxUndos,
      minMovesForUndo: minMovesForUndo,
    );
    return this;
  }

  MergeSetupTestApi givenAcceptedMovesPlayed(int count) {
    const cycle = [
      HexDirection.east,
      HexDirection.west,
      HexDirection.northEast,
      HexDirection.southWest,
      HexDirection.northWest,
      HexDirection.southEast,
    ];
    for (var step = 0; step < count; step++) {
      final beforeTurn = _engine.acceptedMoves;
      if (step == 4) {
        _snapshotBoardBeforeFifth = _engine.state;
        _snapshotScoreBeforeFifth = _engine.score;
      }
      for (var offset = 0; offset < cycle.length; offset++) {
        final dir = cycle[(step + offset) % cycle.length];
        _engine.play(Slide(dir));
        if (_engine.acceptedMoves > beforeTurn) {
          if (step == 4) {
            _replayedState = _engine.state;
            _replayedScore = _engine.score;
          }
          break;
        }
      }
    }
    return this;
  }

  MergeSetupTestApi givenUndoneOnceAfterAcceptedMove() {
    _playOneAcceptedMove();
    _lastUndoResult = _engine.undo();
    return this;
  }

  MergeSetupTestApi givenUndoneAfterFiveMoves() {
    expect(_engine.undo(), isTrue);
    return this;
  }

  MergeSetupTestApi givenNoOpEastSlideAttempted() {
    _engine.play(const Slide(HexDirection.east));
    return this;
  }

  MergeSetupTestApi givenThreeUndosConsumedAndMovePlayed() {
    givenAcceptedMovesPlayed(5);
    expect(_engine.undo(), isTrue);
    _playOneAcceptedMove();
    expect(_engine.undo(), isTrue);
    _playOneAcceptedMove();
    expect(_engine.undo(), isTrue);
    _playOneAcceptedMove();
    return this;
  }

  MergeSetupTestApi whenInspectingFactoryComponents() {
    _shape = _factory.createBoardShape(_setup);
    _pieceSource = _factory.createPieceSource(_setup);
    _rules = _factory.createRules(_setup);
    _scoring = _factory.createScoring(_setup);
    _progressModel = _factory.createProgressModel();
    return this;
  }

  MergeSetupTestApi whenCreatingInitialStateTwice() {
    _initialState = _factory.createInitialState(_setup);
    _secondInitialState = _factory.createInitialState(_setup);
    return this;
  }

  MergeSetupTestApi whenAttemptingShapeWithRadius(int radius) {
    _capturedError = null;
    try {
      _factory.createBoardShape(
        GameSetup(seed: MergeMother.fixedSeed, boardRadius: radius),
      );
    } catch (error) {
      _capturedError = error;
    }
    return this;
  }

  MergeSetupTestApi whenAttemptingInitialStateWithTarget(Object rawTarget) {
    _capturedError = null;
    try {
      _factory.createInitialState(
        GameSetup(
          seed: MergeMother.fixedSeed,
          boardRadius: MergeMother.defaultRadius,
          spec: {'target': rawTarget},
        ),
      );
    } catch (error) {
      _capturedError = error;
    }
    return this;
  }

  MergeSetupTestApi whenAttemptingEngineConstruction({
    int maxUndos = MergeUndoEngine.defaultMaxUndos,
    int minMovesForUndo = MergeUndoEngine.defaultMinMovesForUndo,
  }) {
    _capturedError = null;
    try {
      givenEngineWith(maxUndos: maxUndos, minMovesForUndo: minMovesForUndo);
    } catch (error) {
      _capturedError = error;
    }
    return this;
  }

  MergeSetupTestApi whenAttemptingUndo() {
    _lastUndoResult = _engine.undo();
    return this;
  }

  MergeSetupTestApi whenPlayingOneAcceptedMove() {
    _playOneAcceptedMove();
    return this;
  }

  MergeSetupTestApi whenReplayingSameFifthMoveAfterUndo() {
    const cycle = [
      HexDirection.east,
      HexDirection.west,
      HexDirection.northEast,
      HexDirection.southWest,
      HexDirection.northWest,
      HexDirection.southEast,
    ];
    HexDirection? fifthDirection;
    final probe = MergeUndoEngine(
      rules: _factory.createRules(
        GameSetup(
          seed: MergeMother.fixedSeed,
          boardRadius: MergeMother.defaultRadius,
        ),
      ),
      scoring: const MergeSumScoring(),
      initialState: MergeState(
        board: _snapshotBoardBeforeFifth.board,
        random: _snapshotBoardBeforeFifth.random.copy(),
        target: _snapshotBoardBeforeFifth.target,
        targetReached: _snapshotBoardBeforeFifth.targetReached,
      ),
      initialScore: _snapshotScoreBeforeFifth,
      minMovesForUndo: 0,
    );
    for (var offset = 0; offset < cycle.length; offset++) {
      final dir = cycle[(4 + offset) % cycle.length];
      probe.play(Slide(dir));
      if (probe.acceptedMoves > 0) {
        fifthDirection = dir;
        break;
      }
    }
    _engine.play(Slide(fifthDirection!));
    return this;
  }

  void thenFactoryProducesCompleteFamily() {
    expect(_factory.id, const GameId('hexa-merge'));
    expect(_shape.cells, hasLength(19));
    expect(_pieceSource, isA<TileSpawner>());
    expect(_rules, isA<HexaMergeRules>());
    expect(_scoring, isA<MergeSumScoring>());
    expect(_progressModel, isA<HighScoreProgress>());
  }

  void thenInitialStatesMatchDeterministically({required int expectedTarget}) {
    expect(_initialState.board.cells, hasLength(2));
    expect(_initialState.board, _secondInitialState.board);
    expect(_initialState.target, expectedTarget);
  }

  void thenArgumentErrorWasThrown({String? expectedName}) {
    expect(_capturedError, isA<ArgumentError>());
    if (expectedName != null) {
      expect((_capturedError! as ArgumentError).name, expectedName);
    }
  }

  void thenUndoIsLocked({int expectedUsed = 0, int? expectedTurn}) {
    expect(_engine.canUndo, isFalse);
    expect(_lastUndoResult, isFalse);
    expect(_engine.undosUsed, expectedUsed);
    if (expectedTurn != null) {
      expect(_engine.acceptedMoves, expectedTurn);
    }
  }

  void thenUndoIsUnlocked({required int expectedRemaining}) {
    expect(_engine.canUndo, isTrue);
    expect(_engine.undosRemaining, expectedRemaining);
  }

  void thenFifthMoveWasRestored() {
    expect(_lastUndoResult, isTrue);
    expect(_engine.acceptedMoves, 4);
    expect(_engine.undosUsed, 1);
    expect(_engine.undosRemaining, 2);
    expect(_engine.state.board, _snapshotBoardBeforeFifth.board);
    expect(_engine.score, _snapshotScoreBeforeFifth);
  }

  void thenUndoRemainsLockedAtTurnFour() {
    expect(_lastUndoResult, isFalse);
    expect(_engine.acceptedMoves, 4);
    expect(_engine.undosUsed, 1);
    expect(_engine.canUndo, isFalse);
  }

  void thenReplayedMoveMatchesOriginalOutcome() {
    expect(_engine.acceptedMoves, 5);
    expect(_engine.state.board, _replayedState.board);
    expect(_engine.score, _replayedScore);
  }

  void thenUndoExhausted({required int expectedUsed}) {
    expect(_engine.undosUsed, expectedUsed);
    expect(_engine.undosRemaining, 0);
    expect(_engine.canUndo, isFalse);
    expect(_lastUndoResult, isFalse);
  }

  void thenUndoDisabledOnDefeat() {
    expect(_engine.outcome, GameOutcome.defeat);
    expect(_engine.canUndo, isFalse);
    expect(_lastUndoResult, isFalse);
  }

  void _playOneAcceptedMove() {
    const cycle = [
      HexDirection.east,
      HexDirection.west,
      HexDirection.northEast,
      HexDirection.southWest,
      HexDirection.northWest,
      HexDirection.southEast,
    ];
    final beforeTurn = _engine.acceptedMoves;
    for (final dir in cycle) {
      _engine.play(Slide(dir));
      if (_engine.acceptedMoves > beforeTurn) return;
    }
    fail('Expected at least one valid move on the board.');
  }
}
