import 'package:test/test.dart';

import 'testing_api/public_api_testing_api.dart';

void main() {
  group('NFR-008 Public entry point of hexa_engine', () {
    // NFR-008: other layers reach the generator and the piece source through
    // package:hexa_engine/hexa_engine.dart.
    test(
      'should_offer_the_generator_and_piece_source_when_importing_the_package',
      () {
        // Arrange
        final api = PublicApiTestApi();

        // Act
        api.whenAPieceIsDealtThroughThePackageEntryPoint();

        // Assert
        api.thenThePieceComesFromTheCatalog();
      },
    );

    // FR-003, NFR-001: other layers reach the generic engine, its events,
    // pieces and scoring through package:hexa_engine/hexa_engine.dart.
    test(
      'should_offer_the_engine_pieces_and_scoring_when_importing_the_package',
      () {
        // Arrange
        final api = PublicApiTestApi();

        // Act
        api.whenATurnIsPlayedThroughThePackageEntryPoint();

        // Assert
        api.thenTheTurnIsScoredWithTheBonus().thenEveryEngineTypeIsReachable();
      },
    );
  });
}
