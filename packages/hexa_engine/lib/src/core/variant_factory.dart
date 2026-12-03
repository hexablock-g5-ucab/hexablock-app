import '../board/game_state.dart';
import '../geometry/hex_geometry.dart';
import '../pieces/piece_source.dart';
import '../progress/progress_model.dart';
import '../scoring/scoring_policy.dart';
import 'game_rules.dart';
import 'game_setup.dart';
import 'ids.dart';

/// Abstract Factory contract for producing a consistent family of domain
/// components for a game variant without coupling callers to concrete classes.
abstract interface class GameVariantFactory<
  TCell extends Object,
  TMove,
  TState extends GameState<TCell>,
  TPiece
> {
  GameId get id;

  BoardShape createBoardShape(GameSetup setup);

  IPieceSource<TPiece> createPieceSource(GameSetup setup);

  IGameRules<TCell, TMove, TState> createRules(GameSetup setup);

  IScoringPolicy<TState> createScoring(GameSetup setup);

  IProgressModel createProgressModel();

  TState createInitialState(GameSetup setup);
}
