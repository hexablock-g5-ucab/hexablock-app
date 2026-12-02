import '../board/hex_board.dart';
import '../geometry/hex_geometry.dart';

/// Contract for board cells that can combine when sliding against another
/// matching cell.
abstract interface class Mergeable<T extends Mergeable<T>> {
  /// Whether this cell can merge with [other] during a slide.
  bool canMergeWith(T other);

  /// Produces the combined cell resulting from merging this cell with [other].
  T mergeWith(T other);
}

/// Immutable outcome of applying [SlideMergeResolver.slide] to a board.
class SlideResult<T extends Mergeable<T>> {
  final HexBoard<T> board;
  final int mergedValue;
  final int mergeCount;
  final bool changed;

  const SlideResult({
    required this.board,
    required this.mergedValue,
    required this.mergeCount,
    required this.changed,
  });

  @override
  bool operator ==(Object other) =>
      other is SlideResult<T> &&
      board == other.board &&
      mergedValue == other.mergedValue &&
      mergeCount == other.mergeCount &&
      changed == other.changed;

  @override
  int get hashCode => Object.hash(board, mergedValue, mergeCount, changed);
}

/// Shifts and merges [Mergeable] cells along a [HexDirection] on a [HexBoard].
class SlideMergeResolver<T extends Mergeable<T>> {
  final int Function(T value)? valueOf;

  const SlideMergeResolver({this.valueOf});

  /// Slides every cell toward the edge in [direction], merging each colliding
  /// compatible pair at most once per turn.
  SlideResult<T> slide(HexBoard<T> board, HexDirection direction) {
    var result = board;
    var mergedValue = 0;
    var mergeCount = 0;
    final mergedAt = <HexCoord>{};

    final coords = board.shape.cells.toList()
      ..sort((a, b) {
        final aProjection = a.q * direction.delta.q + a.r * direction.delta.r;
        final bProjection = b.q * direction.delta.q + b.r * direction.delta.r;
        return bProjection.compareTo(aProjection);
      });

    for (final start in coords) {
      var current = start;
      while (result[current] != null) {
        final next = current.neighbor(direction);
        if (!board.shape.contains(next)) {
          break;
        }

        final moving = result[current]!;
        final occupying = result[next];
        if (occupying == null) {
          result = result.remove(current).put(next, moving);
          current = next;
          continue;
        }

        if (!mergedAt.contains(next) && moving.canMergeWith(occupying)) {
          final merged = moving.mergeWith(occupying);
          result = result.remove(current).put(next, merged);
          mergedAt.add(next);
          mergeCount++;
          mergedValue += valueOf?.call(merged) ?? 0;
        }
        break;
      }
    }

    final changed = result != board;
    return SlideResult<T>(
      board: result,
      mergedValue: changed ? mergedValue : 0,
      mergeCount: mergeCount,
      changed: changed,
    );
  }
}
