import 'package:meta/meta.dart';

import '../scoring/score.dart';
import 'game_rules.dart';
import 'optional.dart';

/// An opaque snapshot of a game: its state, which carries the board and the
/// generator position, its score and its turn count (BR-001-2). Only the
/// engine creates and opens it; other packages can only hold it.
class GameMemento<TState> {
  @internal
  GameMemento(this.state, this.score, this.turn);

  @internal
  final TState state;

  @internal
  final Score score;

  @internal
  final int turn;
}

/// A move as a command. [execute] runs the given base turn exactly once.
class MoveCommand<TMove, TState> {
  const MoveCommand(this.move);

  final TMove move;

  TurnResult<TState> execute(TurnResult<TState> Function(TMove move) apply) =>
      apply(move);
}

/// An accepted move with the snapshots taken before and after it.
class HistoryEntry<TMove, TState> {
  const HistoryEntry({
    required this.command,
    required this.before,
    required this.after,
  });

  final MoveCommand<TMove, TState> command;

  final GameMemento<TState> before;

  final GameMemento<TState> after;
}

/// Keeps the last accepted moves that can be undone, up to its capacity, and
/// the undone moves that could be redone. Undoing moves an entry to the redo
/// stack; recording a new move empties it.
class MoveHistory<TMove, TState> {
  /// Throws an [ArgumentError] when [capacity] is below 1.
  MoveHistory({int capacity = 1}) : _capacity = capacity {
    if (capacity < 1) {
      throw ArgumentError.value(capacity, 'capacity', 'must be at least 1');
    }
  }

  final int _capacity;
  final List<HistoryEntry<TMove, TState>> _done = [];
  final List<HistoryEntry<TMove, TState>> _undone = [];

  bool get canUndo => _done.isNotEmpty;

  bool get canRedo => _undone.isNotEmpty;

  /// Records an accepted move, forgetting the oldest one beyond the capacity
  /// and every undone move.
  void push(HistoryEntry<TMove, TState> entry) {
    _done.add(entry);
    if (_done.length > _capacity) {
      _done.removeAt(0);
    }
    _undone.clear();
  }

  /// The last recorded move, now moved to the redo stack, or [None].
  Optional<HistoryEntry<TMove, TState>> takeUndo() =>
      _move(from: _done, to: _undone);

  /// The last undone move, now undoable again, or [None].
  Optional<HistoryEntry<TMove, TState>> takeRedo() =>
      _move(from: _undone, to: _done);

  static Optional<T> _move<T>({required List<T> from, required List<T> to}) {
    if (from.isEmpty) {
      return None<T>();
    }
    final entry = from.removeLast();
    to.add(entry);
    return Some<T>(entry);
  }
}
