import '../../core/game_event.dart';
import '../../geometry/hex_geometry.dart';
import '../../pieces/piece.dart';
import '../../pieces/tile_color.dart';
import '../../scoring/scoring_policy.dart';
import 'hexa_lines_rules.dart';

/// The UC-002 prototype catalog. Each piece is connected and includes its anchor.
final linesCatalog = List<Piece<TileColor>>.unmodifiable([
  for (final (color, offsets) in const [
    (TileColor.red, [HexCoord(0, 0)]),
    (TileColor.blue, [HexCoord(0, 0), HexCoord(1, 0)]),
    (TileColor.green, [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0)]),
    (TileColor.yellow, [HexCoord(0, 0), HexCoord(1, 0), HexCoord(0, 1)]),
    (
      TileColor.purple,
      [HexCoord(0, 0), HexCoord(1, 0), HexCoord(2, 0), HexCoord(1, 1)],
    ),
    (
      TileColor.blue,
      [
        HexCoord(0, 0),
        HexCoord(1, 0),
        HexCoord(2, 0),
        HexCoord(2, -1),
        HexCoord(3, -1),
      ],
    ),
  ])
    Piece({for (final offset in offsets) offset: color}),
]);

/// Score each removed cell once, including intersections.
final class LinesScoring implements IScoringPolicy<LinesState> {
  const LinesScoring();

  @override
  int pointsFor(LinesState before, LinesState after, List<GameEvent> events) {
    final placed = events.whereType<PiecePlaced>().first.cells;
    final cleared = events.whereType<LinesCleared>().firstOrNull?.count ?? 0;
    final removedCells =
        before.board.cells.length + placed - after.board.cells.length;
    final lineBonus = cleared == 0
        ? 0
        : removedCells * 10 * _combo(cleared - 1);
    final streakBonus = switch (after.streak) {
      4 => 2,
      5 => 4,
      >= 6 => 5,
      _ => 1,
    };
    return ((placed * 10 + lineBonus) * streakBonus).round();
  }

  double _combo(int extraLines) {
    var multiplier = 1.0;
    for (var i = 0; i < extraLines; i++) {
      multiplier *= 1.5;
    }
    return multiplier;
  }
}
