import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/counter_game_mother.dart';

/// What the player can observe of a game at one moment.
class _Snapshot {
  _Snapshot(InspectableUndoableGameEngine engine)
    : state = engine.state,
      board = engine.state.board,
      cursor = engine.state.random.cursor,
      score = engine.score,
      turns = engine.acceptedTurns,
      outcome = engine.outcome;

  final CounterState state;
  final HexBoard<int> board;
  final int cursor;
  final Score score;
  final int turns;
  final GameOutcome outcome;
}

/// Scenarios for undoing the last move, played with the fake counter variant.
class UndoableGameEngineTestApi {
  late CounterRules _rules;
  late InspectableUndoableGameEngine _engine;
  late _Snapshot _expected;
  late _Snapshot _afterFirstPlay;
  late PutValue _lastMove;
  final List<GameEvent> _published = [];
  TurnResult<CounterState>? _firstPlay;
  TurnResult<CounterState>? _result;
  bool? _undone;

  UndoableGameEngineTestApi givenAGameOnAnEmptyBoard() =>
      _start(CounterGameMother.emptyBoard());

  UndoableGameEngineTestApi givenAGameWithAnOccupiedCentre() =>
      _start(CounterGameMother.boardWithOccupiedCentre());

  /// One accepted turn; undo should bring back the game before it.
  Future<UndoableGameEngineTestApi> givenAGameThatHasPlayedOneTurn() async {
    givenAGameOnAnEmptyBoard();
    _expected = _Snapshot(_engine);
    await _play(CounterGameMother.putFiveOnAFreeCell());
    _firstPlay = _result;
    _afterFirstPlay = _Snapshot(_engine);
    _published.clear();
    return this;
  }

  /// Two accepted turns; undo should bring back the game after the first.
  Future<UndoableGameEngineTestApi> givenAGameThatHasPlayedTwoTurns() async {
    await givenAGameThatHasPlayedOneTurn();
    _expected = _Snapshot(_engine);
    await _playOnTheFirstFreeCell();
    _published.clear();
    return this;
  }

  /// Two accepted turns, the second one undone. Nothing should change from
  /// here.
  Future<UndoableGameEngineTestApi> givenTheLastOfTwoTurnsWasUndone() async {
    await givenAGameThatHasPlayedTwoTurns();
    await _undo();
    _expected = _Snapshot(_engine);
    _published.clear();
    return this;
  }

  /// The only accepted turn was undone.
  Future<UndoableGameEngineTestApi> givenTheOnlyTurnWasUndone() async {
    await givenAGameThatHasPlayedOneTurn();
    await _undo();
    _published.clear();
    return this;
  }

  /// One accepted turn, then the same move again, which the occupied cell
  /// rejects. Undo should still bring back the game before the accepted
  /// turn.
  Future<UndoableGameEngineTestApi> givenALaterMoveWasRejected() async {
    await givenAGameThatHasPlayedOneTurn();
    await _play(_lastMove);
    _published.clear();
    return this;
  }

  /// The last move filled the board and won the game. Nothing should change
  /// from here.
  Future<UndoableGameEngineTestApi> givenAGameWonOnItsLastMove() async {
    _start(CounterGameMother.boardOneCellFromFull());
    await _play(CounterGameMother.putSevenOnTheCentre());
    _expected = _Snapshot(_engine);
    _published.clear();
    return this;
  }

  /// The player has played and undone a move several times and has just
  /// played once more; undo should bring back the empty board.
  Future<UndoableGameEngineTestApi>
  givenMoreUndosThanMergeAllowsWithAFinalMove() async {
    givenAGameOnAnEmptyBoard();
    for (var i = 1; i < CounterGameMother.undosBeyondTheMergeLimit(); i++) {
      await _play(CounterGameMother.putFiveOnAFreeCell());
      await _undo();
    }
    _expected = _Snapshot(_engine);
    await _play(CounterGameMother.putFiveOnAFreeCell());
    _published.clear();
    return this;
  }

  Future<UndoableGameEngineTestApi> whenThePlayerUndoes() => _undo();

  Future<UndoableGameEngineTestApi> whenThePlayerPutsAValueOnAFreeCell() =>
      _play(CounterGameMother.putFiveOnAFreeCell());

