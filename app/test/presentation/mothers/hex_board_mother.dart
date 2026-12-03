import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/game/game_ui_models.dart';

final class HexBoardMother {
  const HexBoardMother._();

  static List<CellVM<TileColor>> emptyRadiusTwo() => [
    for (final c in HexagonShape(2).cells)
      CellVM<TileColor>(coord: c, content: const None()),
  ];

  static List<CellVM<TileColor>> radiusTwoWithRedCenter() => [
    for (final c in HexagonShape(2).cells)
      CellVM<TileColor>(
        coord: c,
        content: c == const HexCoord(0, 0)
            ? const Some(TileColor.red)
            : const None(),
      ),
  ];
}
