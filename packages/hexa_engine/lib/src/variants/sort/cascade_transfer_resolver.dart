import 'dart:collection';
import 'dart:math' as math;

import '../../board/hex_board.dart';
import '../../core/game_event.dart';
import '../../geometry/hex_geometry.dart';
import 'color_stack.dart';
import 'hexa_sort_rules.dart';

/// Directed transfer between two adjacent stack coordinates.
final class Transfer {
  const Transfer({required this.from, required this.to});

  final HexCoord from;
  final HexCoord to;
}

/// Strategy deciding transfer direction when adjacent stacks have equal top runs.
abstract interface class ITransferDirectionPolicy {
  Transfer onTie(HexCoord current, HexCoord neighbor, HexCoord placedAt);
}

/// Existing stack transfers into [placedAt]; in later cascade steps the
/// clockwise neighbor transfers into [current].
final class ExistingToPlacedPolicy implements ITransferDirectionPolicy {
  const ExistingToPlacedPolicy();

  @override
  Transfer onTie(HexCoord current, HexCoord neighbor, HexCoord placedAt) =>
      neighbor == placedAt
      ? Transfer(from: current, to: neighbor)
      : Transfer(from: neighbor, to: current);
}

/// Output of resolving a cascade from a placed stack coordinate.
final class CascadeResult {
  CascadeResult({
    required this.board,
    required List<GameEvent> events,
    required List<ColorStack> clearedStacks,
  }) : events = List<GameEvent>.unmodifiable(events),
       clearedStacks = List<ColorStack>.unmodifiable(clearedStacks);

  final HexBoard<ColorStack> board;
  final List<GameEvent> events;
  final List<ColorStack> clearedStacks;
}

/// Resolves clockwise matching transfers and 10-chip stack clears via FIFO queue.
final class CascadeTransferResolver {
  CascadeTransferResolver({
    this._direction = const ExistingToPlacedPolicy(),
    int clearAt = 10,
  }) : _clearAt = clearAt {
    if (clearAt < 2) {
      throw ArgumentError.value(clearAt, 'clearAt', 'must be at least 2');
    }
  }

  /// Explicit clockwise scan starting from `northEast` (`RULES.md` §2).
  static const List<HexDirection> clockwiseOrder = [
    HexDirection.northEast,
    HexDirection.east,
    HexDirection.southEast,
    HexDirection.southWest,
    HexDirection.west,
    HexDirection.northWest,
  ];

  final ITransferDirectionPolicy _direction;
  final int _clearAt;

  CascadeResult resolve(HexBoard<ColorStack> initialBoard, HexCoord placedAt) {
    var board = initialBoard;
    final events = <GameEvent>[];
    final clearedStacks = <ColorStack>[];
    final queue = Queue<HexCoord>()..add(placedAt);
    final queued = <HexCoord>{placedAt};

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      queued.remove(current);
      for (final dir in clockwiseOrder) {
        final currentStack = board[current];
        if (currentStack == null) break;
        final neighbor = current.neighbor(dir);
        if (!board.shape.contains(neighbor)) continue;
        final neighborStack = board[neighbor];
        if (neighborStack == null ||
            neighborStack.topColor != currentStack.topColor) {
          continue;
        }
        final transfer = _resolveDirection(
          current,
          currentStack,
          neighbor,
          neighborStack,
          placedAt,
        );
        final fromStack = board[transfer.from]!;
        final toStack = board[transfer.to]!;
        final space = _clearAt - toStack.topRun;
        if (space <= 0) continue;
        final amount = math.min(fromStack.topRun, space);
        final (remaining, moved) = fromStack.takeTopRun(amount);
        final updatedTo = toStack.push(moved);
        board = remaining == null
            ? board.remove(transfer.from)
            : board.put(transfer.from, remaining);
        board = board.put(transfer.to, updatedTo);
        events.add(
          StackTransferred(
            from: transfer.from,
            to: transfer.to,
            color: currentStack.topColor,
            count: amount,
          ),
        );
        if (updatedTo.topRun >= _clearAt) {
          board = board.remove(transfer.to);
          clearedStacks.add(updatedTo);
          events.add(
            StackCompleted(
              coord: transfer.to,
              color: currentStack.topColor,
              chips: updatedTo.length,
            ),
          );
        } else if (queued.add(transfer.to)) {
          queue.add(transfer.to);
        }
        if (board[transfer.from] != null && queued.add(transfer.from)) {
          queue.add(transfer.from);
        }
        if (board[current]?.topColor != currentStack.topColor) break;
      }
    }
    return CascadeResult(
      board: board,
      events: events,
      clearedStacks: clearedStacks,
    );
  }

  Transfer _resolveDirection(
    HexCoord current,
    ColorStack currentStack,
    HexCoord neighbor,
    ColorStack neighborStack,
    HexCoord placedAt,
  ) {
    if (currentStack.topRun < neighborStack.topRun) {
      return Transfer(from: current, to: neighbor);
    }
    if (neighborStack.topRun < currentStack.topRun) {
      return Transfer(from: neighbor, to: current);
    }
    return _direction.onTie(current, neighbor, placedAt);
  }
}
