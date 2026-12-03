import '../../board/game_state.dart';
import '../../board/hex_board.dart';
import '../../core/game_event.dart';
import '../../core/game_rules.dart';
import '../../core/mergeable.dart';
import '../../core/random.dart';
import '../../geometry/hex_geometry.dart';
import '../../scoring/scoring_policy.dart';
import 'merge_spawner.dart';
import 'merge_tile.dart';

/// Immutable state of a Hexa Merge game (`hexa-merge`).
final class MergeState implements GameState<MergeTile> {
  /// Throws an [ArgumentError] when [target] is not a power of two `>= 2`.
  MergeState({
    required this.board,
    required this.random,
    this.target = 2048,
    this.targetReached = false,
  }) {
    if (!MergeTile.isValidValue(target)) {
      throw ArgumentError.value(
        target,
        'target',
        'must be a power of two >= 2',
      );
    }
  }

  /// Creates the initial radius-[boardRadius] state with two seeded tiles (`2`/`4`)
  /// placed on distinct deterministically sorted cells.
  factory MergeState.initial({
    required IRandom random,
    int boardRadius = 2,
    int target = 2048,
    IMergeTileSource? spawner,
  }) {
    if (boardRadius < 1) {
      throw ArgumentError.value(
        boardRadius,
        'boardRadius',
        'must be at least 1',
      );
    }
    if (!MergeTile.isValidValue(target)) {
      throw ArgumentError.value(
        target,
        'target',
        'must be a power of two >= 2',
      );
    }
    final shape = HexagonShape(boardRadius);
    final rng = random.copy();
    final free = shape.cells.toList()..sort(_byCoord);
    final source = spawner ?? TileSpawner();
    var board = HexBoard<MergeTile>(shape);
    for (var i = 0; i < 2; i++) {
      final index = rng.nextInt(free.length);
      final coord = free.removeAt(index);
      final tile = source.next(rng);
      board = board.put(coord, tile);
    }
    return MergeState(board: board, random: rng, target: target);
  }

  @override
  final HexBoard<MergeTile> board;

  @override
  final IRandom random;

  final int target;

  final bool targetReached;

  /// Highest tile value currently on [board], or `0` when empty.
  int get maxTile {
    var highest = 0;
    for (final tile in board.cells.values) {
      if (tile.value > highest) highest = tile.value;
    }
    return highest;
  }
}

/// Total value produced by all tile merges in a single turn.
final class TilesMerged extends GameEvent {
  TilesMerged(this.value);

  final int value;
}

/// Emitted once when the board reaches [MergeState.target]; play may continue.
final class TargetReached extends GoalReached {
  TargetReached(this.value);

  final int value;
}

/// Sums [TilesMerged] values produced in the turn (no streak multiplier).
final class MergeSumScoring implements IScoringPolicy<MergeState> {
  const MergeSumScoring();

  @override
  int pointsFor(MergeState before, MergeState after, List<GameEvent> events) {
    var total = 0;
    for (final event in events.whereType<TilesMerged>()) {
      total += event.value;
    }
    return total;
  }
}

/// Domain rules for `hexa-merge` (`UC-001`, `FR-005`, `FR-011`).
final class HexaMergeRules
    extends AbstractGameRules<MergeTile, Slide, MergeState> {
  HexaMergeRules({
    SlideMergeResolver<MergeTile>? slider,
    IMergeTileSource? spawner,
  }) : _slider =
           slider ?? const SlideMergeResolver<MergeTile>(valueOf: _tileValue),
       _spawner = spawner ?? TileSpawner();

  final SlideMergeResolver<MergeTile> _slider;
  final IMergeTileSource _spawner;

  static int _tileValue(MergeTile tile) => tile.value;

  @override
  bool isValid(MergeState state, Slide move) =>
      _slider.slide(state.board, move.direction).changed;

  @override
  MergeState apply(MergeState state, Slide move, List<GameEvent> events) {
    final slide = _slider.slide(state.board, move.direction);
    if (slide.mergedValue > 0) {
      events.add(TilesMerged(slide.mergedValue));
    }
    final reachedNow =
        !state.targetReached &&
        slide.board.cells.values.any((tile) => tile.value >= state.target);
    if (reachedNow) {
      events.add(TargetReached(state.target));
    }
    return MergeState(
      board: slide.board,
      random: state.random.copy(),
      target: state.target,
      targetReached: state.targetReached || reachedNow,
    );
  }

  @override
  MergeState resolve(MergeState state, List<GameEvent> events) => state;

  @override
  MergeState afterResolve(MergeState state, List<GameEvent> events) {
    final free = state.board.shape.cells.where(state.board.isFree).toList()
      ..sort(_byCoord);
    if (free.isEmpty) return state;
    final coord = free[state.random.nextInt(free.length)];
    final tile = _spawner.withMaxTile(state.maxTile).next(state.random);
    return MergeState(
      board: state.board.put(coord, tile),
      random: state.random,
      target: state.target,
      targetReached: state.targetReached,
    );
  }

  /// Endless after reaching the goal: returns `defeat` only when full and no
  /// direction changes the board.
  @override
  GameOutcome evaluate(MergeState state) {
    if (state.board.cells.length < state.board.shape.cells.length) {
      return GameOutcome.ongoing;
    }
    for (final direction in HexDirection.values) {
      if (_slider.slide(state.board, direction).changed) {
        return GameOutcome.ongoing;
      }
    }
    return GameOutcome.defeat;
  }
}

int _byCoord(HexCoord a, HexCoord b) =>
    a.q != b.q ? a.q.compareTo(b.q) : a.r.compareTo(b.r);
