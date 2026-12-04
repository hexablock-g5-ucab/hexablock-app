import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/merge_mother.dart';

/// Fluent Testing API isolating Hexa Merge assertions and domain construction.
class MergeTestApi {
  UndoableGameEngine<MergeTile, Slide, MergeState>? _engine;
  MergeState? _state;
  TurnResult<MergeState>? _lastTurn;
  ArgumentError? _argumentError;
  double? _observedPFour;
  MergeTile? _mergedTile;
  final List<MergeTile> _drawnTiles = <MergeTile>[];
  int? _beforeCursor;
  int? _scoreBefore;
  HexBoard<MergeTile>? _boardBefore;
  HexBoard<MergeTile>? _afterFirstPlayBoard;
  int? _afterFirstPlayScore;

  MergeTestApi givenInitialState({
    int seed = MergeMother.fixedSeed,
    int boardRadius = MergeMother.defaultRadius,
    int target = MergeMother.defaultTarget,
  }) {
    _state = MergeState.initial(
      random: SeededRandom(seed),
      boardRadius: boardRadius,
      target: target,
    );
    _engine = UndoableGameEngine<MergeTile, Slide, MergeState>(
      rules: HexaMergeRules(),
      scoring: const MergeSumScoring(),
      initialState: _state!,
    );
    return this;
  }

  MergeTestApi givenEngineWithState(MergeState initialState) {
    _state = initialState;
    _engine = UndoableGameEngine<MergeTile, Slide, MergeState>(
      rules: HexaMergeRules(),
      scoring: const MergeSumScoring(),
      initialState: initialState,
    );
    return this;
  }

  MergeTestApi givenSlidePlayed(HexDirection direction) {
    whenSliding(direction);
    return this;
  }

  MergeTestApi givenSlidePlayedAndUndone(HexDirection direction) {
    whenSliding(direction);
    expect(_engine!.undo(), isTrue);
    return this;
  }

  MergeTestApi whenConstructingTile(int value) {
    try {
      MergeTile(value);
    } on ArgumentError catch (error) {
      _argumentError = error;
    }
    return this;
  }

  MergeTestApi whenMergingTiles(int left, int right) {
    try {
      _mergedTile = MergeTile(left).mergeWith(MergeTile(right));
    } on ArgumentError catch (error) {
      _argumentError = error;
    }
    return this;
  }

  MergeTestApi whenConstructingSpawner(double pFour) {
    try {
      TileSpawner(pFour: pFour);
    } on ArgumentError catch (error) {
      _argumentError = error;
    }
    return this;
  }

  MergeTestApi whenAdaptingSpawnerForMaxTile(int maxTile) {
    final adapted = TileSpawner().withMaxTile(maxTile) as TileSpawner;
    _observedPFour = adapted.pFour;
    return this;
  }

  MergeTestApi whenDrawingTilesFromSpawner({
    required double pFour,
    required int count,
    int seed = MergeMother.fixedSeed,
  }) {
    _drawnTiles.clear();
    final spawner = TileSpawner(pFour: pFour);
    final rng = SeededRandom(seed);
    for (var i = 0; i < count; i++) {
      _drawnTiles.add(spawner.next(rng));
    }
    return this;
  }

  MergeTestApi whenConstructingInvalidInitialState({
    int boardRadius = MergeMother.defaultRadius,
    int target = MergeMother.defaultTarget,
  }) {
    try {
      MergeState.initial(
        random: SeededRandom(MergeMother.fixedSeed),
        boardRadius: boardRadius,
        target: target,
      );
    } on ArgumentError catch (error) {
      _argumentError = error;
    }
    return this;
  }

  MergeTestApi whenSliding(HexDirection direction) {
    final engine = _engine!;
    _beforeCursor = engine.state.random.cursor;
    _scoreBefore = engine.score.value;
    _boardBefore = engine.state.board;
    _lastTurn = engine.play(Slide(direction));
    _afterFirstPlayBoard = engine.state.board;
    _afterFirstPlayScore = engine.score.value;
    return this;
  }

  MergeTestApi whenUndoing() {
    expect(_engine!.undo(), isTrue);
    return this;
  }

  MergeTestApi whenReplayingSlide(HexDirection direction) {
    _lastTurn = _engine!.play(Slide(direction));
    return this;
  }

  MergeTestApi thenArgumentWasRejected() {
    expect(_argumentError, isA<ArgumentError>());
    return this;
  }

  MergeTestApi thenMergedTileValueIs(int expected) {
    expect(_mergedTile, MergeTile(expected));
    return this;
  }

