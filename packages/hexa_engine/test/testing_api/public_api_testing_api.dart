// Imports only the package entry point: if a type is not exported, this
// file does not compile.
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/piece_catalog_mother.dart';

/// Scenario that reaches the generator and the piece source through the
/// public entry point of `hexa_engine`.
class PublicApiTestApi {
  late String _dealt;

  PublicApiTestApi whenAPieceIsDealtThroughThePackageEntryPoint() {
    final IRandom random = SeededRandom(PieceCatalogMother.seed());
    final IPieceSource<String> source = SeededRandomPieceSource(
      PieceCatalogMother.threePieces(),
    );
    _dealt = source.next(random);
    return this;
  }

  PublicApiTestApi thenThePieceComesFromTheCatalog() {
    expect(PieceCatalogMother.threePieces(), contains(_dealt));
    return this;
  }
}
