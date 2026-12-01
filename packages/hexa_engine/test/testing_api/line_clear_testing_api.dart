import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/line_clear_mother.dart';

final class LineClearTestApi {
  LineClearTestApi(this.board) : originalCells = Map.of(board.cells);

  final HexBoard<String> board;
  final Map<HexCoord, String> originalCells;
  static const _resolver = LineClearResolver();

  List<Line> detect() => _resolver.fullLines(board);

  HexBoard<String> clear(List<Line> lines) => _resolver.clear(board, lines);

  void expectOriginalBoard() => expect(board.cells, originalCells);

  void expectOnlySurvivor(HexBoard<String> result) {
    expect(result.cells, {LineClearMother.survivor: 'yellow'});
  }
}
