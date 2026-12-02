import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/move_history_mother.dart';

typedef _Entry = HistoryEntry<PutValue, CounterState>;

/// Scenarios for the history that keeps the moves that can be undone.
class MoveHistoryTestApi {
  late MoveHistory<PutValue, CounterState> _history;
  final List<_Entry> _pushed = [];
  final List<_Entry> _undone = [];
  Optional<_Entry>? _taken;
  ArgumentError? _rejection;

  MoveHistoryTestApi givenAHistoryOfOneMove() =>
      _create(MoveHistoryMother.capacityOfOne());

  MoveHistoryTestApi givenAHistoryOfTwoMoves() =>
      _create(MoveHistoryMother.capacityOfTwo());

  MoveHistoryTestApi givenTheFirstMoveWasRecorded() =>
      _push(MoveHistoryMother.firstMove());

  MoveHistoryTestApi givenTheSecondMoveWasRecorded() =>
      _push(MoveHistoryMother.secondMove());

  MoveHistoryTestApi givenTheThirdMoveWasRecorded() =>
      _push(MoveHistoryMother.thirdMove());

  MoveHistoryTestApi givenTheLastMoveWasUndone() {
    _history.takeUndo();
    return this;
  }

  MoveHistoryTestApi whenTheLastMoveIsUndone() {
    _taken = _history.takeUndo();
    return this;
  }

  MoveHistoryTestApi whenTheUndoneMoveIsRedone() {
    _taken = _history.takeRedo();
    return this;
  }

  MoveHistoryTestApi whenANewMoveIsRecorded() =>
      _push(MoveHistoryMother.secondMove());

  /// Undoes moves until the history has none left, in the order given.
  MoveHistoryTestApi whenEveryKeptMoveIsUndone() {
    while (true) {
      switch (_history.takeUndo()) {
        case Some(:final value):
          _undone.add(value);
        case None():
          return this;
      }
    }
  }

  MoveHistoryTestApi whenAHistoryIsCreatedWithCapacity(int capacity) {
    try {
      _history = MoveHistory<PutValue, CounterState>(capacity: capacity);
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }

  MoveHistoryTestApi thenNothingIsGiven() {
    expect(_taken, isA<None<_Entry>>());
    expect(_taken!.isPresent, isFalse);
    return this;
  }

  /// The move recorded last is the one given back.
  MoveHistoryTestApi thenTheLastRecordedMoveIsGiven() {
    final taken = _taken;
    expect(taken, isA<Some<_Entry>>());
    expect(taken!.isPresent, isTrue);
    expect((taken as Some<_Entry>).value, same(_pushed.last));
    return this;
  }

  /// The moves undone are the [count] recorded last, latest first.
  MoveHistoryTestApi thenOnlyTheLastMovesWereKept(int count) {
    final kept = _pushed.reversed.take(count).toList();
    expect(_undone, hasLength(count));
    for (var i = 0; i < count; i++) {
      expect(_undone[i], same(kept[i]));
    }
    return this;
  }

  MoveHistoryTestApi thenUndoIsOffered() {
    expect(_history.canUndo, isTrue);
    return this;
  }

  MoveHistoryTestApi thenUndoIsNotOffered() {
    expect(_history.canUndo, isFalse);
    return this;
  }

  MoveHistoryTestApi thenRedoIsOffered() {
    expect(_history.canRedo, isTrue);
    return this;
  }

  MoveHistoryTestApi thenRedoIsNotOffered() {
    expect(_history.canRedo, isFalse);
    return this;
  }

  MoveHistoryTestApi thenTheCapacityIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    return this;
  }

  MoveHistoryTestApi _create(int capacity) {
    _history = MoveHistory<PutValue, CounterState>(capacity: capacity);
    return this;
  }

  MoveHistoryTestApi _push(_Entry entry) {
    _pushed.add(entry);
    _history.push(entry);
    return this;
  }
}
