import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/composition/app_providers.dart';
import 'package:hexablock/presentation/game/game_view_model.dart';
import 'package:hexablock/presentation/game/hexa_lines_module.dart';

import '../mothers/view_model_mother.dart';

final class GameViewModelTestApi {
  late GameViewModel<PlacePiece> _vm;
  late LinesMoveInput _linesInput;
  late AppProviders _providers;
  final TestProgressRepository _progressRepo = TestProgressRepository();
  final TestScoreQueue _scoreQueue = TestScoreQueue();
  final RecordingLogger _logger = ViewModelMother.recordingLogger();
  final FixedClock _clock = ViewModelMother.fixedClock();
  bool _sawConsumableVictory = false;
  Score _loadedBestScore = const Score();

  Future<GameViewModelTestApi> givenStartedLinesMatch() async {
    final module = ViewModelMother.singleCellLinesModule();
    _providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: _logger,
      progressRepository: _progressRepo,
      scoreQueue: _scoreQueue,
      clockFactory: () => _clock,
      extraModules: [module],
    );
    _vm = _providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  Future<GameViewModelTestApi> givenStartedDefeatInOneTurnLinesMatch({
    int scorePerCell = 10,
  }) async {
    final module = DefeatAfterOneTurnLinesModule(scorePerCell: scorePerCell);
    _providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: _logger,
      progressRepository: _progressRepo,
      scoreQueue: _scoreQueue,
      clockFactory: () => _clock,
      extraModules: [module],
    );
    _vm = _providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  GameViewModelTestApi givenStoredLinesBestScore(int bestScore) {
    _progressRepo.seed(ViewModelMother.storedLinesBestScore(bestScore));
    return this;
  }

  GameViewModelTestApi givenScoreQueueUnavailable() {
    _scoreQueue.enqueueFailure = const AppFailure(FailureKind.unavailable);
    return this;
  }

  GameViewModelTestApi givenScoreQueueRecovers() {
    _scoreQueue.enqueueFailure = null;
    return this;
  }

  GameViewModelTestApi givenElapsedDuration(Duration elapsed) {
    _clock.advanceBy(elapsed);
    return this;
  }

  Future<GameViewModelTestApi> givenStartedUndoableMatch() async {
    final module = ViewModelMother.undoableModule();
    _providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: _logger,
      progressRepository: _progressRepo,
      scoreQueue: _scoreQueue,
      clockFactory: () => _clock,
      extraModules: [module],
    );
    _vm = _providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  Future<GameViewModelTestApi> givenStartedMilestoneMatch() async {
    final module = ViewModelMother.milestoneModule();
    _providers = AppProviders(
      seeds: ViewModelMother.fixedSeeds(),
      logger: _logger,
      progressRepository: _progressRepo,
      scoreQueue: _scoreQueue,
      clockFactory: () => _clock,
      extraModules: [module],
    );
    _vm = _providers.createViewModel(module);
    _linesInput = _vm.input as LinesMoveInput;
    await _vm.startNewGame();
    return this;
  }

  GameViewModelTestApi givenSlotSelectedAndRotatedTwice(int slot) {
    _linesInput
      ..selectSlot(slot)
      ..rotateClockwise()
      ..rotateClockwise();
    _vm.notifyControlsChanged();
    return this;
  }

  GameViewModelTestApi givenSlotSelected(int slot) {
    _linesInput.selectSlot(slot);
    _vm.notifyControlsChanged();
    return this;
  }

  Future<GameViewModelTestApi> whenTappingCenterCell() async {
    await _vm.onGesture(ViewModelMother.centerTap());
    return this;
  }

  Future<GameViewModelTestApi>
  whenTriggeringDefeatAndRepeatingTerminalInteractions() async {
    _linesInput.selectSlot(0);
    await _vm.onGesture(ViewModelMother.centerTap());
    // Simulate rebuild notifications and extra taps after defeat.
    _vm.onAnimationsDone();
    _vm.notifyControlsChanged();
    _linesInput.selectSlot(1);
    await _vm.onGesture(ViewModelMother.centerTap());
    return this;
  }

  Future<void> whenPressingRetry() => _vm.startNewGame();

  Future<GameViewModelTestApi> whenRetryingAndFinishingSecondMatch({
    Duration? secondElapsed,
  }) async {
    await _vm.startNewGame();
    if (secondElapsed != null) {
      _clock.advanceBy(secondElapsed);
    }
    _linesInput.selectSlot(0);
    await _vm.onGesture(ViewModelMother.centerTap());
    return this;
  }

  Future<GameViewModelTestApi>
  whenRetryingPendingSaveAfterQueueRecovers() async {
    _scoreQueue.enqueueFailure = null;
    await _vm.retrySaveIfNeeded();
    return this;
  }

  Future<GameViewModelTestApi> whenLoadingLinesBestScore() async {
    _loadedBestScore = switch (await _providers.loadProgressUseCase.execute(
      HexaLinesFactory.gameId,
    )) {
      Success(value: HighScoreProgress(:final best)) => best,
      _ => const Score(),
    };
    return this;
  }

