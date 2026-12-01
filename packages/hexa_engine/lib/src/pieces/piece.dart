import '../geometry/hex_geometry.dart';

/// A shape of cells relative to its own origin, such as a Lines piece. It is
/// immutable, so a snapshot that holds it stays valid.
class Piece<TCell extends Object> {
  /// Copies [offsets], so later changes to the caller's map do not affect the
  /// piece. Throws an [ArgumentError] when [offsets] is empty.
  Piece(Map<HexCoord, TCell> offsets)
    : _offsets = Map<HexCoord, TCell>.unmodifiable(offsets) {
    if (_offsets.isEmpty) {
      throw ArgumentError.value(offsets, 'offsets', 'must not be empty');
    }
  }

  final Map<HexCoord, TCell> _offsets;

  /// The piece turned [steps] times 60 degrees around its origin. Any
  /// integer is accepted: negative steps turn the other way and multiples of
  /// six give an equal piece.
  Piece<TCell> rotated(int steps) => Piece<TCell>({
    for (final entry in _offsets.entries)
      entry.key.rotate60(steps % 6): entry.value,
  });

  /// The board cells the piece covers when its origin is at [anchor], as an
  /// unmodifiable map.
  Map<HexCoord, TCell> placedAt(HexCoord anchor) =>
      Map<HexCoord, TCell>.unmodifiable({
        for (final entry in _offsets.entries) anchor + entry.key: entry.value,
      });

  /// The number of cells.
  int get size => _offsets.length;

  @override
  bool operator ==(Object other) {
    if (other is! Piece<TCell> || other.size != size) {
      return false;
    }
    for (final entry in _offsets.entries) {
      if (other._offsets[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAllUnordered(
    _offsets.entries.map((entry) => Object.hash(entry.key, entry.value)),
  );

  @override
  String toString() => 'Piece($_offsets)';
}
