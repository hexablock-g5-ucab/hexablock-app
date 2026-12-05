import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Deterministic [GameSetup] and spawner fixtures for Hexa Merge widget tests.
class MergeUiMother {
  static const int fixedSeed = 42;
  static const int pairOnRowSeed = 1;

  static GameSetup standardSetup({int seed = fixedSeed}) =>
      GameSetup(seed: seed, boardRadius: HexaMergeFactory.defaultBoardRadius);

  static GameSetup quickTargetSetup({int target = 4}) => GameSetup(
    seed: pairOnRowSeed,
    boardRadius: HexaMergeFactory.defaultBoardRadius,
    spec: {'target': target},
  );

  static GameSetup distinctDefeatSetup() =>
      GameSetup(seed: fixedSeed, boardRadius: 1, spec: const {'target': 2048});

  static HexaMergeFactory constantTwosFactory() =>
      HexaMergeFactory(spawner: _RepeatingTileSource(MergeTile(2)));

  static HexaMergeFactory distinctTilesFactory() => HexaMergeFactory(
    spawner: _SequentialTileSource(const [2, 4, 8, 16, 32, 64, 128]),
  );
}

final class _RepeatingTileSource implements IMergeTileSource {
  _RepeatingTileSource(this._tile);

  final MergeTile _tile;

  @override
  IMergeTileSource withMaxTile(int maxTile) => this;

  @override
  MergeTile next(IRandom random) => _tile;
}

final class _SequentialTileSource implements IMergeTileSource {
  _SequentialTileSource(this._values);

  final List<int> _values;
  int _index = 0;

  @override
  IMergeTileSource withMaxTile(int maxTile) => this;

  @override
  MergeTile next(IRandom random) {
    final value = _values[_index % _values.length];
    _index += 1;
    return MergeTile(value);
  }
}

/// Deterministic [IClock] fake without platform timers.
final class MergeFakeClock implements IClock {
  MergeFakeClock([this._elapsed = Duration.zero]);

  Duration _elapsed;

  void advance(Duration delta) {
    _elapsed += delta;
  }

  @override
  Duration elapsed() => _elapsed;
}
