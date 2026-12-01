import 'package:meta/meta.dart';

import '../scoring/score.dart';

enum GameOutcome { ongoing, victory, defeat }

/// Something that happened in a turn, published by the engine. Variants add
/// their own subclasses.
///
/// The engine numbers each event once, just before publishing it, so the
/// event cannot change after it has been published.
abstract class GameEvent {
  int? _turn;

  /// The turn the event belongs to, or 0 while it has not been published.
  int get turn => _turn ?? 0;

  /// Numbers the event. Only the engine calls it, once per event: a second
  /// call throws a [StateError].
  @internal
  void assignTurn(int turn) {
    if (_turn != null) {
      throw StateError('$runtimeType was already published in turn $_turn');
    }
    _turn = turn;
  }
}

/// The move was not accepted; nothing changed (UC-002 A1).
class MoveRejected extends GameEvent {
  MoveRejected(this.reason);

  /// The move broke the rules of the variant.
  static const String invalidMoveReason = 'The move is not valid';

  /// The game had already ended.
  static const String gameEndedReason = 'The game has ended';

  final String reason;
}

/// The total after a turn that scored points.
class ScoreChanged extends GameEvent {
  ScoreChanged(this.score);

  final Score score;
}

/// The turn ended the game.
class GameEnded extends GameEvent {
  GameEnded(this.outcome);

  final GameOutcome outcome;
}

/// A variant goal was reached; the game may continue (UC-001 A2).
class GoalReached extends GameEvent {}
