import '../../board/hex_board.dart';
import '../../core/game_event.dart';
import '../../core/game_rules.dart';
import '../../core/game_setup.dart';
import '../../core/ids.dart';
import '../../core/random.dart';
import '../../core/variant_factory.dart';
import '../../geometry/hex_geometry.dart';
import '../../pieces/piece.dart';
import '../../pieces/piece_source.dart';
import '../../pieces/tile_color.dart';
import '../../progress/high_score_progress.dart';
import '../../progress/progress_model.dart';
import '../../scoring/scoring_policy.dart';
import 'hexa_lines_rules.dart';

/// Standard 1–5 cell connected polyhex catalog with equal draw probability.
final class PolyhexCatalog {
  const PolyhexCatalog._();

  static final List<Piece<TileColor>> pieces =
      List<Piece<TileColor>>.unmodifiable([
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
            TileColor.red,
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
}

/// Alias kept for existing UC-002 prototype callers.
List<Piece<TileColor>> get linesCatalog => PolyhexCatalog.pieces;

/// Base scoring policy for Hexa Lines: awards [_perCell] points per placed cell
/// and per distinct cleared cell, multiplying the clearing bonus by
/// [_comboFactor] for each extra line cleared in the same turn.
final class LinesComboScoring implements IScoringPolicy<LinesState> {
  const LinesComboScoring({this._perCell = 10, this._comboFactor = 1.5});

  final int _perCell;
  final double _comboFactor;

  double rawPointsFor(
    LinesState before,
    LinesState after,
    List<GameEvent> events,
  ) {
    final placed = events.whereType<PiecePlaced>().first.cells;
    final cleared = events.whereType<LinesCleared>().firstOrNull?.count ?? 0;
    final removedCells =
        before.board.cells.length + placed - after.board.cells.length;
    final lineBonus = cleared == 0
        ? 0.0
        : removedCells * _perCell * _combo(cleared - 1);
    return placed * _perCell + lineBonus;
  }

  @override
  int pointsFor(LinesState before, LinesState after, List<GameEvent> events) =>
      rawPointsFor(before, after, events).round();

  double _combo(int extraLines) {
    var multiplier = 1.0;
    for (var i = 0; i < extraLines; i++) {
      multiplier *= _comboFactor;
    }
    return multiplier;
  }
}

/// Decorator over [IScoringPolicy] that applies the consecutive clearing streak
/// multiplier (turn 4: ×2, turn 5: ×4, turn 6+: ×5) and rounds once at the end.
final class LinesStreakBonus implements IScoringPolicy<LinesState> {
  const LinesStreakBonus([this._inner = const LinesComboScoring()]);

  final IScoringPolicy<LinesState> _inner;

  @override
  int pointsFor(LinesState before, LinesState after, List<GameEvent> events) {
    final factor = switch (after.streak) {
      4 => 2,
      5 => 4,
      >= 6 => 5,
      _ => 1,
    };
    final inner = _inner;
    if (inner is LinesComboScoring) {
      return (inner.rawPointsFor(before, after, events) * factor).round();
    }
    return _inner.pointsFor(before, after, events) * factor;
  }
}

/// Convenience alias delegating to [LinesStreakBonus] wrapping [LinesComboScoring].
final class LinesScoring extends LinesStreakBonus {
  const LinesScoring() : super(const LinesComboScoring());
}

/// Abstract Factory implementation for the `hexa-lines` variant.
final class HexaLinesFactory
    implements
        GameVariantFactory<
          TileColor,
          PlacePiece,
          LinesState,
          Piece<TileColor>
        > {
  const HexaLinesFactory({this._catalog});

  static const GameId gameId = GameId('hexa-lines');

  final List<Piece<TileColor>>? _catalog;

  @override
  GameId get id => gameId;

  @override
  BoardShape createBoardShape(GameSetup setup) =>
      HexagonShape(setup.boardRadius);

  @override
  IPieceSource<Piece<TileColor>> createPieceSource(GameSetup setup) =>
      SeededRandomPieceSource(_catalog ?? PolyhexCatalog.pieces);

  @override
  IGameRules<TileColor, PlacePiece, LinesState> createRules(GameSetup setup) =>
      HexaLinesRules(createPieceSource(setup));

  @override
  IScoringPolicy<LinesState> createScoring(GameSetup setup) =>
      const LinesStreakBonus(LinesComboScoring());

  @override
  IProgressModel createProgressModel() => HighScoreProgress();

  @override
  LinesState createInitialState(GameSetup setup) {
    final source = createPieceSource(setup);
    final random = SeededRandom(setup.seed);
    return LinesState(
      board: HexBoard<TileColor>(createBoardShape(setup)),
      random: random,
      tray: List.generate(3, (_) => source.next(random)),
    );
  }
}
