import 'package:meta/meta.dart';

import '../board/game_state.dart';
import 'game_engine.dart';
import 'game_event.dart';
import 'game_rules.dart';
import 'move_history.dart';
import 'optional.dart';
import 'undo_capabilities.dart';

/// An engine that can undo its last accepted moves, up to the capacity of
/// its history (1 for Merge, FR-011).
///
/// Each accepted move is recorded with a snapshot of the game before and
/// after it. A rejected move is not recorded and leaves the history as it
/// was. Undo restores the snapshot before the move, generator position
/// included, so playing the same move again gives the same result
/// (BR-001-2). Once the game has ended nothing can be undone. Undo publishes
/// no event: the caller reads the restored state and score.
///
/// Limits of a variant, such as how many undos a game allows, belong to the
/// variant's module, not to this engine.
class UndoableGameEngine<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>
>
    extends GameEngine<TCell, TMove, TState>
    implements IUndoable {
  /// Throws an [ArgumentError] when [historyCapacity] is below 1.
  UndoableGameEngine({
    required super.rules,
    required super.scoring,
    required super.initialState,
    super.initialScore,
    int historyCapacity = 1,
  }) : _history = MoveHistory<TMove, TState>(capacity: historyCapacity);

  final MoveHistory<TMove, TState> _history;

  @override
  TurnResult<TState> play(TMove move) {
    final before = _capture();
    final command = MoveCommand<TMove, TState>(move);
    final result = command.execute(super.play);
    if (turn != before.turn) {
      _history.push(
        HistoryEntry<TMove, TState>(
          command: command,
          before: before,
          after: _capture(),
        ),
      );
    }
    return result;
  }

  @override
  bool get canUndo => outcome == GameOutcome.ongoing && _history.canUndo;

  @override
  bool undo() {
    if (!canUndo) {
      return false;
    }
    switch (_history.takeUndo()) {
      case Some(value: final entry):
        restoreSnapshot(entry.before);
        return true;
      case None():
        return false;
    }
  }

  /// Puts the engine back at [snapshot].
  @protected
  void restoreSnapshot(GameMemento<TState> snapshot) =>
      restore(snapshot.state, snapshot.score, snapshot.turn);

  GameMemento<TState> _capture() => GameMemento<TState>(state, score, turn);
}
