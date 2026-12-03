import '../../core/mergeable.dart';
import '../../geometry/hex_geometry.dart';

/// Immutable power-of-two tile (`>= 2`) for Hexa Merge.
final class MergeTile implements Mergeable<MergeTile> {
  /// Throws an [ArgumentError] when [value] is not a power of two `>= 2`.
  MergeTile(this.value) {
    if (!isValidValue(value)) {
      throw ArgumentError.value(value, 'value', 'must be a power of two >= 2');
    }
  }

  final int value;

  static bool isValidValue(int value) =>
      value >= 2 && (value & (value - 1)) == 0;

  @override
  bool canMergeWith(MergeTile other) => value == other.value;

  @override
  MergeTile mergeWith(MergeTile other) {
    if (!canMergeWith(other)) {
      throw ArgumentError.value(
        other.value,
        'other',
        'cannot merge $value with ${other.value}',
      );
    }
    return MergeTile(value * 2);
  }

  @override
  bool operator ==(Object other) => other is MergeTile && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'MergeTile($value)';
}

/// Player move sliding all tiles toward [direction].
final class Slide {
  const Slide(this.direction);

  final HexDirection direction;

  @override
  bool operator ==(Object other) =>
      other is Slide && other.direction == direction;

  @override
  int get hashCode => direction.hashCode;

  @override
  String toString() => 'Slide(${direction.name})';
}
