import '../core/random.dart';

/// Deals the pieces a variant places. It draws from the generator of the
/// game state, so dealing is reproducible and undone with that state.
abstract interface class IPieceSource<TPiece> {
  TPiece next(IRandom rng);
}

/// Deals every piece of a fixed catalog with the same probability.
class SeededRandomPieceSource<TPiece> implements IPieceSource<TPiece> {
  /// Copies [catalog], so later changes to the caller's list do not affect
  /// the source. Throws an [ArgumentError] when [catalog] is empty.
  SeededRandomPieceSource(List<TPiece> catalog)
    : _catalog = List<TPiece>.unmodifiable(catalog) {
    if (_catalog.isEmpty) {
      throw ArgumentError.value(catalog, 'catalog', 'must not be empty');
    }
  }

  final List<TPiece> _catalog;

  @override
  TPiece next(IRandom rng) => _catalog[rng.nextInt(_catalog.length)];
}
