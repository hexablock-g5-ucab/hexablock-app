import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/counter_game_mother.dart';

/// Scenarios for the generic engine, played with the fake counter variant.
class GameEngineTestApi {
  late IGameRules<int, PutValue, CounterState> _rules;
  late InspectableGameEngine _engine;
  late CounterState _stateBefore;
  late HexBoard<int> _boardBefore;
  late int _cursorBefore;
  late Score _scoreBefore;
  late int _turnsBefore;
  late PutValue _lastMove;
  final List<GameEvent> _published = [];
  List<GameEvent> _firstTurnEvents = const [];
  TurnResult<CounterState>? _result;
  TurnResult<CounterState>? _replayed;
  StateError? _failure;

  GameEngineTestApi givenAGameOnAnEmptyBoard() =>
      _start(CounterRules(), CounterGameMother.emptyBoard());

  GameEngineTestApi givenAGameWithAnOccupiedCentre() =>
      _start(CounterRules(), CounterGameMother.boardWithOccupiedCentre());

  GameEngineTestApi givenAGameOneCellFromVictory() =>
      _start(CounterRules(), CounterGameMother.boardOneCellFromFull());

  GameEngineTestApi givenALostGame() =>
      _start(CounterRules(), CounterGameMother.lostBoard());

  GameEngineTestApi givenAGameWhoseRulesDrawFromTheStateGenerator() =>
      _start(CarelessCounterRules(), CounterGameMother.emptyBoard());

  GameEngineTestApi
  givenAGameWhoseRulesRejectWithOtherEventsAndAChangedState() =>
      _start(LeakyRejectingRules(), CounterGameMother.emptyBoard());

  /// One accepted turn has been played; the snapshot is the state before it.
  Future<GameEngineTestApi> givenAGameThatHasPlayedOneTurn() async {
    givenAGameOnAnEmptyBoard();
    await whenThePlayerPutsAValueOnAFreeCell();
    _firstTurnEvents = List.of(_published);
    _published.clear();
    return this;
  }

  /// The game was won by filling the last cell.
  Future<GameEngineTestApi> givenAGameWonOnItsFirstTurn() async {
    givenAGameOneCellFromVictory();
    await whenThePlayerFillsTheLastCell();
    _published.clear();
    return this;
  }

  Future<GameEngineTestApi> whenThePlayerPutsAValueOnAFreeCell() =>
      _play(CounterGameMother.putFiveOnAFreeCell());

  Future<GameEngineTestApi> whenThePlayerPutsAValueOnTheOccupiedCentre() =>
      _play(CounterGameMother.putFiveOnTheCentre());

  Future<GameEngineTestApi> whenThePlayerPutsZeroOnAFreeCell() =>
      _play(CounterGameMother.putZeroOnAFreeCell());

  Future<GameEngineTestApi> whenThePlayerFillsTheLastCell() =>
      _play(CounterGameMother.putSevenOnTheCentre());

  /// Puts a value on the first cell still free after the earlier turns.
  Future<GameEngineTestApi> whenThePlayerPlaysAnotherTurn() {
    final board = _engine.state.board;
    final free = board.shape.cells.firstWhere(board.isFree);
    return _play(CounterGameMother.putFiveOn(free));
  }

  /// Repeats the last move, whose cell is now occupied.
  Future<GameEngineTestApi> whenThePlayerRepeatsTheSameMove() =>
      _play(_lastMove);

  /// Replays the last move in a new engine that starts from the snapshot
  /// taken before it.
  Future<GameEngineTestApi> whenTheSameMoveIsReplayedFromTheSnapshot() async {
    final replay = InspectableGameEngine(
      rules: CounterRules(),
      scoring: PlacedValueScoring(),
      initialState: _stateBefore,
      initialScore: _scoreBefore,
    );
    _replayed = replay.play(_lastMove);
    await replay.close();
    return this;
  }

  GameEngineTestApi whenTheTurnIsPlayedWithTheCarelessRules() {
    try {
      _engine.play(CounterGameMother.putFiveOnAFreeCell());
    } on StateError catch (error) {
      _failure = error;
    }
    return this;
  }

  GameEngineTestApi whenAPublishedEventIsNumberedAgain() {
    try {
      _firstTurnEvents.first.assignTurn(CounterGameMother.renumberedTurn());
    } on StateError catch (error) {
      _failure = error;
    }
    return this;
  }

  GameEngineTestApi whenTheEngineIsRestoredToTheSnapshot() {
    _engine.restoreTo(_stateBefore, _scoreBefore, _turnsBefore);
    return this;
  }

  GameEngineTestApi thenTheGameIsAsItWas() {
    expect(_engine.state, same(_stateBefore));
    expect(_engine.state.board, _boardBefore);
    expect(_engine.state.random.cursor, _cursorBefore);
    expect(_engine.score, _scoreBefore);
    expect(_engine.acceptedTurns, _turnsBefore);
    return this;
  }

