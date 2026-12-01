import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/piece_mother.dart';

/// Scenarios for a piece: placing it and turning it.
class PieceTestApi {
  late Piece<String> _piece;
  late Piece<String> _original;
  late Map<HexCoord, String> _sourceCells;
  Piece<String>? _turned;
  Map<HexCoord, String>? _placed;
  int? _size;
  bool? _equal;
  ArgumentError? _rejection;
  UnsupportedError? _refusedChange;

  PieceTestApi givenABar() {
    _piece = Piece<String>(PieceMother.barCells());
    _original = Piece<String>(PieceMother.barCells());
    return this;
  }

  PieceTestApi givenABarBuiltFromAMapTheCallerKeeps() {
    _sourceCells = PieceMother.barCells();
    _piece = Piece<String>(_sourceCells);
    return this;
  }

  PieceTestApi givenABarPlacedAtTheOrigin() {
    givenABar();
    _placed = _piece.placedAt(PieceMother.origin());
    return this;
  }

  PieceTestApi whenPlacedAtTheAnchor() {
    _placed = _piece.placedAt(PieceMother.anchor());
    return this;
  }

  PieceTestApi whenTurned(int steps) {
    _turned = _piece.rotated(steps);
    return this;
  }

  PieceTestApi whenComparedWithTheSameCellsInOtherColours() {
    _equal = _piece == Piece<String>(PieceMother.barCellsInOtherColours());
    return this;
  }

  PieceTestApi whenItsSizeIsAsked() {
    _size = _piece.size;
    return this;
  }

  PieceTestApi whenTheCallerChangesItsMap() {
    _sourceCells[PieceMother.extraCell()] = PieceMother.extraColour();
    _placed = _piece.placedAt(PieceMother.origin());
    return this;
  }

  PieceTestApi whenACellIsAddedToThePlacedCells() {
    try {
      _placed![PieceMother.extraCell()] = PieceMother.extraColour();
    } on UnsupportedError catch (error) {
      _refusedChange = error;
    }
    return this;
  }

  PieceTestApi whenCreatedWithNoCells() {
    try {
      _piece = Piece<String>(PieceMother.noCells());
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }

  PieceTestApi thenItCovers(Map<HexCoord, String> cells) {
    expect(_placed, cells);
    return this;
  }

  PieceTestApi thenTheTurnedPieceCovers(Map<HexCoord, String> cells) {
    expect(_turned!.placedAt(PieceMother.origin()), cells);
    return this;
  }

  PieceTestApi thenTheTurnedPieceEqualsTheOriginal() {
    expect(_turned, _original);
    expect(_turned.hashCode, _original.hashCode);
    return this;
  }

  PieceTestApi thenItsCellsAreUnchanged() {
    expect(_placed, PieceMother.barCells());
    return this;
  }

  PieceTestApi thenTheChangeIsRefused() {
    expect(_refusedChange, isA<UnsupportedError>());
    expect(_placed, PieceMother.barCells());
    return this;
  }

  PieceTestApi thenTheyDiffer() {
    expect(_equal, isFalse);
    return this;
  }

  PieceTestApi thenTheSizeIs(int size) {
    expect(_size, size);
    return this;
  }

  PieceTestApi thenThePieceIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_rejection?.name, 'offsets');
    return this;
  }
}
