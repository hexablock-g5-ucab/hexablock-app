import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/progress_levels_mother.dart';

/// Testing API shielding UC-004 use-case tests from constructor details and
/// wiring in-memory port fakes.
final class ProgressLevelsTestApi {
  final GameCatalog _catalog = GameCatalog();
  final _InMemoryProgressRepository _repo = _InMemoryProgressRepository();
  final _InMemoryScoreQueue _queue = _InMemoryScoreQueue();
  final _InMemoryLevelSource _levels = _InMemoryLevelSource();
  final _RecordingLogger _logger = _RecordingLogger();

  Result<Unit, AppFailure>? _saveOutcome;
  Result<List<GameSetup>, AppFailure>? _levelsOutcome;
  Result<IProgressModel, AppFailure>? _progressOutcome;
  List<LeaderboardEntry> _callerEntries = <LeaderboardEntry>[];
  Leaderboard? _leaderboard;
  ArgumentError? _entryValidationError;

  ProgressLevelsTestApi givenRegisteredLinesVariant() {
    _catalog.register(const LinesProgressModule());
    return this;
  }

  ProgressLevelsTestApi givenRegisteredSortVariant() {
    _catalog.register(const SortProgressModule());
    return this;
  }

  ProgressLevelsTestApi givenStoredProgress(Progress stored) {
    _repo.seed(stored);
    return this;
  }

  ProgressLevelsTestApi givenProgressLoadFailsWith(FailureKind kind) {
    _repo.loadFailure = AppFailure(kind);
    return this;
  }

  ProgressLevelsTestApi givenProgressSaveFailsWith(FailureKind kind) {
    _repo.saveFailure = AppFailure(kind);
    return this;
  }

  ProgressLevelsTestApi givenScoreQueueFailsWith(FailureKind kind) {
    _queue.enqueueFailure = AppFailure(kind);
    return this;
  }

  ProgressLevelsTestApi givenAvailableSortLevels() {
    _levels.seed(
      ProgressLevelsMother.sortId,
      ProgressLevelsMother.bundledSortLevels(),
    );
    return this;
  }

  ProgressLevelsTestApi givenLevelSourceFailsWith(FailureKind kind) {
    _levels.failure = AppFailure(kind);
    return this;
  }

  Future<ProgressLevelsTestApi> whenSavingFinishedGame(
    GameResult result,
  ) async {
    final useCase = LoggingUseCase(
      'SaveProgressUseCase',
      SaveProgressUseCase(repo: _repo, catalog: _catalog, scores: _queue),
      _logger,
    );
    _saveOutcome = await useCase.execute(result);
    return this;
  }

  Future<ProgressLevelsTestApi> whenLoadingProgressFor(GameId gameId) async {
    final useCase = LoggingUseCase(
      'LoadProgressUseCase',
      LoadProgressUseCase(repo: _repo, catalog: _catalog),
      _logger,
    );
    _progressOutcome = await useCase.execute(gameId);
    return this;
  }

  Future<ProgressLevelsTestApi> whenLoadingLevelsFor(GameId gameId) async {
    final useCase = LoggingUseCase(
      'LoadLevelsUseCase',
      LoadLevelsUseCase(levels: _levels),
      _logger,
    );
    _levelsOutcome = await useCase.execute(gameId);
    return this;
  }

  ProgressLevelsTestApi whenBuildingLeaderboardAndMutatingCallerList() {
    _callerEntries = List<LeaderboardEntry>.of(
      ProgressLevelsMother.topEntries(),
    );
    _leaderboard = Leaderboard(entries: _callerEntries);
    _callerEntries.clear();
    return this;
  }

  ProgressLevelsTestApi whenCreatingScoreEntryWithNegativeMoves() {
    try {
      ScoreEntry(
        gameId: ProgressLevelsMother.linesId,
        score: const Score(100),
        moves: -1,
        elapsed: const Duration(seconds: 10),
      );
    } on ArgumentError catch (error) {
      _entryValidationError = error;
    }
    return this;
  }

  ProgressLevelsTestApi thenSaveSucceeded() {
    expect(_saveOutcome, isA<Success<Unit, AppFailure>>());
    return this;
  }

