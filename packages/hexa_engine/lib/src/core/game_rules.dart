import 'package:meta/meta.dart';

import '../board/game_state.dart';
import 'game_event.dart';

/// The state after a turn and the events it produced, in order.
class TurnResult<TState> {
  /// Copies [events] into an unmodifiable list.
  TurnResult(this.state, List<GameEvent> events)
    : events = List<GameEvent>.unmodifiable(events);

  final TState state;

  final List<GameEvent> events;
}

/// The rules of one variant. The engine depends only on this interface.
abstract interface class IGameRules<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
> {
  /// Whether [move] is allowed in [state]. It must not draw from
  /// `state.random`.
  bool isValid(TState state, TMove move);

  /// Plays [move] from [state]. A rejected move returns [state] and a single
  /// [MoveRejected]. [state] itself is never changed.
  TurnResult<TState> playTurn(TState state, TMove move);

  GameOutcome evaluate(TState state);
}

/// The turn as a template method: validate, apply, resolve, after-resolve,
/// always in that order. Subclasses supply the steps, not the order.
///
/// Each step returns a new state. A step that needs randomness draws from
/// `state.random.copy()` and stores that copy in the state it returns, so the
/// state before the turn keeps its generator position (BR-001-2).
abstract class AbstractGameRules<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements IGameRules<TCell, TMove, TState> {
  @override
  @nonVirtual
  TurnResult<TState> playTurn(TState state, TMove move) {
    if (!isValid(state, move)) {
      return TurnResult<TState>(state, [
        MoveRejected(MoveRejected.invalidMoveReason),
      ]);
    }
    final events = <GameEvent>[];
    final applied = apply(state, move, events);
    final resolved = resolve(applied, events);
    return TurnResult<TState>(afterResolve(resolved, events), events);
  }

  /// Applies [move], which [isValid] accepted.
  @protected
  TState apply(TState state, TMove move, List<GameEvent> events);

  /// Resolves the consequences of the move: clears, merges, spawns.
  @protected
  TState resolve(TState state, List<GameEvent> events);

  /// An optional last step. By default it keeps the resolved state.
  @protected
  TState afterResolve(TState state, List<GameEvent> events) => state;
}
