import '../../board/hex_board.dart';
import '../../geometry/hex_geometry.dart';

/// Axial coordinates on a line share the same value along one axis.
typedef Line = ({HexAxis axis, int value});

final class LineClearResolver {
  const LineClearResolver();

  List<Line> fullLines<TCell extends Object>(HexBoard<TCell> board) {
    final candidates = <Line>{};
    final incomplete = <Line>{};
    for (final cell in board.shape.cells) {
      final lines = [
        (axis: HexAxis.q, value: cell.q),
        (axis: HexAxis.r, value: cell.r),
        (axis: HexAxis.s, value: cell.s),
      ];
      candidates.addAll(lines);
      if (board[cell] == null) incomplete.addAll(lines);
    }
    return candidates.difference(incomplete).toList(growable: false);
  }

  /// Pass the lines detected on the same post-placement board.
  HexBoard<TCell> clear<TCell extends Object>(
    HexBoard<TCell> board,
    List<Line> lines,
  ) {
    if (lines.isEmpty) return board;
    final cleared = <HexCoord>{
      for (final line in lines) ...board.line(line.axis, line.value),
    };
    return HexBoard(board.shape, {
      for (final entry in board.cells.entries)
        if (!cleared.contains(entry.key)) entry.key: entry.value,
    });
  }
}
