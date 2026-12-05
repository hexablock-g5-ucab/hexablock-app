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

    // FR-011, FR-012: other layers reach undo and progress through
    // package:hexa_engine/hexa_engine.dart.
    test('should_offer_undo_and_progress_when_importing_the_package', () {
      // Arrange
      final api = PublicApiTestApi();

      // Act
      api.whenATurnIsUndoneAndAGameRecordedThroughTheEntryPoint();

      // Assert
      api
          .thenTheTurnIsUndoneAndTheGameRecorded()
          .thenEveryUndoAndProgressTypeIsReachable();
    });
    // FR-005 / UC-001: merge resolver and mergeable contract are exported.
    test('should_offer_slide_merge_resolver_when_importing_the_package', () {
      // Arrange
      final api = PublicApiTestApi();

      // Act
      api.whenSlidingThroughThePackageEntryPoint();

      // Assert
      api.thenTheSlideMergedOnce();
    });

    // FR-004 / FR-007: shared TileColor palette is exported for Lines and Sort.
    test('should_offer_five_tile_colors_when_importing_the_package', () {
      // Arrange
      final api = PublicApiTestApi();

      // Act
      api.whenReadingTileColorsThroughThePackageEntryPoint();

      // Assert
      api.thenAllFiveTileColorsAreExposed();
    });

    // FR-007 / FR-018: ILevelBuilder contract is exported from core.
    test('should_offer_level_builder_contract_when_importing_the_package', () {
      // Arrange
      final api = PublicApiTestApi();

      // Act
      api.whenBuildingLevelThroughThePackageEntryPoint();

      // Assert
      api.thenTheBuilderProducesTheSetup();
    });

    // NFR-004: GameSetup and GameVariantFactory are exported from the package.
    test(
      'should_offer_setup_and_variant_factory_when_importing_the_package',
      () {
        // Arrange
        final api = PublicApiTestApi();

        // Act
        api.whenAssemblingLinesThroughThePackageEntryPoint();

        // Assert
        api.thenTheFactoryProducesInitialLinesState();
      },
    );

    // FR-002 / FR-012: LevelProgress is exported from hexa_engine.
    test('should_offer_level_progress_when_importing_the_package', () {
      // Arrange
      final api = PublicApiTestApi();

      // Act
      api.whenRecordingSortVictoryThroughThePackageEntryPoint();

      // Assert
      api.thenSortTwoWasUnlockedThroughEntryPoint();
    });

    // UC-001 / FR-005 / FR-011: Hexa Merge domain rules, factory and undo engine are exported.
    test('should_offer_hexa_merge_variant_when_importing_the_package', () {
      // Arrange
      final api = PublicApiTestApi();

      // Act
      api.whenPlayingMergeTurnThroughThePackageEntryPoint();

      // Assert
      api.thenMergeTurnScoredAndStayedOngoing();
    });

    // RULES.md §2 / NFR-008: Hexa Sort domain types, builder and factory are exported.
    test(
      'should_offer_sort_domain_builder_and_factory_when_importing_the_package',
      () {
        // Arrange
        final api = PublicApiTestApi();

        // Act
        api.whenAssemblingSortThroughThePackageEntryPoint();

        // Assert
        api.thenEverySortDomainTypeIsReachable();
      },
    );
  });
}
