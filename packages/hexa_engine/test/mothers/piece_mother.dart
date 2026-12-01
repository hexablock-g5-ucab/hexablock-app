import 'package:hexa_engine/hexa_engine.dart';

/// Test data for pieces. Cells are colour labels: [Piece] is generic over
/// its cell type.
class PieceMother {
  /// A new map on every call, so a test may change it.
  static Map<HexCoord, String> barCells() => {
    const HexCoord(0, 0): 'red',
    const HexCoord(1, 0): 'blue',
  };

  /// The cells of [barCells] with the colours swapped.
  static Map<HexCoord, String> barCellsInOtherColours() => {
    const HexCoord(0, 0): 'blue',
    const HexCoord(1, 0): 'red',
  };

  /// Invalid request input: a piece with no cells.
  static Map<HexCoord, String> noCells() => {};

  static HexCoord anchor() => const HexCoord(2, -1);

  /// [barCells] placed at [anchor].
  static Map<HexCoord, String> barAtAnchor() => {
    const HexCoord(2, -1): 'red',
    const HexCoord(3, -1): 'blue',
  };

  /// [barCells] turned one step: east becomes south-east.
  static Map<HexCoord, String> barTurnedOneStep() => {
    const HexCoord(0, 0): 'red',
    const HexCoord(0, 1): 'blue',
  };

  /// [barCells] turned one step back: east becomes north-east.
  static Map<HexCoord, String> barTurnedOneStepBack() => {
    const HexCoord(0, 0): 'red',
    const HexCoord(1, -1): 'blue',
  };

  /// Step counts that are whole turns.
  static List<int> wholeTurns() => [0, 6, -6, 12];

  /// Step counts equivalent to one step.
  static List<int> sameAsOneStep() => [7, 13, -5];

  /// Step counts equivalent to one step back.
  static List<int> sameAsOneStepBack() => [-1, 5, 11];

  static HexCoord origin() => const HexCoord(0, 0);

  static HexCoord extraCell() => const HexCoord(-1, 0);

  static String extraColour() => 'green';

  static int barSize() => 2;
}
