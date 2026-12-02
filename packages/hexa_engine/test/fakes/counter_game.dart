import 'package:hexa_engine/hexa_engine.dart';

// A minimal fake variant, used only to test the generic engine.
//
// Why a fake: the engine is generic over TCell, TMove and TState, and no real
// variant exists on this branch (Lines, Sort and Merge arrive later from
// their owners). This in-process stand-in exercises the engine contract
// without depending on any variant's rules. It is not a mock: tests assert on
// the state and events it produces, plus the order of the template steps,
// which is the behaviour under test for AbstractGameRules.
//
// Rules: put a value on a free cell of a radius-1 board, then spawn a 1 or a
// 2 on a free cell chosen by the generator (like a Merge spawn). A full board
// is a victory; a 0 on the board is a defeat. A turn scores the placed value.

/// The fake game state: a board of integers and the generator it carries.
class CounterState implements GameState<int> {
  CounterState({required this.board, required this.random});

  @override
  final HexBoard<int> board;

  @override
  final IRandom random;
}

/// The fake move: put [value] on [cell].
class PutValue {
  const PutValue(this.cell, this.value);

  final HexCoord cell;
  final int value;
}

/// Emitted by `apply`.
class ValuePlaced extends GameEvent {
  ValuePlaced(this.value);

  final int value;
}

/// Emitted by `resolve` when a tile spawns.
class TileSpawned extends GameEvent {
  TileSpawned(this.cell, this.value);

  final HexCoord cell;
  final int value;
}

/// Emitted by the `afterResolve` override of [CounterRules].
class TurnFinished extends GameEvent {}

/// The rules without an `afterResolve` step. It records the template steps
/// it runs, in order.
class PlainCounterRules extends AbstractGameRules<int, PutValue, CounterState> {
  final List<String> steps = [];

  @override
  bool isValid(CounterState state, PutValue move) {
    steps.add('isValid');
    return state.board.isFree(move.cell);
  }

  @override
  CounterState apply(
    CounterState state,
    PutValue move,
    List<GameEvent> events,
  ) {
    steps.add('apply');
    events.add(ValuePlaced(move.value));
    return CounterState(
      board: state.board.put(move.cell, move.value),
      random: state.random,
    );
  }

  @override
  CounterState resolve(CounterState state, List<GameEvent> events) {
    steps.add('resolve');
    final free = state.board.shape.cells.where(state.board.isFree).toList();
    if (free.isEmpty) {
      return state;
    }
    final random = drawFrom(state);
    final cell = free[random.nextInt(free.length)];
    final value = random.nextInt(2) + 1;
    events.add(TileSpawned(cell, value));
    return CounterState(board: state.board.put(cell, value), random: random);
  }

  /// The generator to draw the spawn from: a copy, so the state before the
  /// turn keeps its position.
  IRandom drawFrom(CounterState state) => state.random.copy();

  @override
  GameOutcome evaluate(CounterState state) {
    final cells = state.board.cells;
    if (cells.values.contains(0)) {
      return GameOutcome.defeat;
    }
    return cells.length == state.board.shape.cells.length
        ? GameOutcome.victory
        : GameOutcome.ongoing;
  }
}

/// The rules with every template step.
class CounterRules extends PlainCounterRules {
  @override
  CounterState afterResolve(CounterState state, List<GameEvent> events) {
    steps.add('afterResolve');
    events.add(TurnFinished());
    return state;
  }
}

/// A faulty variant: it draws the spawn from the state's own generator,
/// which would break undo.
class CarelessCounterRules extends CounterRules {
  @override
  IRandom drawFrom(CounterState state) => state.random;
}

/// A faulty variant that does not use the template: it rejects every move
/// but also returns a changed state and another event. The engine must
/// still publish only the rejection and keep its state.
class LeakyRejectingRules implements IGameRules<int, PutValue, CounterState> {
  @override
  bool isValid(CounterState state, PutValue move) => false;

  @override
  TurnResult<CounterState> playTurn(CounterState state, PutValue move) =>
      TurnResult(
        CounterState(
          board: state.board.put(move.cell, move.value),
          random: state.random,
        ),
        [ValuePlaced(move.value), MoveRejected(MoveRejected.invalidMoveReason)],
      );

  @override
  GameOutcome evaluate(CounterState state) => GameOutcome.ongoing;
}

/// Scores the values placed in the turn.
class PlacedValueScoring implements IScoringPolicy<CounterState> {
  @override
  int pointsFor(
    CounterState before,
    CounterState after,
    List<GameEvent> events,
  ) => events.whereType<ValuePlaced>().fold(0, (sum, e) => sum + e.value);
}

/// Scores the tiles the turn added to the board.
class TileGainScoring implements IScoringPolicy<CounterState> {
  @override
  int pointsFor(
    CounterState before,
    CounterState after,
    List<GameEvent> events,
  ) => after.board.cells.length - before.board.cells.length;
}

/// Exposes the protected members a subclass such as the undoable engine
/// relies on.
class InspectableGameEngine extends GameEngine<int, PutValue, CounterState> {
  InspectableGameEngine({
    required super.rules,
    required super.scoring,
    required super.initialState,
    super.initialScore,
  });

  int get acceptedTurns => turn;

  void restoreTo(CounterState state, Score score, int turn) =>
      restore(state, score, turn);
}

/// Exposes the protected turn count of the undoable engine, so a test can
/// check that undo puts it back.
class InspectableUndoableGameEngine
    extends UndoableGameEngine<int, PutValue, CounterState> {
  InspectableUndoableGameEngine({
    required super.rules,
    required super.scoring,
    required super.initialState,
    super.initialScore,
  });

  int get acceptedTurns => turn;
}