  Future<GameViewModelTestApi> whenPressingUndo() async {
    await _vm.onUndo();
    return this;
  }

  Future<GameViewModelTestApi> whenTriggeringMilestoneAndContinuing() async {
    _linesInput.selectSlot(0);
    await _vm.onGesture(ViewModelMother.centerTap());
    _sawConsumableVictory =
        _vm.state.isVictory && _vm.state.canContinueAfterVictory;
    _vm.onContinuePlaying();
    return this;
  }

  GameViewModelTestApi thenSelectionWasReset() {
    expect(_linesInput.selectedTrayIndex, isNull);
    expect(_linesInput.rotation, 0);
    return this;
  }

  GameViewModelTestApi thenScoreIncreased() {
    expect(_vm.state.score.value, greaterThan(0));
    return this;
  }

  GameViewModelTestApi thenScoreIsZero() {
    expect(_vm.state.score.value, 0);
    return this;
  }

  GameViewModelTestApi thenCanUndoIsFalse() {
    expect(_vm.state.canUndo, isFalse);
    return this;
  }

  GameViewModelTestApi thenVictoryClearedAndMatchContinues() {
    expect(_sawConsumableVictory, isTrue);
    expect(_vm.state.isVictory, isFalse);
    expect(_vm.state.outcome, GameOutcome.ongoing);
    return this;
  }

  GameViewModelTestApi thenMatchEndedInDefeatWithScore(int expectedScore) {
    expect(_vm.state.outcome, GameOutcome.defeat);
    expect(_vm.state.score.value, expectedScore);
    return this;
  }

  GameViewModelTestApi thenStoredLinesBestScoreIs(int expectedBest) {
    final stored = _progressRepo.storedFor(HexaLinesFactory.gameId);
    expect(stored, isNotNull);
    expect(stored!.data['bestScore'], expectedBest);
    return this;
  }

  GameViewModelTestApi thenLoadedLinesBestScoreIs(int expectedBest) {
    expect(_loadedBestScore.value, expectedBest);
    return this;
  }

  GameViewModelTestApi thenProgressSaveCallCountIs(int expectedWrites) {
    expect(_progressRepo.saveCalls, expectedWrites);
    return this;
  }

  GameViewModelTestApi thenQueuedScoresCountIs(int expectedQueued) {
    expect(_scoreQueue.items, hasLength(expectedQueued));
    return this;
  }

  GameViewModelTestApi thenLastQueuedScoreMatches({
    required int score,
    required int moves,
    required Duration elapsed,
  }) {
    final last = _scoreQueue.items.last.entry;
    expect(last.gameId, HexaLinesFactory.gameId);
    expect(last.score.value, score);
    expect(last.moves, moves);
    expect(last.elapsed, elapsed);
    return this;
  }

  GameViewModelTestApi thenSaveProgressAspectLoggedSuccess() {
    expect(
      _logger.entries.any(
        (line) => line.startsWith('SaveProgressUseCase succeeded in '),
      ),
      isTrue,
    );
    return this;
  }
}

final class TestProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> _items = <GameId, Progress>{};
  AppFailure? loadFailure;
  AppFailure? saveFailure;
  int saveCalls = 0;

  void seed(Progress progress) {
    _items[progress.gameId] = progress;
  }

  Progress? storedFor(GameId gameId) => _items[gameId];

  @override
  Future<Result<Progress, AppFailure>> load(GameId game) async {
    final failure = loadFailure;
    if (failure != null) return Failure(failure);
    return Success(
      _items[game] ?? Progress(gameId: game, data: const <String, Object>{}),
    );
  }

  @override
  Future<Result<Unit, AppFailure>> save(Progress p) async {
    final failure = saveFailure;
    if (failure != null) return Failure(failure);
    saveCalls++;
    _items[p.gameId] = p;
    return const Success(Unit.value);
  }
}

final class TestScoreQueue implements IScoreQueue {
  final List<QueuedScore> items = <QueuedScore>[];
  AppFailure? enqueueFailure;
  int _nextId = 1;

  @override
  Future<Result<Unit, AppFailure>> enqueue(ScoreEntry s) async {
    final failure = enqueueFailure;
    if (failure != null) return Failure(failure);
    items.add(QueuedScore(id: QueueId(_nextId++), entry: s));
    return const Success(Unit.value);
  }

  @override
  Future<Result<List<QueuedScore>, AppFailure>> pending(GameId game) async =>
      Success(
        List<QueuedScore>.unmodifiable(
          items.where((q) => q.entry.gameId == game),
        ),
      );

  @override
  Future<Result<Unit, AppFailure>> markSent(List<QueueId> ids) async {
    final removed = ids.toSet();
    items.removeWhere((q) => removed.contains(q.id));
    return const Success(Unit.value);
  }
}
