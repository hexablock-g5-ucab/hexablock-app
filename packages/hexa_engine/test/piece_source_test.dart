import 'package:test/test.dart';

import 'testing_api/piece_source_testing_api.dart';

void main() {
  group('NFR-008 Seeded piece source', () {
    // NFR-008: the generator alone decides the pieces.
    test('should_deal_the_same_pieces_when_the_generators_share_a_seed', () {
      // Arrange
      final pieces = PieceSourceTestApi()
          .givenTwoSourcesWhoseGeneratorsShareASeed();

      // Act
      pieces.whenBothDealManyPieces();

      // Assert
      pieces.thenBothDealTheSamePieces();
    });

    // NFR-008: every piece of the catalog is equally likely.
    test('should_deal_every_piece_about_evenly_when_dealing_many', () {
      // Arrange
      final pieces = PieceSourceTestApi().givenASourceOfThreePieces();

      // Act
      pieces.whenItDealsManyPieces();

      // Assert
      pieces.thenEachPieceIsDealtAboutEvenly();
    });

    // NFR-008: a single-piece catalog (boundary).
    test('should_always_deal_the_only_piece_when_the_catalog_has_one', () {
      // Arrange
      final pieces = PieceSourceTestApi().givenASourceOfOnePiece();

      // Act
      pieces.whenItDealsManyPieces();

      // Assert
      pieces.thenOnlyThatPieceIsDealt();
    });

    // NFR-008: the catalog is fixed when the source is built.
    test('should_keep_dealing_from_the_original_catalog_when_the_caller_changes_its_list', () {
      // Arrange
      final pieces = PieceSourceTestApi()
          .givenASourceWhoseCallerLaterChangesItsList();

      // Act
      pieces.whenItDealsManyPieces();

      // Assert
      pieces.thenOnlyTheOriginalPiecesAreDealt();
    });

    // NFR-008: a source with nothing to deal is rejected.
    test('should_reject_the_source_when_the_catalog_is_empty', () {
      // Arrange
      final pieces = PieceSourceTestApi();

      // Act
      pieces.whenBuiltFromAnEmptyCatalog();

      // Assert
      pieces.thenTheSourceIsRejected();
    });
  });
}
