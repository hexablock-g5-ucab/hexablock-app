import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/sort_mother.dart';

/// Fluent Testing API isolating Hexa Sort assertions and domain construction.
class SortTestApi {
  GameEngine<ColorStack, PlaceStack, SortState>? _engine;
  SortState? _beforeState;
  Score? _scoreBefore;
  int? _cursorBefore;
  TurnResult<SortState>? _lastTurn;
  ColorStack? _stackResult;
  List<TileColor>? _takenChips;
  ColorStack? _remainingStack;
  Object? _error;
  int? _timeBonus;
  int? _scoringDelta;
  GameSetup? _builtSetup;
  GameVariantFactory<ColorStack, PlaceStack, SortState, ColorStack>? _factory;
  SortState? _factoryInitial;

  SortTestApi givenEngineWithState(SortState state) {
    _engine = GameEngine<ColorStack, PlaceStack, SortState>(
      rules: HexaSortRules(SortStackSource(SortMother.defaultColors)),
      scoring: const SortGoalScoring(),
      initialState: state,
    );
    return this;
  }

  SortTestApi givenMovePlayed({
    int trayIndex = 0,
    HexCoord coord = SortMother.center,
    Duration at = Duration.zero,
  }) {
    final engine = _engine!;
    final result = engine.play(
      PlaceStack(trayIndex: trayIndex, coord: coord, at: at),
    );
    expect(result.events.whereType<MoveRejected>(), isEmpty);
    return this;
  }

  SortTestApi givenStack(ColorStack stack) {
    _stackResult = stack;
    return this;
  }

  SortTestApi givenInitialStateFromFactory({
    required ILevelGoal goal,
    List<TileColor> colors = SortMother.defaultColors,
    int seed = SortMother.fixedSeed,
    int radius = SortMother.defaultRadius,
  }) {
    final setup = SortLevelBuilder()
        .withLevelId(const LevelId('sort-001'))
        .withBoardRadius(radius)
        .withGoal(goal)
        .withColors(colors)
        .withSeed(seed)
        .build();
    final factory = const HexaSortFactory();
    _factory = factory;
    _builtSetup = setup;
    _factoryInitial = factory.createInitialState(setup);
    return this;
  }

