import 'package:hexa_engine/hexa_engine.dart';

const center = HexCoord(0, 0);

/// Named starting positions for UC-002. All use the assessed radius-four board.
abstract final class LinesPositions {
  static final _shape = HexagonShape(4);

  static Piece<TileColor> single(TileColor color) => Piece({center: color});

  static LinesState withDomino({Map<HexCoord, TileColor> occupied = const {}}) {
    return LinesState(
      random: SeededRandom(42),
      board: HexBoard(_shape, occupied),
      tray: [
        Piece({center: TileColor.red, const HexCoord(1, 0): TileColor.blue}),
        single(TileColor.green),
        null,
      ],
      streak: 3,
    );
  }

  static LinesState oneCellFromCross() {
    final cells = {
      for (final coord in _shape.cells)
        if (coord != center && (coord.q == 0 || coord.r == 0))
          coord: TileColor.blue,
      const HexCoord(1, -1): TileColor.yellow,
    };
    return LinesState(
      random: SeededRandom(42),
      board: HexBoard(_shape, cells),
      tray: [single(TileColor.red), single(TileColor.green), null],
      streak: 3,
    );
  }

  static LinesState withIsolatedGaps({bool allowVerticalPair = false}) {
    // This three-colouring leaves isolated holes along every board axis.
    final gaps = {
      for (final coord in _shape.cells)
        if ((coord.q - coord.r) % 3 == 0) coord,
    };
    if (allowVerticalPair) {
      gaps.add(const HexCoord(0, 1));
      gaps.remove(const HexCoord(1, 1));
    }
    return LinesState(
      random: SeededRandom(42),
      board: HexBoard(_shape, {
        for (final coord in _shape.cells)
          if (!gaps.contains(coord)) coord: TileColor.blue,
      }),
      tray: [
        single(TileColor.red),
        Piece({center: TileColor.green, const HexCoord(1, 0): TileColor.green}),
        null,
      ],
    );
  }

  static List<Piece<TileColor>> catalog() => [
    single(TileColor.red),
    single(TileColor.green),
    single(TileColor.blue),
  ];

  static LinesState lastTrayPiece() => LinesState(
    random: SeededRandom(42),
    board: HexBoard<TileColor>(_shape),
    tray: [null, single(TileColor.red), null],
    streak: 2,
  );
}
