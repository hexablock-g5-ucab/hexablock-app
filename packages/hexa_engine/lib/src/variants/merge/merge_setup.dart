import '../../core/game_rules.dart';
import '../../core/game_setup.dart';
import '../../core/ids.dart';
import '../../core/random.dart';
import '../../core/variant_factory.dart';
import '../../geometry/hex_geometry.dart';
import '../../pieces/piece_source.dart';
import '../../progress/high_score_progress.dart';
import '../../progress/progress_model.dart';
import '../../scoring/scoring_policy.dart';
import 'hexa_merge_rules.dart';
import 'merge_spawner.dart';
import 'merge_tile.dart';

/// Variant factory assembling pure-Dart `hexa-merge` games from a [GameSetup].
final class HexaMergeFactory
    implements GameVariantFactory<MergeTile, Slide, MergeState, MergeTile> {
  const HexaMergeFactory({this._spawner});

  static const GameId gameId = GameId('hexa-merge');
  static const int defaultBoardRadius = 2;
  static const int defaultTarget = 2048;

  final IMergeTileSource? _spawner;

  @override
  GameId get id => gameId;

  @override
  BoardShape createBoardShape(GameSetup setup) {
    if (setup.boardRadius < 1) {
      throw ArgumentError.value(
        setup.boardRadius,
        'boardRadius',
        'must be at least 1',
      );
    }
    return HexagonShape(setup.boardRadius);
  }

  @override
  IPieceSource<MergeTile> createPieceSource(GameSetup setup) =>
      _spawner ?? TileSpawner();

  @override
  IGameRules<MergeTile, Slide, MergeState> createRules(GameSetup setup) =>
      HexaMergeRules(spawner: _spawner ?? TileSpawner());

  @override
  IScoringPolicy<MergeState> createScoring(GameSetup setup) =>
      const MergeSumScoring();

  @override
  IProgressModel createProgressModel() => HighScoreProgress();

  @override
  MergeState createInitialState(GameSetup setup) {
    final target = _targetOf(setup);
    createBoardShape(setup);
    return MergeState.initial(
      random: SeededRandom(setup.seed),
      boardRadius: setup.boardRadius,
      target: target,
      spawner: _spawner ?? TileSpawner(),
    );
  }

  static int _targetOf(GameSetup setup) {
    final raw = setup.spec['target'];
    if (raw == null) return defaultTarget;
    if (raw is! int || !MergeTile.isValidValue(raw)) {
      throw ArgumentError.value(
        raw,
        'setup.spec["target"]',
        'must be a power of two >= 2',
      );
    }
    return raw;
  }
}
