import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Object Mother encapsulating test data and requests for gameplay use cases.
final class GameplayMother {
  const GameplayMother._();

  static const GameId linesId = GameId('hexa-lines');
  static const GameId mergeLikeId = GameId('test-undoable-lines');
  static const GameId unknownId = GameId('unknown-game');

  static const int fixedSeed = 42;

  static StartGameRequest startLines() => const StartGameRequest(game: linesId);

  static StartGameRequest startUndoableVariant() =>
      const StartGameRequest(game: mergeLikeId);

  static StartGameRequest startUnknownGame() =>
      const StartGameRequest(game: unknownId);

  static PlacePiece centerPlacement() =>
      const PlacePiece(trayIndex: 0, anchor: HexCoord(0, 0));

  static PlacePiece secondSlotAdjacentPlacement() =>
      const PlacePiece(trayIndex: 1, anchor: HexCoord(0, -2));

  static PlacePiece emptySlotPlacement() =>
      const PlacePiece(trayIndex: 0, anchor: HexCoord(1, 0));

  static PlacePiece outOfBoundsPlacement() =>
      const PlacePiece(trayIndex: 0, anchor: HexCoord(9, 9));

  static List<Piece<TileColor>> singleCellCatalog() => [
    Piece({const HexCoord(0, 0): TileColor.red}),
  ];

  static GameSetup nearlyFullDefeatSetup() =>
      GameSetup(seed: fixedSeed, boardRadius: 1);
}
