import 'dart:async';

import 'package:hexa_engine/hexa_engine.dart';
import 'package:meta/meta.dart';

/// State pattern contract governing how a [GameSession] responds to moves and
/// lifecycle transitions across Menu, Playing, Resolving, Paused, GameOver and
/// Victory phases.
abstract interface class SessionState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
> {
  TurnResult<TState> onMove(GameSession<TCell, TMove, TState> ctx, TMove move);

  void onPause(GameSession<TCell, TMove, TState> ctx);

  void onResume(GameSession<TCell, TMove, TState> ctx);
}

/// Initial state before `start()` transitions the session into active play.
final class MenuState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements SessionState<TCell, TMove, TState> {
  MenuState();

  @override
  TurnResult<TState> onMove(
    GameSession<TCell, TMove, TState> ctx,
    TMove move,
  ) => TurnResult<TState>(ctx.engine.state, [
    MoveRejected('session_not_started'),
  ]);

  @override
  void onPause(GameSession<TCell, TMove, TState> ctx) {}

  @override
  void onResume(GameSession<TCell, TMove, TState> ctx) {}
}

/// Active play state: accepts moves and transitions to [ResolvingState] when
/// the engine accepts the turn.
final class PlayingState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements SessionState<TCell, TMove, TState> {
  PlayingState();

  @override
  TurnResult<TState> onMove(GameSession<TCell, TMove, TState> ctx, TMove move) {
    final turn = ctx.engine.play(move);
    final rejected = turn.events.any((event) => event is MoveRejected);
    if (!rejected) {
      final reachedGoal = turn.events.any((event) => event is GoalReached);
      ctx.transitionTo(
        ResolvingState<TCell, TMove, TState>(goalReached: reachedGoal),
      );
    }
    return turn;
  }

  @override
  void onPause(GameSession<TCell, TMove, TState> ctx) =>
      ctx.transitionTo(PausedState<TCell, TMove, TState>());

  @override
  void onResume(GameSession<TCell, TMove, TState> ctx) {}
}

/// Intermediate state while the presentation resolves animations or turn
/// feedback before advancing to [PlayingState], [GameOverState] or
/// [VictoryState].
final class ResolvingState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements SessionState<TCell, TMove, TState> {
  ResolvingState({this.goalReached = false});

  final bool goalReached;

  @override
  TurnResult<TState> onMove(
    GameSession<TCell, TMove, TState> ctx,
    TMove move,
  ) =>
      TurnResult<TState>(ctx.engine.state, [MoveRejected('session_resolving')]);

  @override
  void onPause(GameSession<TCell, TMove, TState> ctx) {}

  @override
  void onResume(GameSession<TCell, TMove, TState> ctx) {}
}

/// Paused state: ignores moves until [onResume] returns to [PlayingState].
final class PausedState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements SessionState<TCell, TMove, TState> {
  PausedState();

  @override
  TurnResult<TState> onMove(
    GameSession<TCell, TMove, TState> ctx,
    TMove move,
  ) => TurnResult<TState>(ctx.engine.state, [MoveRejected('session_paused')]);

  @override
  void onPause(GameSession<TCell, TMove, TState> ctx) {}

  @override
  void onResume(GameSession<TCell, TMove, TState> ctx) =>
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
}

/// Terminal state after defeat.
final class GameOverState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements SessionState<TCell, TMove, TState> {
  GameOverState();

  @override
  TurnResult<TState> onMove(
    GameSession<TCell, TMove, TState> ctx,
    TMove move,
  ) => TurnResult<TState>(ctx.engine.state, [
    MoveRejected(MoveRejected.gameEndedReason),
  ]);

  @override
  void onPause(GameSession<TCell, TMove, TState> ctx) {}

  @override
  void onResume(GameSession<TCell, TMove, TState> ctx) {}
}

/// Victory state entered when `outcome == victory` or when `GoalReached` is
/// emitted in an endless mode (allowing [onContinue] if the engine stays
/// ongoing).
final class VictoryState<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    implements SessionState<TCell, TMove, TState> {
  VictoryState();

  @override
  TurnResult<TState> onMove(
    GameSession<TCell, TMove, TState> ctx,
    TMove move,
  ) => TurnResult<TState>(ctx.engine.state, [MoveRejected('session_victory')]);

  @override
  void onPause(GameSession<TCell, TMove, TState> ctx) {}

  @override
  void onResume(GameSession<TCell, TMove, TState> ctx) {}

  void onContinue(GameSession<TCell, TMove, TState> ctx) {
    if (ctx.engine.outcome == GameOutcome.ongoing) {
      ctx.transitionTo(PlayingState<TCell, TMove, TState>());
    }
  }
}

/// Stateful game session wrapping a generic [GameEngine] with explicit
/// lifecycle transitions (State pattern).
class GameSession<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
> {
  GameSession(this.engine) : _state = MenuState<TCell, TMove, TState>();

  final GameEngine<TCell, TMove, TState> engine;

  SessionState<TCell, TMove, TState> _state;

  SessionState<TCell, TMove, TState> get state => _state;

  Stream<GameEvent> get events => engine.events;

  /// Transitions from [MenuState] to [PlayingState] (or terminal state if the
  /// initial board is already terminal).
  void start() {
    if (_state is MenuState<TCell, TMove, TState>) {
      _reconcileWithOutcome();
    }
  }

  /// Delegates [m] to the current [SessionState].
  TurnResult<TState> move(TMove m) => _state.onMove(this, m);

  /// Completes [ResolvingState] and settles into [PlayingState],
  /// [GameOverState] or [VictoryState].
  void finishResolving() {
    final current = _state;
    if (current is ResolvingState<TCell, TMove, TState>) {
      if (engine.outcome == GameOutcome.defeat) {
        _state = GameOverState<TCell, TMove, TState>();
      } else if (engine.outcome == GameOutcome.victory || current.goalReached) {
        _state = VictoryState<TCell, TMove, TState>();
      } else {
        _state = PlayingState<TCell, TMove, TState>();
      }
    }
  }

  /// Continues play after reaching an endless milestone in [VictoryState].
  void continuePlaying() {
    final current = _state;
    if (current is VictoryState<TCell, TMove, TState>) {
      current.onContinue(this);
    }
  }

  void pause() => _state.onPause(this);

  void resume() => _state.onResume(this);

  /// Reconciles session state with the engine's restored outcome after an undo
  /// or redo.
  void reconcileAfterHistoryChange() => _reconcileWithOutcome();

  Future<void> close() => engine.close();

  @internal
  void transitionTo(SessionState<TCell, TMove, TState> next) {
    _state = next;
  }

  void _reconcileWithOutcome() {
    _state = switch (engine.outcome) {
      GameOutcome.ongoing => PlayingState<TCell, TMove, TState>(),
      GameOutcome.defeat => GameOverState<TCell, TMove, TState>(),
      GameOutcome.victory => VictoryState<TCell, TMove, TState>(),
    };
  }
}