  Future<UndoableGameEngineTestApi>
  whenThePlayerPutsAValueOnTheOccupiedCentre() =>
      _play(CounterGameMother.putFiveOnTheCentre());

  Future<UndoableGameEngineTestApi> whenThePlayerPlaysAnotherTurn() =>
      _playOnTheFirstFreeCell();

  /// Plays again the move that was undone.
  Future<UndoableGameEngineTestApi> whenThePlayerPlaysTheUndoneMoveAgain() =>
      _play(_lastMove);

  UndoableGameEngineTestApi thenTheUndoSucceeds() {
    expect(_undone, isTrue);
    return this;
  }

  UndoableGameEngineTestApi thenTheUndoIsRefused() {
    expect(_undone, isFalse);
    return this;
  }

  /// Board, score, generator position, turn count and outcome are those of
  /// the game before the undone move.
  UndoableGameEngineTestApi thenTheGameIsAsBeforeTheUndoneMove() =>
      _expectTheExpectedSnapshot();

  /// Board, score, generator position, turn count and outcome did not change.
  UndoableGameEngineTestApi thenTheGameIsUnchanged() =>
      _expectTheExpectedSnapshot();

  UndoableGameEngineTestApi thenUndoIsOffered() {
    expect(_engine.canUndo, isTrue);
    return this;
  }

  UndoableGameEngineTestApi thenUndoIsNotOffered() {
    expect(_engine.canUndo, isFalse);
    return this;
  }

  UndoableGameEngineTestApi thenNothingIsPublished() {
    expect(_published, isEmpty);
    return this;
  }

  UndoableGameEngineTestApi thenTheMoveWasValidatedAndAppliedOnce() {
    expect(_rules.steps.where((step) => step == 'isValid'), hasLength(1));
    expect(_rules.steps.where((step) => step == 'apply'), hasLength(1));
    return this;
  }

  /// The replayed move spawns the tile of the first play on the same cell
  /// and leaves the game exactly as the first play did.
  UndoableGameEngineTestApi thenTheSameTileSpawnsOnTheSameCell() {
    final original = _firstPlay!.events.whereType<TileSpawned>().single;
    final replayed = _result!.events.whereType<TileSpawned>().single;
    expect(replayed.cell, original.cell);
    expect(replayed.value, original.value);
    expect(_engine.state.board, _afterFirstPlay.board);
    expect(_engine.state.random.cursor, _afterFirstPlay.cursor);
    expect(_engine.score, _afterFirstPlay.score);
    expect(_engine.acceptedTurns, _afterFirstPlay.turns);
    return this;
  }

  UndoableGameEngineTestApi thenEveryPublishedEventCarriesTurn(int turn) {
    expect(_published, isNotEmpty);
    expect(_published.map((event) => event.turn), everyElement(turn));
    return this;
  }

  UndoableGameEngineTestApi _expectTheExpectedSnapshot() {
    expect(_engine.state, same(_expected.state));
    expect(_engine.state.board, _expected.board);
    expect(_engine.state.random.cursor, _expected.cursor);
    expect(_engine.score, _expected.score);
    expect(_engine.acceptedTurns, _expected.turns);
    expect(_engine.outcome, _expected.outcome);
    return this;
  }

  UndoableGameEngineTestApi _start(CounterState initial) {
    _rules = CounterRules();
    _engine = InspectableUndoableGameEngine(
      rules: _rules,
      scoring: PlacedValueScoring(),
      initialState: initial,
      initialScore: CounterGameMother.startingScore(),
    );
    _engine.events.listen(_published.add);
    return this;
  }

  Future<UndoableGameEngineTestApi> _playOnTheFirstFreeCell() {
    final board = _engine.state.board;
    final free = board.shape.cells.firstWhere(board.isFree);
    return _play(CounterGameMother.putFiveOn(free));
  }

  Future<UndoableGameEngineTestApi> _play(PutValue move) async {
    _lastMove = move;
    _rules.steps.clear();
    _result = _engine.play(move);
    await pumpEventQueue();
    return this;
  }

  Future<UndoableGameEngineTestApi> _undo() async {
    _undone = _engine.undo();
    await pumpEventQueue();
    return this;
  }
}
