import 'dart:async';

import 'package:meta/meta.dart';

import '../board/game_state.dart';
import '../scoring/score.dart';
import '../scoring/scoring_policy.dart';
import 'game_event.dart';
import 'game_rules.dart';

/// Plays turns of any variant: it holds the current state, score and turn
/// count and publishes the events of each turn.
class GameEngine<TCell extends Object, TMove, TState extends GameState<TCell>> {
  GameEngine({
    required IGameRules<TCell, TMove, TState> rules,
    required this._scoring,
    required TState initialState,
    Score initialScore = const Score(),
  }) : _rules = rules,
       _state = initialState,
       _score = initialScore,
       _outcome = rules.evaluate(initialState);

  final IGameRules<TCell, TMove, TState> _rules;
  final IScoringPolicy<TState> _scoring;
  final StreamController<GameEvent> _events =
      StreamController<GameEvent>.broadcast();

  TState _state;
  Score _score;
  GameOutcome _outcome;
  int _turn = 0;

  TState get state => _state;

  Score get score => _score;

  GameOutcome get outcome => _outcome;

  /// The events of every turn, in order: the rule events, then
  /// [ScoreChanged] when the turn scored, then [GameEnded] when it ended the
  /// game. A rejected move publishes only a [MoveRejected].
  Stream<GameEvent> get events => _events.stream;

  /// Plays [move] and returns the new state with the events it published.
  ///
  /// A rejected move, or any move after the game has ended, changes nothing
  /// and returns the current state with a single [MoveRejected] numbered with
  /// the attempted turn. Throws a [StateError] if the rules drew from the
  /// generator of the current state instead of a copy (BR-001-2).
  TurnResult<TState> play(TMove move) {
    final attempted = _turn + 1;
    if (_outcome != GameOutcome.ongoing) {
      return _reject(MoveRejected(MoveRejected.gameEndedReason), attempted);
    }

    final before = _state;
    final cursorBefore = before.random.cursor;
    final result = _rules.playTurn(before, move);
    if (before.random.cursor != cursorBefore) {
      throw StateError(
        'The rules drew from the generator of the state before the turn; '
        'draw from state.random.copy() so the turn can be undone.',
      );
    }

    final rejection = result.events.whereType<MoveRejected>().firstOrNull;
    if (rejection != null) {
      return _reject(rejection, attempted);
    }

    final published = <GameEvent>[...result.events];
    final points = _scoring.pointsFor(before, result.state, result.events);
    final score = points == 0 ? _score : _score.add(points);
    if (points != 0) {
      published.add(ScoreChanged(score));
    }
    final outcome = _rules.evaluate(result.state);
    if (outcome != GameOutcome.ongoing) {
      published.add(GameEnded(outcome));
    }
    for (final event in published) {
      event.assignTurn(attempted);
    }

    _state = result.state;
    _score = score;
    _outcome = outcome;
    _turn = attempted;
    published.forEach(_events.add);
    return TurnResult<TState>(_state, published);
  }

  /// The number of accepted turns.
  @protected
  int get turn => _turn;

  /// Puts the engine back at a snapshot taken after [turn] accepted turns.
  @protected
  void restore(TState state, Score score, int turn) {
    _state = state;
    _score = score;
    _turn = turn;
    _outcome = _rules.evaluate(state);
  }

  /// Closes the event stream. The engine must not be played afterwards.
  Future<void> close() => _events.close();

  TurnResult<TState> _reject(MoveRejected rejection, int attempted) {
    rejection.assignTurn(attempted);
    _events.add(rejection);
    return TurnResult<TState>(_state, [rejection]);
  }
}