  ProgressLevelsTestApi thenSaveFailedWith(FailureKind expected) {
    expect(
      _saveOutcome,
      isA<Failure<Unit, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  ProgressLevelsTestApi thenStoredBestScoreIs(int expectedBest) {
    final stored = _repo.storedFor(ProgressLevelsMother.linesId);
    expect(stored, isNotNull);
    expect(stored!.data['bestScore'], expectedBest);
    return this;
  }

  ProgressLevelsTestApi thenProgressRepositorySaveCountIs(int expectedWrites) {
    expect(_repo.saveCalls, expectedWrites);
    return this;
  }

  ProgressLevelsTestApi thenPendingScoresCountIs(int expectedQueued) {
    expect(_queue.items, hasLength(expectedQueued));
    return this;
  }

  ProgressLevelsTestApi thenLastQueuedScoreIs(int expectedPoints) {
    expect(_queue.items.last.entry.score.value, expectedPoints);
    expect(_queue.items.last.id, const QueueId(1));
    return this;
  }

  ProgressLevelsTestApi thenLoadedBestScoreIs(int expectedBest) {
    expect(
      _progressOutcome,
      isA<Success<IProgressModel, AppFailure>>().having(
        (s) => s.value,
        'model',
        isA<HighScoreProgress>().having(
          (m) => m.best,
          'best',
          Score(expectedBest),
        ),
      ),
    );
    return this;
  }

  ProgressLevelsTestApi thenLoadedCompletedLevelsAre(List<String> expected) {
    expect(
      _progressOutcome,
      isA<Success<IProgressModel, AppFailure>>().having(
        (s) => s.value,
        'model',
        isA<LevelProgress>().having(
          (m) => m.completed.map((id) => id.value).toSet(),
          'completed',
          expected.toSet(),
        ),
      ),
    );
    return this;
  }

  ProgressLevelsTestApi thenLoadProgressFailedWith(FailureKind expected) {
    expect(
      _progressOutcome,
      isA<Failure<IProgressModel, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  ProgressLevelsTestApi thenProgressStoreWasNeverRead() {
    expect(_repo.loadCalls, 0);
    return this;
  }

  ProgressLevelsTestApi thenLoadedLevelsMatchCount(int expectedCount) {
    expect(
      _levelsOutcome,
      isA<Success<List<GameSetup>, AppFailure>>().having(
        (s) => s.value.length,
        'length',
        expectedCount,
      ),
    );
    return this;
  }

  ProgressLevelsTestApi thenLoadLevelsFailedWith(FailureKind expected) {
    expect(
      _levelsOutcome,
      isA<Failure<List<GameSetup>, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  ProgressLevelsTestApi thenLevelSourceWasNeverCalled() {
    expect(_levels.calls, 0);
    return this;
  }

  ProgressLevelsTestApi thenLeaderboardKeepsOriginalEntries() {
    expect(_leaderboard!.entries, hasLength(2));
    expect(_leaderboard!.entries.first.displayName, 'Ana');
    return this;
  }

  ProgressLevelsTestApi thenScoreEntryWasRejected() {
    expect(_entryValidationError, isA<ArgumentError>());
    return this;
  }

  ProgressLevelsTestApi thenAspectLoggedOutcome(
    String name,
    String expectedWord,
  ) {
    expect(
      _logger.entries.any((line) => line.startsWith('$name $expectedWord in ')),
      isTrue,
    );
    return this;
  }
}

final class _InMemoryProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> _items = <GameId, Progress>{};
  AppFailure? loadFailure;
  AppFailure? saveFailure;
  int saveCalls = 0;
  int loadCalls = 0;

  void seed(Progress progress) {
    _items[progress.gameId] = progress;
  }

  Progress? storedFor(GameId gameId) => _items[gameId];

  @override
  Future<Result<Progress, AppFailure>> load(GameId game) async {
    loadCalls++;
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

final class _InMemoryScoreQueue implements IScoreQueue {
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

final class _InMemoryLevelSource implements ILevelSource {
  final Map<GameId, List<GameSetup>> _byGame = <GameId, List<GameSetup>>{};
  AppFailure? failure;
  int calls = 0;

  void seed(GameId game, List<GameSetup> setups) {
    _byGame[game] = setups;
  }

  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async {
    calls++;
    final err = failure;
    if (err != null) return Failure(err);
    return Success(
      List<GameSetup>.unmodifiable(_byGame[game] ?? const <GameSetup>[]),
    );
  }
}

final class _RecordingLogger implements ILogger {
  final List<String> entries = <String>[];

  @override
  void info(String message) => entries.add(message);

  @override
  void error(String message, Type errorType, StackTrace stackTrace) =>
      entries.add('$message:$errorType');
}
