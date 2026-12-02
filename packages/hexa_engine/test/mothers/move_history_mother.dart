import 'package:hexa_engine/hexa_engine.dart';

import '../fakes/counter_game.dart';
import 'counter_game_mother.dart';

/// Test data for the move history: capacities and recorded moves of the fake
/// counter variant. Each call returns a new entry.
class MoveHistoryMother {
  static int capacityOfOne() => 1;

  static int capacityOfTwo() => 2;

  /// Invalid request input: capacities the history rejects, by label.
  static Map<String, int> invalidCapacities() => {'zero': 0, 'negative': -1};

  /// The first move of a game, from the empty board.
  static HistoryEntry<PutValue, CounterState> firstMove() =>
      _entry(const HexCoord(-1, 0), 0);

  static HistoryEntry<PutValue, CounterState> secondMove() =>
      _entry(const HexCoord(1, 0), 1);

  static HistoryEntry<PutValue, CounterState> thirdMove() =>
      _entry(const HexCoord(0, 1), 2);

  static HistoryEntry<PutValue, CounterState> _entry(HexCoord cell, int turn) {
    final before = CounterGameMother.emptyBoard();
    final after = CounterState(
      board: before.board.put(cell, 5),
      random: before.random.copy(),
    );
    return HistoryEntry<PutValue, CounterState>(
      command: MoveCommand<PutValue, CounterState>(PutValue(cell, 5)),
      before: GameMemento<CounterState>(before, Score(turn * 5), turn),
      after: GameMemento<CounterState>(after, Score(turn * 5 + 5), turn + 1),
    );
  }
}
