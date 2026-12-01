/// Test data for the piece source. Pieces are plain labels: the source is
/// generic over `TPiece`.
class PieceCatalogMother {
  /// A new list on every call, so a test may change it.
  static List<String> threePieces() => ['red', 'blue', 'green'];

  static List<String> onePiece() => ['red'];

  /// Invalid request input: a catalog with no pieces.
  static List<String> empty() => [];

  /// A piece that is not in [threePieces].
  static String intruder() => 'black';

  static int seed() => 42;

  /// Pieces dealt to check determinism and spread.
  static int manyPieces() => 3000;
}
