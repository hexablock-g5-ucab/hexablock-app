import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/merge_mother.dart';

/// Deterministic DSL for testing [HexaMergeFactory] and its wiring with
/// [UndoableGameEngine].
final class MergeSetupTestApi {
  final HexaMergeFactory _factory = const HexaMergeFactory();

  late GameSetup _setup;
  late MergeState _initialState;
  late MergeState _secondInitialState;
  late UndoableGameEngine<MergeTile, Slide, MergeState> _engine;
  late BoardShape _shape;
  late IPieceSource<MergeTile> _pieceSource;
  late IGameRules<MergeTile, Slide, MergeState> _rules;
  late IScoringPolicy<MergeState> _scoring;
  late IProgressModel _progressModel;

  late MergeState _snapshotBeforeUndo;
  late Score _snapshotScoreBeforeUndo;
  late MergeState _replayedState;
  late Score _replayedScore;
  late HexDirection _lastAcceptedDirection;
  late TurnResult<MergeState> _lastPlayResult;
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

  MergeSetupTestApi givenEngineWith({MergeState? initialState}) {
    final setup = GameSetup(
      seed: MergeMother.fixedSeed,
      boardRadius: MergeMother.defaultRadius,
    );
    _engine = UndoableGameEngine<MergeTile, Slide, MergeState>(
      rules: _factory.createRules(setup),
      scoring: _factory.createScoring(setup),
      initialState: initialState ?? _factory.createInitialState(setup),
      historyCapacity: 1,
    );
    return this;
  }

  MergeSetupTestApi givenAcceptedMovePlayed() {
    const cycle = [
      HexDirection.east,
      HexDirection.west,
      HexDirection.northEast,
      HexDirection.southWest,
      HexDirection.northWest,
      HexDirection.southEast,
    ];
    _snapshotBeforeUndo = _engine.state;
    _snapshotScoreBeforeUndo = _engine.score;
    for (final dir in cycle) {
      final result = _engine.play(Slide(dir));
      if (result.events.whereType<MoveRejected>().isEmpty) {
        _lastAcceptedDirection = dir;
        _replayedState = _engine.state;
        _replayedScore = _engine.score;
        return this;
      }
    }
    fail('Expected an accepted slide direction.');
  }

  MergeSetupTestApi givenUndoneLastMove() {
    _lastUndoResult = _engine.undo();
    expect(_lastUndoResult, isTrue);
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

  MergeSetupTestApi whenAttemptingUndo() {
    _lastUndoResult = _engine.undo();
    return this;
  }

  MergeSetupTestApi whenReplayingUndoneSlide() {
    _lastPlayResult = _engine.play(Slide(_lastAcceptedDirection));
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

  void thenMoveWasRestoredAndSecondUndoLocked() {
    expect(_lastUndoResult, isTrue);
    expect(_engine.state.board, _snapshotBeforeUndo.board);
    expect(_engine.score, _snapshotScoreBeforeUndo);
    expect(_engine.canUndo, isFalse);
    expect(_engine.undo(), isFalse);
  }

  void thenReplayedMoveMatchesOriginalOutcome() {
    expect(_lastPlayResult.events.whereType<MoveRejected>(), isEmpty);
    expect(_engine.canUndo, isTrue);
    expect(_engine.state.board, _replayedState.board);
    expect(_engine.score, _replayedScore);
  }

  void thenUndoDisabledOnDefeat() {
    expect(_engine.outcome, GameOutcome.defeat);
    expect(_engine.canUndo, isFalse);
    expect(_lastUndoResult, isFalse);
  }
}