  GameEngineTestApi thenTheResultHoldsTheStateBeforeTheMove() {
    expect(_result?.state, same(_stateBefore));
    return this;
  }

  GameEngineTestApi thenOnlyARejectionIsPublished(String reason) {
    expect(_published, hasLength(1));
    expect((_published.single as MoveRejected).reason, reason);
    expect(_result?.events, _published);
    return this;
  }

  GameEngineTestApi thenTheRejectionCarriesTheAttemptedTurn() {
    expect(_published.single.turn, _turnsBefore + 1);
    return this;
  }

  GameEngineTestApi thenTheMoveWasValidatedOnce() {
    final steps = (_rules as PlainCounterRules).steps;
    expect(steps.where((step) => step == 'isValid'), hasLength(1));
    return this;
  }

  GameEngineTestApi thenTheStateBeforeTheTurnIsUntouched() {
    expect(_engine.state, isNot(same(_stateBefore)));
    expect(_stateBefore.board, _boardBefore);
    expect(_stateBefore.random.cursor, _cursorBefore);
    return this;
  }

  GameEngineTestApi thenTheNewStateHasDrawnFromItsGenerator() {
    expect(_engine.state.random.cursor, greaterThan(_cursorBefore));
    return this;
  }

  GameEngineTestApi thenTheSameTileSpawnsOnTheSameCell() {
    final original = _firstTurnEvents.whereType<TileSpawned>().single;
    final replayed = _replayed!.events.whereType<TileSpawned>().single;
    expect(replayed.cell, original.cell);
    expect(replayed.value, original.value);
    expect(_replayed!.state.board, _engine.state.board);
    expect(_replayed!.state.random.cursor, _engine.state.random.cursor);
    return this;
  }

  GameEngineTestApi thenTheTurnFailsWithAStateError() {
    expect(_failure, isA<StateError>());
    return this;
  }

  GameEngineTestApi thenThePublishedEventsAre(List<Type> types) {
    expect([for (final event in _published) event.runtimeType], types);
    return this;
  }

  GameEngineTestApi thenTheScoreChangeCarriesTheNewTotal(Score total) {
    expect(_published.whereType<ScoreChanged>().single.score, total);
    return this;
  }

  GameEngineTestApi thenNoScoreChangeIsPublished() {
    expect(_published.whereType<ScoreChanged>(), isEmpty);
    return this;
  }

  GameEngineTestApi thenTheGameEndedOnceWith(GameOutcome outcome) {
    final ended = _published.whereType<GameEnded>();
    expect(ended, hasLength(1));
    expect(ended.single.outcome, outcome);
    expect(_published.last, same(ended.single));
    return this;
  }

  GameEngineTestApi thenEveryPublishedEventCarriesTurn(int turn) {
    expect(_published, isNotEmpty);
    expect(_published.map((event) => event.turn), everyElement(turn));
    return this;
  }

  GameEngineTestApi thenTheFirstTurnEventsStillCarryTurn(int turn) {
    expect(_firstTurnEvents, isNotEmpty);
    expect(_firstTurnEvents.map((event) => event.turn), everyElement(turn));
    return this;
  }

  GameEngineTestApi thenThePlayReturnsThePublishedEvents() {
    expect(_published, isNotEmpty);
    expect(_result?.events, orderedEquals(_published));
    expect(_result?.state, same(_engine.state));
    return this;
  }

  GameEngineTestApi thenTheTurnCountIs(int turns) {
    expect(_engine.acceptedTurns, turns);
    return this;
  }

  GameEngineTestApi thenTheScoreIs(Score score) {
    expect(_engine.score, score);
    return this;
  }

  GameEngineTestApi thenTheOutcomeIs(GameOutcome outcome) {
    expect(_engine.outcome, outcome);
    return this;
  }

  GameEngineTestApi thenTheGameIsBackAtTheSnapshot() {
    expect(_engine.state, same(_stateBefore));
    expect(_engine.score, _scoreBefore);
    expect(_engine.acceptedTurns, _turnsBefore);
    return this;
  }

  GameEngineTestApi _start(
    IGameRules<int, PutValue, CounterState> rules,
    CounterState initial,
  ) {
    _rules = rules;
    _engine = InspectableGameEngine(
      rules: rules,
      scoring: PlacedValueScoring(),
      initialState: initial,
      initialScore: CounterGameMother.startingScore(),
    );
    _engine.events.listen(_published.add);
    return this;
  }

  Future<GameEngineTestApi> _play(PutValue move) async {
    _lastMove = move;
    _stateBefore = _engine.state;
    _boardBefore = _engine.state.board;
    _cursorBefore = _engine.state.random.cursor;
    _scoreBefore = _engine.score;
    _turnsBefore = _engine.acceptedTurns;
    if (_rules case final PlainCounterRules rules) {
      rules.steps.clear();
    }
    _result = _engine.play(move);
    await pumpEventQueue();
    return this;
  }
}
