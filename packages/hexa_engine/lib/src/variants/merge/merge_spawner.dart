import '../../core/random.dart';
import '../../pieces/piece_source.dart';
import 'merge_tile.dart';

/// Specialized piece source for Hexa Merge that adapts `4`-tile probability
/// to the highest tile present on the board.
abstract interface class IMergeTileSource implements IPieceSource<MergeTile> {
  IMergeTileSource withMaxTile(int maxTile);
}

/// Spawns `2` or `4` tiles using `pFour = min(0.40, 0.10 + 0.05 * max(0, log2(max) - 2))`.
final class TileSpawner implements IMergeTileSource {
  /// Throws an [ArgumentError] when [pFour] is `NaN` or outside `[0.0, 1.0]`.
  TileSpawner({this.pFour = initialPFour}) {
    if (pFour.isNaN || pFour < 0.0 || pFour > 1.0) {
      throw ArgumentError.value(pFour, 'pFour', 'must be between 0.0 and 1.0');
    }
  }

  static const double initialPFour = 0.10;
  static const double maxPFour = 0.40;

  final double pFour;

  /// Computes `pFour` in exact 5% integer steps from `0.10` (<=4) to `0.40` (256+).
  static double probabilityForMaxTile(int maxTile) {
    if (maxTile < 8) return initialPFour;
    final exp = maxTile.bitLength - 1;
    final steps = exp - 2;
    final percent = (10 + 5 * steps).clamp(10, 40);
    return percent / 100.0;
  }

  @override
  IMergeTileSource withMaxTile(int maxTile) =>
      TileSpawner(pFour: probabilityForMaxTile(maxTile));

  @override
  MergeTile next(IRandom random) =>
      random.nextDouble() < pFour ? MergeTile(4) : MergeTile(2);
}
