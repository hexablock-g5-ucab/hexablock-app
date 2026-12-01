import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/piece_catalog_mother.dart';

/// Scenarios for the seeded piece source (NFR-008).
class PieceSourceTestApi {
  /// Allowed distance between a piece's share and an even share. With 3,000
  /// pieces this is more than four standard deviations.
  static const double _shareTolerance = 0.03;

  late IPieceSource<String> _source;
  late IPieceSource<String> _otherSource;
  late IRandom _random;
  late IRandom _otherRandom;
  late List<String> _catalog;
  final List<String> _dealt = [];
  final List<String> _otherDealt = [];
  ArgumentError? _rejection;

  PieceSourceTestApi givenTwoSourcesWhoseGeneratorsShareASeed() {
    _source = SeededRandomPieceSource(PieceCatalogMother.threePieces());
    _otherSource = SeededRandomPieceSource(PieceCatalogMother.threePieces());
    _random = SeededRandom(PieceCatalogMother.seed());
    _otherRandom = SeededRandom(PieceCatalogMother.seed());
    return this;
  }

  PieceSourceTestApi givenASourceOfThreePieces() =>
      _givenASourceOf(PieceCatalogMother.threePieces());

  PieceSourceTestApi givenASourceOfOnePiece() =>
      _givenASourceOf(PieceCatalogMother.onePiece());

  /// The caller replaces every item of its own list after building the source.
  PieceSourceTestApi givenASourceWhoseCallerLaterChangesItsList() {
    final callerList = PieceCatalogMother.threePieces();
    _givenASourceOf(callerList);
    callerList
      ..clear()
      ..add(PieceCatalogMother.intruder());
    return this;
  }

  PieceSourceTestApi whenItDealsManyPieces() {
    _dealt.addAll(_deal(_source, _random));
    return this;
  }

  PieceSourceTestApi whenBothDealManyPieces() {
    _dealt.addAll(_deal(_source, _random));
    _otherDealt.addAll(_deal(_otherSource, _otherRandom));
    return this;
  }

  PieceSourceTestApi whenBuiltFromAnEmptyCatalog() {
    try {
      _source = SeededRandomPieceSource(PieceCatalogMother.empty());
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }

  PieceSourceTestApi thenBothDealTheSamePieces() {
    expect(_dealt, hasLength(PieceCatalogMother.manyPieces()));
    expect(_otherDealt, _dealt);
    return this;
  }

  PieceSourceTestApi thenEachPieceIsDealtAboutEvenly() {
    expect(_dealt, hasLength(PieceCatalogMother.manyPieces()));
    for (final piece in _catalog) {
      final share = _dealt.where((p) => p == piece).length / _dealt.length;
      expect(
        share,
        closeTo(1 / _catalog.length, _shareTolerance),
        reason: piece,
      );
    }
    return this;
  }

  PieceSourceTestApi thenOnlyTheOriginalPiecesAreDealt() {
    expect(_dealt, hasLength(PieceCatalogMother.manyPieces()));
    expect(_dealt.toSet(), PieceCatalogMother.threePieces().toSet());
    return this;
  }

  PieceSourceTestApi thenOnlyThatPieceIsDealt() {
    expect(_dealt, hasLength(PieceCatalogMother.manyPieces()));
    expect(_dealt, everyElement(PieceCatalogMother.onePiece().single));
    return this;
  }

  PieceSourceTestApi thenTheSourceIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_rejection?.name, 'catalog');
    return this;
  }

  PieceSourceTestApi _givenASourceOf(List<String> catalog) {
    _catalog = List.of(catalog);
    _source = SeededRandomPieceSource(catalog);
    _random = SeededRandom(PieceCatalogMother.seed());
    return this;
  }

  List<String> _deal(IPieceSource<String> source, IRandom random) => [
    for (var i = 0; i < PieceCatalogMother.manyPieces(); i++)
      source.next(random),
  ];
}
