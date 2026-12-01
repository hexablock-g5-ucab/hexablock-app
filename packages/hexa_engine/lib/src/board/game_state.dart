import '../core/random.dart';
import 'hex_board.dart';

/// What every variant state exposes to the engine. The generator travels in
/// the state, so a snapshot of the state also fixes the next draws
/// (BR-001-2, NFR-008).
abstract interface class GameState<TCell extends Object> {
  HexBoard<TCell> get board;

  IRandom get random;
}
