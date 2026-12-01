import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/counter_game_mother.dart';

/// Scenarios for the turn template method of [AbstractGameRules], played
/// directly on the fake rules, without the engine.
class GameRulesTestApi {
  late PlainCounterRules _rules;
  late CounterState _before;
  late TurnResult<CounterState> _result;
  UnsupportedError? _refusedChange;

  GameRulesTestApi givenRulesWithEveryStepOnAnEmptyBoard() {
    _rules = CounterRules();
    _before = CounterGameMother.emptyBoard();
    return this;
  }

  GameRulesTestApi givenRulesWithEveryStepOnABoardWithAnOccupiedCentre() {
    _rules = CounterRules();
    _before = CounterGameMother.boardWithOccupiedCentre();
    return this;
  }

  GameRulesTestApi givenRulesWithoutAnAfterResolveStepOnAnEmptyBoard() {
    _rules = PlainCounterRules();
    _before = CounterGameMother.emptyBoard();
    return this;
  }

  GameRulesTestApi givenATurnPlayedOnAnEmptyBoard() {
    givenRulesWithEveryStepOnAnEmptyBoard();
    return whenAValueIsPutOnAFreeCell();
  }

  GameRulesTestApi whenAValueIsPutOnAFreeCell() {
    _result = _rules.playTurn(_before, CounterGameMother.putFiveOnAFreeCell());
    return this;
  }

  GameRulesTestApi whenAValueIsPutOnTheOccupiedCentre() {
    _result = _rules.playTurn(_before, CounterGameMother.putFiveOnTheCentre());
    return this;
  }

  GameRulesTestApi whenAnEventIsAddedToTheResult() {
    try {
      _result.events.add(TurnFinished());
    } on UnsupportedError catch (error) {
      _refusedChange = error;
    }
    return this;
  }

  GameRulesTestApi thenTheStepsRanInOrder(List<String> steps) {
    expect(_rules.steps, steps);
    return this;
  }

  GameRulesTestApi thenTheStateIsTheOneBeforeTheTurn() {
    expect(_result.state, same(_before));
    return this;
  }

  GameRulesTestApi thenTheOnlyEventIsARejection() {
    expect(_result.events, hasLength(1));
    final rejection = _result.events.single as MoveRejected;
    expect(rejection.reason, MoveRejected.invalidMoveReason);
    return this;
  }

  GameRulesTestApi thenTheEventsAre(List<Type> types) {
    expect([for (final event in _result.events) event.runtimeType], types);
    return this;
  }

  GameRulesTestApi thenTheBoardHoldsThePlacedAndSpawnedTiles() {
    final move = CounterGameMother.putFiveOnAFreeCell();
    final spawned = _result.events.whereType<TileSpawned>().single;
    expect(_result.state.board.cells, {
      move.cell: move.value,
      spawned.cell: spawned.value,
    });
    return this;
  }

  GameRulesTestApi thenTheChangeIsRefused() {
    expect(_refusedChange, isA<UnsupportedError>());
    expect(_result.events, hasLength(3));
    return this;
  }
}
