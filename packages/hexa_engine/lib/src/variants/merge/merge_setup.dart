import '../../core/game_rules.dart';
import '../../core/game_setup.dart';
import '../../core/ids.dart';
import '../../core/random.dart';
import '../../core/undoable_game_engine.dart';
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

/// Undo-capable engine enforcing Hexa Merge's per-match budget (`3` undos
/// maximum, unlocked only from `5` accepted moves onward, tracked outside
/// [MergeState] snapshots per `RULES.md` §4).
final class MergeUndoEngine
    extends UndoableGameEngine<MergeTile, Slide, MergeState> {
  MergeUndoEngine({
    required super.rules,
    required super.scoring,
    required super.initialState,
    super.initialScore,
    this.maxUndos = defaultMaxUndos,
    this.minMovesForUndo = defaultMinMovesForUndo,
  }) : super(historyCapacity: 1) {
    if (maxUndos < 0) {
      throw ArgumentError.value(maxUndos, 'maxUndos', 'must not be negative');
    }
    if (minMovesForUndo < 0) {
      throw ArgumentError.value(
        minMovesForUndo,
        'minMovesForUndo',
        'must not be negative',
      );
    }
  }

  static const int defaultMaxUndos = 3;
  static const int defaultMinMovesForUndo = 5;

  final int maxUndos;
  final int minMovesForUndo;

  int _undosUsed = 0;

  int get acceptedMoves => turn;

  int get undosUsed => _undosUsed;

  int get undosRemaining => maxUndos - _undosUsed;

  @override
  bool get canUndo =>
      super.canUndo && _undosUsed < maxUndos && turn >= minMovesForUndo;

  @override
  bool undo() {
    if (!canUndo) {
      return false;
    }
    final undone = super.undo();
    if (undone) {
      _undosUsed += 1;
    }
    return undone;
  }
}
