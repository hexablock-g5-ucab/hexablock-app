import '../../board/game_state.dart';
import '../../board/hex_board.dart';
import '../../core/game_event.dart';
import '../../core/game_rules.dart';
import '../../core/random.dart';
import '../../geometry/hex_geometry.dart';
import '../../pieces/piece_source.dart';
import '../../pieces/tile_color.dart';
import 'cascade_transfer_resolver.dart';
import 'color_stack.dart';
import 'sort_goals.dart';

/// Emitted when matching top chips move from [from] to [to].
class StackTransferred extends GameEvent {
  StackTransferred({
    required this.from,
    required this.to,
    required this.color,
    required this.count,
  });

  final HexCoord from;
  final HexCoord to;
  final TileColor color;
  final int count;
}

/// Emitted when a stack reaches 10 matching top chips and is removed.
class StackCompleted extends GameEvent {
  StackCompleted({
    required this.coord,
    required this.color,
    required this.chips,
  });

  final HexCoord coord;
  final TileColor color;
  final int chips;
}

/// Immutable game state of a Hexa Sort level.
final class SortState implements GameState<ColorStack> {
  SortState({
    required this.board,
    required this.random,
    required List<ColorStack?> tray,
    required this.goal,
    Map<TileColor, int> cleared = const <TileColor, int>{},
    this.points = 0,
    this.elapsed = Duration.zero,
    this.lastClearAt,
    this.lastPlacedAt,
  }) : tray = List<ColorStack?>.unmodifiable(tray),
       cleared = Map<TileColor, int>.unmodifiable(cleared) {
    if (this.tray.length != 3) {
      throw ArgumentError.value(tray, 'tray', 'must have 3 slots');
    }
    if (points < 0) {
      throw ArgumentError.value(points, 'points', 'must not be negative');
    }
    if (elapsed.isNegative) {
      throw ArgumentError.value(elapsed, 'elapsed', 'must not be negative');
    }
  }

  @override
  final HexBoard<ColorStack> board;
  @override
  final IRandom random;
  final List<ColorStack?> tray;
  final ILevelGoal goal;
  final Map<TileColor, int> cleared;
  final int points;
  final Duration elapsed;
  final Duration? lastClearAt;
  final HexCoord? lastPlacedAt;
}

/// Deterministic tray stack generator constrained to a level's color palette.
final class SortStackSource implements IPieceSource<ColorStack> {
  SortStackSource(List<TileColor> colors)
    : _colors = List<TileColor>.unmodifiable(colors.toSet().toList()) {
    if (_colors.length < 2) {
      throw ArgumentError.value(
        colors,
        'colors',
        'must contain at least 2 unique colors',
      );
    }
  }

  final List<TileColor> _colors;

  @override
  ColorStack next(IRandom rng) {
    final total = 2 + rng.nextInt(5);
    final first = rng.nextInt(_colors.length);
    if (rng.nextInt(2) == 0) {
      return ColorStack(List<TileColor>.filled(total, _colors[first]));
    }
    final split = 1 + rng.nextInt(total - 1);
    final second =
        (first + 1 + rng.nextInt(_colors.length - 1)) % _colors.length;
    return ColorStack([
      ...List<TileColor>.filled(split, _colors[first]),
      ...List<TileColor>.filled(total - split, _colors[second]),
    ]);
  }
}

/// Turn rules implementing Hexa Sort placement, cascade, refill and outcomes.
final class HexaSortRules
    extends AbstractGameRules<ColorStack, PlaceStack, SortState> {
  HexaSortRules(this._stacks, {CascadeTransferResolver? cascade})
    : _cascade = cascade ?? CascadeTransferResolver();

  static const Duration _streakWindow = Duration(seconds: 10);

  final IPieceSource<ColorStack> _stacks;
  final CascadeTransferResolver _cascade;

  @override
  bool isValid(SortState state, PlaceStack move) =>
      move.trayIndex >= 0 &&
      move.trayIndex < state.tray.length &&
      state.tray[move.trayIndex] != null &&
      state.board.isFree(move.coord) &&
      move.at >= state.elapsed;

  @override
  SortState apply(SortState state, PlaceStack move, List<GameEvent> events) {
    final placed = state.tray[move.trayIndex]!;
    final nextTray = List<ColorStack?>.of(state.tray)..[move.trayIndex] = null;
    return SortState(
      board: state.board.put(move.coord, placed),
      random: state.random.copy(),
      tray: nextTray,
      goal: state.goal,
      cleared: state.cleared,
      points: state.points,
      elapsed: move.at,
      lastClearAt: state.lastClearAt,
      lastPlacedAt: move.coord,
    );
  }

  @override
  SortState resolve(SortState state, List<GameEvent> events) {
    final result = _cascade.resolve(state.board, state.lastPlacedAt!);
    events.addAll(result.events);
    if (result.clearedStacks.isEmpty) {
      return _copyState(state, board: result.board);
    }
    final cleared = Map<TileColor, int>.of(state.cleared);
    var points = state.points;
    var lastClearAt = state.lastClearAt;
    for (final stack in result.clearedStacks) {
      for (final chip in stack.chips) {
        cleared[chip] = (cleared[chip] ?? 0) + 1;
      }
      final isStreak =
          lastClearAt != null && (state.elapsed - lastClearAt) < _streakWindow;
      points += 10 * stack.length * (isStreak ? 2 : 1);
      lastClearAt = state.elapsed;
    }
    return _copyState(
      state,
      board: result.board,
      cleared: cleared,
      points: points,
      lastClearAt: lastClearAt,
    );
  }

  @override
  SortState afterResolve(SortState state, List<GameEvent> events) {
    if (state.tray.any((slot) => slot != null)) {
      return state;
    }
    final refilled = List<ColorStack?>.generate(
      3,
      (_) => _stacks.next(state.random),
    );
    return _copyState(state, tray: refilled);
  }

  @override
  GameOutcome evaluate(SortState state) {
    if (state.goal.isMet(state)) {
      return GameOutcome.victory;
    }
    final boardFull =
        state.board.cells.length == state.board.shape.cells.length;
    if (boardFull && state.tray.any((slot) => slot != null)) {
      return GameOutcome.defeat;
    }
    return GameOutcome.ongoing;
  }

  static SortState _copyState(
    SortState s, {
    HexBoard<ColorStack>? board,
    List<ColorStack?>? tray,
    Map<TileColor, int>? cleared,
    int? points,
    Duration? lastClearAt,
  }) => SortState(
    board: board ?? s.board,
    random: s.random,
    tray: tray ?? s.tray,
    goal: s.goal,
    cleared: cleared ?? s.cleared,
    points: points ?? s.points,
    elapsed: s.elapsed,
    lastClearAt: lastClearAt ?? s.lastClearAt,
    lastPlacedAt: s.lastPlacedAt,
  );
}