  SortTestApi whenConstructingStack(List<TileColor> chips) {
    try {
      _stackResult = ColorStack(chips);
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenTakingTopRun({int? maxCount}) {
    try {
      final result = _stackResult!.takeTopRun(maxCount);
      _remainingStack = result.$1;
      _takenChips = result.$2;
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenPushingChips(List<TileColor> chips) {
    try {
      _stackResult = _stackResult!.push(chips);
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenConstructingMove({
    int trayIndex = 0,
    HexCoord coord = SortMother.center,
    required Duration at,
  }) {
    try {
      PlaceStack(trayIndex: trayIndex, coord: coord, at: at);
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenPlacingStack({
    int trayIndex = 0,
    HexCoord coord = SortMother.center,
    Duration at = const Duration(seconds: 5),
  }) {
    final engine = _engine!;
    _beforeState = engine.state;
    _scoreBefore = engine.score;
    _cursorBefore = engine.state.random.cursor;
    _lastTurn = engine.play(
      PlaceStack(trayIndex: trayIndex, coord: coord, at: at),
    );
    return this;
  }

  SortTestApi whenEvaluatingTimeBonus(Duration elapsed) {
    try {
      _timeBonus = const TimeTiers().bonus(elapsed);
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenScoringTransition({
    required SortState before,
    required SortState after,
  }) {
    _scoringDelta = const SortGoalScoring().pointsFor(
      before,
      after,
      const <GameEvent>[],
    );
    return this;
  }

  SortTestApi whenConstructingScoreGoal(int target) {
    try {
      ScoreGoal(target);
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenConstructingColorsGoal(Map<TileColor, int> required) {
    try {
      ColorsClearedGoal(required);
    } on ArgumentError catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi whenBuildingLevel({
    LevelId? levelId = const LevelId('sort-001'),
    int? boardRadius = 2,
    ILevelGoal? goal,
    List<TileColor>? colors = SortMother.defaultColors,
    int? seed = SortMother.fixedSeed,
    bool omitGoal = false,
    bool omitColors = false,
    bool omitSeed = false,
  }) {
    try {
      final builder = SortLevelBuilder();
      if (levelId != null) builder.withLevelId(levelId);
      if (boardRadius != null) builder.withBoardRadius(boardRadius);
      if (!omitGoal) builder.withGoal(goal ?? ScoreGoal(200));
      if (!omitColors && colors != null) builder.withColors(colors);
      if (!omitSeed && seed != null) builder.withSeed(seed);
      _builtSetup = builder.build();
    } on Error catch (e) {
      _error = e;
    }
    return this;
  }

  SortTestApi thenArgumentWasRejected() {
    expect(_error, isA<ArgumentError>());
    return this;
  }

  SortTestApi thenStateErrorWasThrown() {
    expect(_error, isA<StateError>());
    return this;
  }

  SortTestApi thenTopIs(TileColor color, int run) {
    expect(_stackResult!.topColor, color);
    expect(_stackResult!.topRun, run);
    return this;
  }

  SortTestApi thenTakenAndRemainingAre({
    required List<TileColor> taken,
    ColorStack? remaining,
  }) {
    expect(_takenChips, taken);
    expect(_remainingStack, remaining);
    return this;
  }

  SortTestApi thenBoardCellEquals(HexCoord coord, ColorStack expected) {
    expect(_engine!.state.board[coord], expected);
    return this;
  }

  SortTestApi thenBoardCellIsEmpty(HexCoord coord) {
    expect(_engine!.state.board[coord], isNull);
    return this;
  }

  SortTestApi thenStackTransferredEmitted({
    required HexCoord from,
    required HexCoord to,
    required TileColor color,
  }) {
    final transfers = _lastTurn!.events.whereType<StackTransferred>().toList();
    expect(
      transfers.any((e) => e.from == from && e.to == to && e.color == color),
      isTrue,
    );
    return this;
  }

  SortTestApi thenStackCompletedEmitted(TileColor color, {int count = 1}) {
    final completed = _lastTurn!.events
        .whereType<StackCompleted>()
        .where((e) => e.color == color)
        .toList();
    expect(completed, hasLength(count));
    return this;
  }

  SortTestApi thenClearedEquals(Map<TileColor, int> expected) {
    expect(_engine!.state.cleared, expected);
    return this;
  }

  SortTestApi thenPointsEqual(int expected) {
    expect(_engine!.state.points, expected);
    return this;
  }

  SortTestApi thenEngineScoreEquals(int expected) {
    expect(_engine!.score.value, expected);
    return this;
  }

  SortTestApi thenMoveWasRejectedWithoutSideEffects() {
    final engine = _engine!;
    final before = _beforeState!;
    expect(_lastTurn!.events, hasLength(1));
    expect(_lastTurn!.events.single, isA<MoveRejected>());
    expect(engine.state.board, before.board);
    expect(engine.state.tray, before.tray);
    expect(engine.state.points, before.points);
    expect(engine.state.cleared, before.cleared);
    expect(engine.score, _scoreBefore);
    expect(engine.state.random.cursor, _cursorBefore);
    return this;
  }

  SortTestApi thenTrayNullCountIs(int expectedNulls) {
    final nulls = _engine!.state.tray.where((slot) => slot == null).length;
    expect(nulls, expectedNulls);
    return this;
  }

  SortTestApi thenTrayRefilledDeterministicallyFromSameSeed() {
    final tray = _engine!.state.tray;
    expect(tray.every((s) => s != null), isTrue);
    final fresh = GameEngine<ColorStack, PlaceStack, SortState>(
      rules: HexaSortRules(SortStackSource(SortMother.defaultColors)),
      scoring: const SortGoalScoring(),
      initialState: SortMother.emptyState(
        tray: List<ColorStack?>.of(SortMother.emptyState().tray),
      ),
    );
    fresh.play(PlaceStack(trayIndex: 0, coord: SortMother.center));
    fresh.play(PlaceStack(trayIndex: 1, coord: SortMother.west));
    fresh.play(PlaceStack(trayIndex: 2, coord: SortMother.east));
    expect(tray, fresh.state.tray);
    return this;
  }

  SortTestApi thenOutcomeIs(GameOutcome expected) {
    expect(_engine!.outcome, expected);
    return this;
  }

  SortTestApi thenTimeBonusIs(int expected) {
    expect(_timeBonus, expected);
    return this;
  }

  SortTestApi thenScoringDeltaIs(int expected) {
    expect(_scoringDelta, expected);
    return this;
  }

  SortTestApi whenEvaluatingGoal(ILevelGoal goal, SortState state) {
    _goalMet = goal.isMet(state);
    _scoringProgress = goal.progress(state);
    return this;
  }

  SortTestApi whenEvaluatingRulesOutcome(SortState state) {
    final rules = HexaSortRules(SortStackSource(SortMother.defaultColors));
    _evaluatedOutcome = rules.evaluate(state);
    return this;
  }

  SortTestApi thenEvaluatedOutcomeIs(GameOutcome expected) {
    expect(_evaluatedOutcome, expected);
    return this;
  }

  SortTestApi thenGoalMetAndProgress({
    required bool isMet,
    required double progress,
  }) {
    expect(_goalMet, isMet);
    expect(_scoringProgress, closeTo(progress, 1e-9));
    return this;
  }

  double? _scoringProgress;
  bool? _goalMet;
  GameOutcome? _evaluatedOutcome;

  SortTestApi thenSetupBuiltSuccessfully({
    required LevelId levelId,
    required int seed,
    required int boardRadius,
  }) {
    expect(_builtSetup!.levelId, Some(levelId));
    expect(_builtSetup!.seed, seed);
    expect(_builtSetup!.boardRadius, boardRadius);
    return this;
  }

  SortTestApi thenFactoryCreatesEmptyBoardAndThreeStacks() {
    final factory = _factory!;
    final setup = _builtSetup!;
    final initial = _factoryInitial!;
    expect(factory.id, const GameId('hexa-sort'));
    expect(initial.board.shape.cells, hasLength(19));
    expect(initial.board.cells, isEmpty);
    expect(initial.tray.whereType<ColorStack>(), hasLength(3));
    expect(factory.createProgressModel(), isA<LevelProgress>());
    expect(initial.tray, factory.createInitialState(setup).tray);
    return this;
  }
}
