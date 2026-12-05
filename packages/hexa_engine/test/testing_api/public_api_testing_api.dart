// Imports only the package entry point: if a type is not exported, this
// file does not compile.
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/counter_game_mother.dart';
import '../mothers/game_result_mother.dart';
import '../mothers/piece_catalog_mother.dart';
import '../mothers/piece_mother.dart';
import '../mothers/slide_merge_mother.dart';

/// Scenarios that reach the engine contracts through the public entry point
/// of `hexa_engine`.
class PublicApiTestApi {
  late String _dealt;
  late TurnResult<CounterState> _turn;
  late Score _score;
  late List<Type> _reachable;
  late bool _undone;
  late ProgressDelta _delta;
  late SlideResult<NumberTile> _slideResult;
  late List<String> _colorNames;
  late String _builtSetup;
  late LinesState _linesState;
  late GameId _factoryId;
  late bool _sortTwoUnlocked;
  late GameOutcome _mergeOutcome;
  late int _mergeScore;
  late SortState _sortState;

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

  PublicApiTestApi whenSlidingThroughThePackageEntryPoint() {
    const resolver = SlideMergeResolver<NumberTile>(
      valueOf: SlideMergeMother.tileValue,
    );
    _slideResult = resolver.slide(
      SlideMergeMother.pairOfTwosOnCenterRow(),
      HexDirection.east,
    );
    return this;
  }

  PublicApiTestApi whenReadingTileColorsThroughThePackageEntryPoint() {
    _colorNames = [for (final color in TileColor.values) color.name];
    return this;
  }

  PublicApiTestApi whenBuildingLevelThroughThePackageEntryPoint() {
    final ILevelBuilder<String> builder = _FakeLevelBuilder();
    _builtSetup = builder.build();
    return this;
  }

  PublicApiTestApi thenThePieceComesFromTheCatalog() {
    expect(PieceCatalogMother.threePieces(), contains(_dealt));
    return this;
  }

  PublicApiTestApi thenTheSlideMergedOnce() {
    expect(_slideResult.changed, isTrue);
    expect(_slideResult.mergeCount, 1);
    expect(_slideResult.mergedValue, 4);
    return this;
  }

  PublicApiTestApi thenAllFiveTileColorsAreExposed() {
    expect(_colorNames, SlideMergeMother.expectedTileColorNames());
    return this;
  }

  PublicApiTestApi thenTheBuilderProducesTheSetup() {
    expect(_builtSetup, 'sort-setup');
    return this;
  }

  PublicApiTestApi whenAssemblingLinesThroughThePackageEntryPoint() {
    final GameVariantFactory<
      TileColor,
      PlacePiece,
      LinesState,
      Piece<TileColor>
    >
    factory = const HexaLinesFactory();
    final setup = GameSetup(seed: 42, boardRadius: 4);
    _factoryId = factory.id;
    _linesState = factory.createInitialState(setup);
    return this;
  }

  PublicApiTestApi thenTheFactoryProducesInitialLinesState() {
    expect(_factoryId, const GameId('hexa-lines'));
    expect(_linesState.board.shape.cells, hasLength(61));
    expect(_linesState.tray.whereType<Piece<TileColor>>(), hasLength(3));
    return this;
  }

  PublicApiTestApi whenRecordingSortVictoryThroughThePackageEntryPoint() {
    final progress = LevelProgress();
    final IProgressModel model = progress;
    _delta = model.record(
      GameResult(
        gameId: const GameId('hexa-sort'),
        score: const Score(250),
        outcome: GameOutcome.victory,
        levelId: const Some(LevelId('sort-001')),
        moves: 10,
        elapsed: const Duration(seconds: 45),
      ),
    );
    _sortTwoUnlocked = progress.isUnlocked(const LevelId('sort-002'));
    return this;
  }

  PublicApiTestApi thenSortTwoWasUnlockedThroughEntryPoint() {
    expect(_delta.changed, isTrue);
    expect(_sortTwoUnlocked, isTrue);
    return this;
  }

  PublicApiTestApi whenPlayingMergeTurnThroughThePackageEntryPoint() {
    const factory = HexaMergeFactory();
    final setup = GameSetup(seed: 7, boardRadius: 2);
    final rules = factory.createRules(setup);
    final initial = MergeState(
      board: HexBoard<MergeTile>(factory.createBoardShape(setup), {
        const HexCoord(0, 0): MergeTile(2),
        const HexCoord(1, 0): MergeTile(2),
      }),
      random: SeededRandom(7),
    );
    final engine = UndoableGameEngine<MergeTile, Slide, MergeState>(
      rules: rules,
      scoring: factory.createScoring(setup),
      initialState: initial,
      historyCapacity: 1,
    );
    final turn = engine.play(const Slide(HexDirection.east));
    expect(factory.id, const GameId('hexa-merge'));
    expect(turn.events.whereType<TilesMerged>().single.value, 4);
    expect(TargetReached(2048), isA<GoalReached>());
    _mergeOutcome = engine.outcome;
    _mergeScore = engine.score.value;
    return this;
  }

  PublicApiTestApi thenMergeTurnScoredAndStayedOngoing() {
    expect(_mergeScore, 4);
    expect(_mergeOutcome, GameOutcome.ongoing);
    return this;
  }

  PublicApiTestApi whenAssemblingSortThroughThePackageEntryPoint() {
    final GameSetup setup = SortLevelBuilder()
        .withLevelId(const LevelId('sort-001'))
        .withBoardRadius(2)
        .withGoal(ScoreGoal(200))
        .withColors(const [TileColor.red, TileColor.blue])
        .withSeed(1001)
        .build();
    const GameVariantFactory<ColorStack, PlaceStack, SortState, ColorStack>
    factory = HexaSortFactory();
    _factoryId = factory.id;
    _sortState = factory.createInitialState(setup);
    _reachable = [
      ColorStack,
      PlaceStack,
      SortState,
      ScoreGoal,
      ColorsClearedGoal,
      TimeTiers,
      SortGoalScoring,
      CascadeTransferResolver,
      ExistingToPlacedPolicy,
      HexaSortRules,
      StackTransferred,
      StackCompleted,
      SortStackSource,
      SortLevelBuilder,
      HexaSortFactory,
    ];
    return this;
  }

  PublicApiTestApi thenEverySortDomainTypeIsReachable() {
    expect(_factoryId, const GameId('hexa-sort'));
    expect(_sortState.board.shape.cells, hasLength(19));
    expect(_sortState.tray.whereType<ColorStack>(), hasLength(3));
    expect(_reachable.toSet(), hasLength(15));
    return this;
  }
}

final class _FakeLevelBuilder implements ILevelBuilder<String> {
  @override
  String build() => 'sort-setup';
}
