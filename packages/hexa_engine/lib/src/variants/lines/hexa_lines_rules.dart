import '../../board/hex_board.dart';
import '../../board/game_state.dart';
import '../../core/game_rules.dart';
import '../../core/game_event.dart';
import '../../core/random.dart';
import '../../pieces/piece_source.dart';
import '../../geometry/hex_geometry.dart';
import '../../pieces/piece.dart';
import '../../pieces/tile_color.dart';
import 'line_clear_resolver.dart';

/// One selection from the three-slot tray. Rotation counts clockwise 60° steps.
final class PlacePiece {
  const PlacePiece({
    required this.trayIndex,
    required this.anchor,
    this.rotation = 0,
  });

  final int trayIndex;
  final HexCoord anchor;
  final int rotation;
}

final class LinesState implements GameState<TileColor> {
  LinesState({
    required this.board,
    required this.random,
    required List<Piece<TileColor>?> tray,
    this.streak = 0,
  }) : tray = List.unmodifiable(tray) {
    if (tray.length != 3) {
      throw ArgumentError.value(tray.length, 'tray.length', 'must equal three');
    }
    if (streak < 0) throw ArgumentError.value(streak, 'streak');
  }

  @override
  final IRandom random;
  @override
  final HexBoard<TileColor> board;
  final List<Piece<TileColor>?> tray;
  final int streak;
}

final class LinesCleared extends GameEvent {
  LinesCleared(List<Line> lines) : lines = List.unmodifiable(lines);
  final List<Line> lines;
  int get count => lines.length;
  Set<HexAxis> get axes => lines.map((line) => line.axis).toSet();
}

final class PiecePlaced extends GameEvent {
  PiecePlaced(this.cells);
  final int cells;
}

final class HexaLinesRules
    extends AbstractGameRules<TileColor, PlacePiece, LinesState> {
  HexaLinesRules(this._source);
  final IPieceSource<Piece<TileColor>> _source;
  static const _resolver = LineClearResolver();

  @override
  bool isValid(LinesState state, PlacePiece move) {
    if (move.trayIndex < 0 ||
        move.trayIndex >= state.tray.length ||
        move.rotation < 0 ||
        move.rotation > 5 ||
        !state.board.shape.contains(move.anchor)) {
      return false;
    }
    final piece = state.tray[move.trayIndex];
    return piece != null &&
        piece
            .rotated(move.rotation)
            .placedAt(move.anchor)
            .keys
            .every(state.board.isFree);
  }

  @override
  LinesState apply(LinesState state, PlacePiece move, List<GameEvent> events) {
    final cells = state.tray[move.trayIndex]!
        .rotated(move.rotation)
        .placedAt(move.anchor);
    events.add(PiecePlaced(cells.length));
    return LinesState(
      board: HexBoard(state.board.shape, {...state.board.cells, ...cells}),
      tray: state.tray.toList()..[move.trayIndex] = null,
      random: state.random.copy(),
      streak: state.streak,
    );
  }

  @override
  LinesState resolve(LinesState state, List<GameEvent> events) {
    final lines = _resolver.fullLines(state.board);
    if (lines.isNotEmpty) events.add(LinesCleared(lines));
    return LinesState(
      board: _resolver.clear(state.board, lines),
      tray: state.tray,
      random: state.random,
      streak: lines.isEmpty ? 0 : state.streak + 1,
    );
  }

  @override
  LinesState afterResolve(LinesState state, List<GameEvent> events) {
    if (state.tray.any((piece) => piece != null)) return state;
    return LinesState(
      board: state.board,
      tray: List.generate(3, (_) => _source.next(state.random)),
      random: state.random,
      streak: state.streak,
    );
  }

  /// Evaluate the remaining tray (or its replacement) after an accepted turn.
  @override
  GameOutcome evaluate(LinesState state) {
    for (final piece in state.tray.whereType<Piece<TileColor>>()) {
      for (var rotation = 0; rotation < 6; rotation++) {
        final oriented = piece.rotated(rotation);
        for (final anchor in state.board.shape.cells) {
          if (oriented.placedAt(anchor).keys.every(state.board.isFree)) {
            return GameOutcome.ongoing;
          }
        }
      }
    }
    return GameOutcome.defeat;
  }
}
