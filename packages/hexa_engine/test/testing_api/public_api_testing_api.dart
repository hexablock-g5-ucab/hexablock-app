// Imports only the package entry point: if a type is not exported, this
// file does not compile.
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/counter_game_mother.dart';
import '../mothers/piece_catalog_mother.dart';
import '../mothers/piece_mother.dart';

/// Scenarios that reach the engine contracts through the public entry point
/// of `hexa_engine`.
class PublicApiTestApi {
  late String _dealt;
  late TurnResult<CounterState> _turn;
  late Score _score;
  late List<Type> _reachable;

  PublicApiTestApi whenAPieceIsDealtThroughThePackageEntryPoint() {
    final IRandom random = SeededRandom(PieceCatalogMother.seed());
    final IPieceSource<String> source = SeededRandomPieceSource(
      PieceCatalogMother.threePieces(),
    );
    _dealt = source.next(random);
    return this;
  }

  /// Plays a turn worth 5 points with a ×2 bonus, so the score goes from 10
  /// to 20, and lists every engine type by name.
  PublicApiTestApi whenATurnIsPlayedThroughThePackageEntryPoint() {
    final IGameRules<int, PutValue, CounterState> rules = CounterRules();
    final IScoringPolicy<CounterState> scoring =
        BonusMultiplierDecorator<CounterState>(
          inner: PlacedValueScoring(),
          factor: 2,
        );
    final GameEngine<int, PutValue, CounterState> engine = GameEngine(
      rules: rules,
      scoring: scoring,
      initialState: CounterGameMother.emptyBoard(),
      initialScore: CounterGameMother.startingScore(),
    );
    _turn = engine.play(CounterGameMother.putFiveOnAFreeCell());
    _score = engine.score;
    final Piece<String> piece = Piece(PieceMother.barCells());
    _reachable = [
      piece.runtimeType,
      GameState,
      GameEvent,
      MoveRejected,
      ScoreChanged,
      GameEnded,
      GoalReached,
      GameOutcome,
      TurnResult,
      IGameRules,
      AbstractGameRules,
      Score,
      IScoringPolicy,
      BonusMultiplierDecorator,
      GameEngine,
    ];
    return this;
  }

  PublicApiTestApi thenTheTurnIsScoredWithTheBonus() {
    expect(_score.value, 20);
    expect(_turn.events.whereType<ScoreChanged>().single.score, _score);
    return this;
  }

  PublicApiTestApi thenEveryEngineTypeIsReachable() {
    expect(_reachable.toSet(), hasLength(15));
    return this;
  }

  PublicApiTestApi thenThePieceComesFromTheCatalog() {
    expect(PieceCatalogMother.threePieces(), contains(_dealt));
    return this;
  }
}