  MergeTestApi thenSpawnerProbabilityIs(double expected) {
    expect(_observedPFour, closeTo(expected, 1e-9));
    return this;
  }

  MergeTestApi thenAllDrawnTilesAreTwosOrFours() {
    expect(_drawnTiles, isNotEmpty);
    expect(_drawnTiles.every((t) => t.value == 2 || t.value == 4), isTrue);
    expect(_drawnTiles.any((t) => t.value == 4), isTrue);
    return this;
  }

  MergeTestApi thenDrawnTilesMatch(List<int> expectedValues) {
    expect(_drawnTiles.map((t) => t.value).toList(), expectedValues);
    return this;
  }

  MergeTestApi thenMatchesDrawFromSameSeed({
    required double pFour,
    required int count,
    int seed = MergeMother.fixedSeed,
  }) {
    final spawner = TileSpawner(pFour: pFour);
    final rng = SeededRandom(seed);
    final other = [for (var i = 0; i < count; i++) spawner.next(rng)];
    expect(_drawnTiles, other);
    return this;
  }

  MergeTestApi thenInitialStateHasTwoSeededTiles() {
    final state = _state!;
    expect(state.board.shape.cells, hasLength(19));
    expect(state.board.cells, hasLength(2));
    expect(
      state.board.cells.values.every((t) => t.value == 2 || t.value == 4),
      isTrue,
    );
    expect(state.target, MergeMother.defaultTarget);
    expect(state.targetReached, isFalse);
    return this;
  }

  MergeTestApi thenMatchesInitialStateFromSameSeed(int seed) {
    final other = MergeState.initial(random: SeededRandom(seed));
    expect(_state!.board, other.board);
    expect(_state!.random.cursor, other.random.cursor);
    return this;
  }

  MergeTestApi thenScoreEquals(int expected) {
    expect(_engine!.score.value, expected);
    return this;
  }

  MergeTestApi thenTurnAddedOneSpawnedTile({required int expectedBeforeSpawn}) {
    final state = _engine!.state;
    expect(state.board.cells.length, expectedBeforeSpawn + 1);
    return this;
  }

  MergeTestApi thenCellsContain(Map<HexCoord, int> expected) {
    final board = _engine!.state.board;
    for (final entry in expected.entries) {
      expect(board[entry.key], MergeTile(entry.value));
    }
    return this;
  }

  MergeTestApi thenTilesMergedEmitted(int expectedValue) {
    final merged = _lastTurn!.events.whereType<TilesMerged>().toList();
    expect(merged, hasLength(1));
    expect(merged.single.value, expectedValue);
    return this;
  }

  MergeTestApi thenMoveWasRejectedWithoutSideEffects() {
    final engine = _engine!;
    expect(_lastTurn!.events, hasLength(1));
    expect(_lastTurn!.events.single, isA<MoveRejected>());
    expect(engine.state.board, _boardBefore);
    expect(engine.score.value, _scoreBefore);
    expect(engine.state.random.cursor, _beforeCursor);
    expect(engine.canUndo, isFalse);
    return this;
  }

  MergeTestApi thenTargetReachedEmittedOnceAndGameRemainsOngoing() {
    final goalEvents = _lastTurn!.events.whereType<TargetReached>().toList();
    expect(goalEvents, hasLength(1));
    expect(goalEvents.single, isA<GoalReached>());
    expect(goalEvents.single.value, _engine!.state.target);
    expect(_engine!.state.targetReached, isTrue);
    expect(_engine!.outcome, GameOutcome.ongoing);
    return this;
  }

  MergeTestApi thenTargetReachedWasNotReEmitted() {
    expect(_lastTurn!.events.whereType<TargetReached>(), isEmpty);
    expect(_engine!.state.targetReached, isTrue);
    expect(_engine!.outcome, GameOutcome.ongoing);
    return this;
  }

  MergeTestApi thenOutcomeIsDefeat() {
    expect(_engine!.outcome, GameOutcome.defeat);
    return this;
  }

  MergeTestApi thenOutcomeIsOngoing() {
    expect(_engine!.outcome, GameOutcome.ongoing);
    return this;
  }

  MergeTestApi thenReplayedTurnMatchesFirstTurnIdentically() {
    expect(_engine!.state.board, _afterFirstPlayBoard);
    expect(_engine!.score.value, _afterFirstPlayScore);
    return this;
  }

  MergeTestApi thenRestoredPreTurnRandomCursor() {
    expect(_engine!.state.random.cursor, _beforeCursor);
    return this;
  }
}
