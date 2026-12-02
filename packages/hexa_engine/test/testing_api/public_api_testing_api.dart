// Imports only the package entry point: if a type is not exported, this
// file does not compile.
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/counter_game_mother.dart';
import '../mothers/game_result_mother.dart';
import '../mothers/piece_catalog_mother.dart';
import '../mothers/piece_mother.dart';

/// Scenarios that reach the engine contracts through the public entry point
/// of `hexa_engine`.
class PublicApiTestApi {
  late String _dealt;
  late TurnResult<CounterState> _turn;
  late Score _score;
  late List<Type> _reachable;
  late bool _undone;
  late ProgressDelta _delta;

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

  /// Plays a turn on an undoable engine, undoes it, records a finished game
  /// in a high-score progress and lists every undo and progress type.
  PublicApiTestApi whenATurnIsUndoneAndAGameRecordedThroughTheEntryPoint() {
    final engine = UndoableGameEngine<int, PutValue, CounterState>(
      rules: CounterRules(),
      scoring: PlacedValueScoring(),
      initialState: CounterGameMother.emptyBoard(),
      initialScore: CounterGameMother.startingScore(),
    );
    final IUndoable undoable = engine;
    engine.play(CounterGameMother.putFiveOnAFreeCell());
    _undone = undoable.undo();
    _score = engine.score;
    final IProgressModel progress = HighScoreProgress();
    _delta = progress.record(GameResultMother.lostLinesGame());
    _reachable = [
      IUndoable,
      IRedoable,
      GameMemento,
      MoveCommand,
      HistoryEntry,
      MoveHistory,
      UndoableGameEngine,
      Optional,
      Some,
      None,
      GameId,
      LevelId,
      GameResult,
      ProgressDelta,
      IProgressModel,
      HighScoreProgress,
    ];
    return this;
  }

  PublicApiTestApi thenTheTurnIsUndoneAndTheGameRecorded() {
    expect(_undone, isTrue);
    expect(_score, CounterGameMother.startingScore());
    expect(_delta.changed, isTrue);
    return this;
  }

  PublicApiTestApi thenEveryUndoAndProgressTypeIsReachable() {
    expect(_reachable.toSet(), hasLength(16));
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
