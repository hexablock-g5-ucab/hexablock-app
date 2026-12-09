import 'dart:async';

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/account_sync_mother.dart';
import '../mothers/progress_levels_mother.dart';

/// Testing API shielding UC-005 use-case tests from constructor details and
/// wiring in-memory port fakes.
final class AccountSyncTestApi {
  final _FakeAuthGateway _auth = _FakeAuthGateway();
  final _FakeSessionStore _sessionStore = _FakeSessionStore();
  final _FakeProgressRepository _progressRepo = _FakeProgressRepository();
  final _FakeProgressGateway _progressGateway = _FakeProgressGateway();
  final _FakeScoreQueue _scoreQueue = _FakeScoreQueue();
  final _FakeLeaderboardGateway _leaderboardGateway = _FakeLeaderboardGateway();
  final _RecordingLogger _logger = _RecordingLogger();

  Result<Session, AppFailure>? _loginOutcome;
  Result<Unit, AppFailure>? _registerOutcome;
  Result<Progress, AppFailure>? _syncProgressOutcome;
  Result<Unit, AppFailure>? _syncLeaderboardOutcome;
  Result<Leaderboard, AppFailure>? _getLeaderboardOutcome;
  Result<bool, AppFailure>? _hasSessionOutcome;
  Result<Unit, AppFailure>? _signOutOutcome;

  AccountSyncTestApi givenAuthAcceptsCredentials() {
    _auth.nextSession = AccountSyncMother.issuedSession();
    return this;
  }

  AccountSyncTestApi givenAuthFailsWith(FailureKind kind) {
    _auth.failure = AppFailure(kind);
    return this;
  }

  AccountSyncTestApi givenExistingStoredSession() {
    _sessionStore.stored = Some(AccountSyncMother.previousSession());
    return this;
  }

  AccountSyncTestApi givenSessionStoreSaveFailsWith(FailureKind kind) {
    _sessionStore.saveFailure = AppFailure(kind);
    return this;
  }

  AccountSyncTestApi givenSessionStoreReadFailsWith(FailureKind kind) {
    _sessionStore.readFailure = AppFailure(kind);
    return this;
  }

  AccountSyncTestApi givenSessionStoreClearFailsWith(FailureKind kind) {
    _sessionStore.clearFailure = AppFailure(kind);
    return this;
  }

  AccountSyncTestApi givenLocalProgress(Progress local) {
    _progressRepo.seed(local);
    return this;
  }

  AccountSyncTestApi givenServerReturnsMergedProgress(Progress merged) {
    _progressGateway.mergedResponse = merged;
    return this;
  }

  AccountSyncTestApi givenProgressGatewayFailsWith(FailureKind kind) {
    _progressGateway.failure = AppFailure(kind);
    return this;
  }

  AccountSyncTestApi givenQueuedScores(List<ScoreEntry> entries) {
    for (final entry in entries) {
      _scoreQueue.seed(entry);
    }
    return this;
  }

  AccountSyncTestApi givenLeaderboardSubmitFailsOnCall(
    int failingCallNumber,
    FailureKind kind,
  ) {
    _leaderboardGateway.failOnSubmitCall = failingCallNumber;
    _leaderboardGateway.failure = AppFailure(kind);
    return this;
  }

  AccountSyncTestApi givenQueueAcknowledgementFailsWith(FailureKind kind) {
    _scoreQueue.markSentFailure = AppFailure(kind);
    return this;
  }

  Future<void> whenSavingMatchDuringProgressSync(GameResult result) async {
    final started = Completer<void>();
    final response = Completer<void>();
    _progressGateway.onSync = () {
      started.complete();
      return response.future;
    };
    final sync = whenSyncingProgress(result.gameId);
    await started.future;

    final save = SaveProgressUseCase(
      repo: _progressRepo,
      catalog: GameCatalog()..register(const LinesProgressModule()),
      scores: _scoreQueue,
    ).execute(result);
    // Let a write without serialization reach the repository first.
    await Future<void>.delayed(Duration.zero);
    response.complete();
    await sync;
    expect(await save, isA<Success<Unit, AppFailure>>());
  }

  void thenStoredLinesBestIs(int expected) {
    expect(
      _progressRepo.storedFor(AccountSyncMother.linesId)?.data['bestScore'],
      expected,
    );
  }

  AccountSyncTestApi givenLeaderboardTopReturnsSample() {
    _leaderboardGateway.topResult = AccountSyncMother.sampleLeaderboard();
    return this;
  }

  AccountSyncTestApi givenLeaderboardTopFailsWith(FailureKind kind) {
    _leaderboardGateway.failure = AppFailure(kind);
    return this;
  }

  Future<AccountSyncTestApi> whenSigningIn(LoginRequest request) async {
    final useCase = LoggingUseCase(
      'LoginUseCase',
      LoginUseCase(auth: _auth, session: _sessionStore),
      _logger,
    );
    _loginOutcome = await useCase.execute(request);
    return this;
  }

  Future<AccountSyncTestApi> whenRegistering(RegisterRequest request) async {
    final useCase = LoggingUseCase(
      'RegisterUseCase',
      RegisterUseCase(auth: _auth),
      _logger,
    );
    _registerOutcome = await useCase.execute(request);
    return this;
  }

  Future<AccountSyncTestApi> whenSyncingProgress(GameId game) async {
    final useCase = LoggingUseCase(
      'SyncProgressUseCase',
      SyncProgressUseCase(repo: _progressRepo, gateway: _progressGateway),
      _logger,
    );
    _syncProgressOutcome = await useCase.execute(game);
    return this;
  }

  Future<AccountSyncTestApi> whenSyncingLeaderboard(GameId game) async {
    final useCase = LoggingUseCase(
      'SyncLeaderboardUseCase',
      SyncLeaderboardUseCase(queue: _scoreQueue, gateway: _leaderboardGateway),
      _logger,
    );
    _syncLeaderboardOutcome = await useCase.execute(game);
    return this;
  }

  Future<AccountSyncTestApi> whenQueryingLeaderboard(
    LeaderboardQuery query,
  ) async {
    final useCase = LoggingUseCase(
      'GetLeaderboardUseCase',
      GetLeaderboardUseCase(gateway: _leaderboardGateway),
      _logger,
    );
    _getLeaderboardOutcome = await useCase.execute(query);
    return this;
  }

  Future<AccountSyncTestApi> whenCheckingTheSession() async {
    final useCase = LoggingUseCase(
      'HasSessionUseCase',
      HasSessionUseCase(session: _sessionStore),
      _logger,
    );
    _hasSessionOutcome = await useCase.execute(Unit.value);
    return this;
  }

  /// Signs out over the three games of the catalogue, with the real progress
  /// and score synchronisation running on the same fakes (UC-003 A11).
  Future<AccountSyncTestApi> whenSigningOut() async {
    final useCase = LoggingUseCase(
      'SignOutUseCase',
      SignOutUseCase(
        session: _sessionStore,
        progress: _progressRepo,
        scores: _scoreQueue,
        syncProgress: SyncProgressUseCase(
          repo: _progressRepo,
          gateway: _progressGateway,
        ),
        syncScores: SyncLeaderboardUseCase(
          queue: _scoreQueue,
          gateway: _leaderboardGateway,
        ),
        games: AccountSyncMother.everyGame(),
      ),
      _logger,
    );
    _signOutOutcome = await useCase.execute(Unit.value);
    return this;
  }

  AccountSyncTestApi givenPlayerAProgressInEveryGame() {
    AccountSyncMother.playerAProgressInEveryGame().forEach(_progressRepo.seed);
    return this;
  }

  AccountSyncTestApi givenPlayerAPendingScores() =>
      givenQueuedScores(AccountSyncMother.playerAPendingScores());

  /// The device storage fails when sign out empties a game's progress.
  AccountSyncTestApi givenTheProgressCannotBeCleared() {
    _progressRepo.failSavesOfEmptyProgress = true;
    return this;
  }

  /// The queue answers the synchronisation of every game, then fails when
  /// sign out reads it again to empty it.
  AccountSyncTestApi givenTheQueueCannotBeReadOnceSynced() {
    _scoreQueue.pendingCallsBeforeFailure =
        AccountSyncMother.everyGame().length;
    return this;
  }

  AccountSyncTestApi thenEveryGameProgressWasSentToTheServer() {
    expect(
      {for (final p in _progressGateway.sent) p.gameId: p.data},
      {
        for (final p in AccountSyncMother.playerAProgressInEveryGame())
          p.gameId: p.data,
      },
    );
    return this;
  }

  AccountSyncTestApi thenNothingWasSentToTheServer() {
    expect(_progressGateway.sent, isEmpty);
    expect(_leaderboardGateway.submitCalls, 0);
    return this;
  }

  AccountSyncTestApi thenEveryGameProgressIsEmpty() {
    for (final game in AccountSyncMother.everyGame()) {
      expect(_progressRepo.storedFor(game)?.data, isEmpty, reason: '$game');
    }
    return this;
  }

  AccountSyncTestApi thenPlayerAProgressIsKept() {
    for (final p in AccountSyncMother.playerAProgressInEveryGame()) {
      expect(_progressRepo.storedFor(p.gameId)?.data, p.data);
    }
    return this;
  }

  AccountSyncTestApi thenThePendingScoreQueueIsEmpty() {
    expect(_scoreQueue.items, isEmpty);
    return this;
  }

  AccountSyncTestApi thenPlayerAPendingScoresAreKept() {
    expect(
      _scoreQueue.items.length,
      AccountSyncMother.playerAPendingScores().length,
    );
    return this;
  }

  AccountSyncTestApi thenTheSessionIsReportedAs({required bool signedIn}) {
    expect(
      _hasSessionOutcome,
      isA<Success<bool, AppFailure>>().having(
        (s) => s.value,
        'signedIn',
        signedIn,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenTheSessionCheckFailedWith(FailureKind expected) {
    expect(
      _hasSessionOutcome,
      isA<Failure<bool, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenSignOutSucceeded() {
    expect(_signOutOutcome, isA<Success<Unit, AppFailure>>());
    return this;
  }

  AccountSyncTestApi thenSignOutFailedWith(FailureKind expected) {
    expect(
      _signOutOutcome,
      isA<Failure<Unit, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenTheStoredSessionIsCleared() {
    expect(_sessionStore.stored.isPresent, isFalse);
    return this;
  }

  AccountSyncTestApi thenTheStoredSessionIsKept() {
    expect(_sessionStore.stored, isA<Some<Session>>());
    return this;
  }

  AccountSyncTestApi thenLoginSucceededAndStoredToken() {
    expect(
      _loginOutcome,
      isA<Success<Session, AppFailure>>().having(
        (s) => s.value.accessToken,
        'accessToken',
        AccountSyncMother.issuedSession().accessToken,
      ),
    );
    expect(_sessionStore.stored.isPresent, isTrue);
    return this;
  }

  AccountSyncTestApi thenLoginFailedWith(FailureKind expected) {
    expect(
      _loginOutcome,
      isA<Failure<Session, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenRegisterSucceeded() {
    expect(_registerOutcome, isA<Success<Unit, AppFailure>>());
    return this;
  }

  AccountSyncTestApi thenRegisterFailedWith(FailureKind expected) {
    expect(
      _registerOutcome,
      isA<Failure<Unit, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenNoSessionWasStored() {
    expect(_sessionStore.stored.isPresent, isFalse);
    expect(_sessionStore.saveCalls, 0);
    return this;
  }

  AccountSyncTestApi thenExistingSessionRemainedIntact() {
    expect(_sessionStore.clearCalls, 0);
    expect(_sessionStore.stored, isA<Some<Session>>());
    return this;
  }

  AccountSyncTestApi thenAuthGatewayWasNeverCalled() {
    expect(_auth.calls, 0);
    return this;
  }

  AccountSyncTestApi thenSyncProgressSucceededWithBest(int expectedBest) {
    expect(
      _syncProgressOutcome,
      isA<Success<Progress, AppFailure>>().having(
        (s) => s.value.data['bestScore'],
        'bestScore',
        expectedBest,
      ),
    );
    expect(
      _progressRepo.storedFor(AccountSyncMother.linesId)?.data['bestScore'],
      expectedBest,
    );
    return this;
  }

  AccountSyncTestApi thenSyncProgressFailedWith(FailureKind expected) {
    expect(
      _syncProgressOutcome,
      isA<Failure<Progress, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenLocalProgressStayedAt(int expectedBest) {
    expect(_progressRepo.saveCalls, 0);
    expect(
      _progressRepo.storedFor(AccountSyncMother.linesId)?.data['bestScore'],
      expectedBest,
    );
    return this;
  }

  AccountSyncTestApi thenSyncLeaderboardSucceeded() {
    expect(_syncLeaderboardOutcome, isA<Success<Unit, AppFailure>>());
    return this;
  }

  AccountSyncTestApi thenSyncLeaderboardFailedWith(FailureKind expected) {
    expect(
      _syncLeaderboardOutcome,
      isA<Failure<Unit, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenPendingScoresForLinesCountIs(int expectedRemaining) {
    final remaining = _scoreQueue.items
        .where((q) => q.entry.gameId == AccountSyncMother.linesId)
        .length;
    expect(remaining, expectedRemaining);
    return this;
  }

  AccountSyncTestApi thenLeaderboardSubmitCallsCountIs(int expectedCalls) {
    expect(_leaderboardGateway.submitCalls, expectedCalls);
    return this;
  }

  AccountSyncTestApi thenGetLeaderboardReturnedTopEntries(int expectedCount) {
    expect(
      _getLeaderboardOutcome,
      isA<Success<Leaderboard, AppFailure>>().having(
        (s) => s.value.entries.length,
        'entries.length',
        expectedCount,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenGetLeaderboardFailedWith(FailureKind expected) {
    expect(
      _getLeaderboardOutcome,
      isA<Failure<Leaderboard, AppFailure>>().having(
        (f) => f.error.kind,
        'kind',
        expected,
      ),
    );
    return this;
  }

  AccountSyncTestApi thenLeaderboardGatewayWasNeverCalled() {
    expect(_leaderboardGateway.submitCalls, 0);
    expect(_leaderboardGateway.topCalls, 0);
    return this;
  }

  AccountSyncTestApi thenAspectLogged(String operationName, String statusWord) {
    expect(
      _logger.entries.any(
        (line) => line.startsWith('$operationName $statusWord in '),
      ),
      isTrue,
    );
    return this;
  }
}

final class _FakeAuthGateway implements IAuthGateway {
  Session nextSession = const Session('default.token');
  AppFailure? failure;
  int calls = 0;

  @override
  Future<Result<Session, AppFailure>> login(LoginRequest request) async {
    calls++;
    final err = failure;
    if (err != null) return Failure(err);
    return Success(nextSession);
  }

  @override
  Future<Result<Unit, AppFailure>> register(RegisterRequest request) async {
    calls++;
    final err = failure;
    if (err != null) return Failure(err);
    return const Success(Unit.value);
  }
}

final class _FakeSessionStore implements ISessionStore {
  Optional<Session> stored = const None();
  AppFailure? saveFailure;
  AppFailure? readFailure;
  AppFailure? clearFailure;
  int saveCalls = 0;
  int clearCalls = 0;

  @override
  Future<Result<Optional<Session>, AppFailure>> read() async {
    final err = readFailure;
    if (err != null) return Failure(err);
    return Success(stored);
  }

  @override
  Future<Result<Unit, AppFailure>> save(Session s) async {
    final err = saveFailure;
    if (err != null) return Failure(err);
    saveCalls++;
    stored = Some(s);
    return const Success(Unit.value);
  }

  @override
  Future<Result<Unit, AppFailure>> clear() async {
    final err = clearFailure;
    if (err != null) return Failure(err);
    clearCalls++;
    stored = const None();
    return const Success(Unit.value);
  }
}

final class _FakeProgressRepository implements IProgressRepository {
  final Map<GameId, Progress> _items = <GameId, Progress>{};
  int saveCalls = 0;
  bool failSavesOfEmptyProgress = false;

  void seed(Progress p) {
    _items[p.gameId] = p;
  }

  Progress? storedFor(GameId id) => _items[id];

  @override
  Future<Result<Progress, AppFailure>> load(GameId game) async => Success(
    _items[game] ?? Progress(gameId: game, data: const <String, Object>{}),
  );

  @override
  Future<Result<Unit, AppFailure>> save(Progress p) async {
    if (failSavesOfEmptyProgress && p.data.isEmpty) {
      return const Failure(AppFailure(FailureKind.unavailable));
    }
    saveCalls++;
    _items[p.gameId] = p;
    return const Success(Unit.value);
  }
}

final class _FakeProgressGateway implements IProgressGateway {
  Progress? mergedResponse;
  Future<void> Function()? onSync;
  AppFailure? failure;
  final List<Progress> sent = <Progress>[];

  @override
  Future<Result<Progress, AppFailure>> sync(Progress p) async {
    sent.add(p);
    await onSync?.call();
    final err = failure;
    if (err != null) return Failure(err);
    return Success(mergedResponse ?? p);
  }
}

final class _FakeScoreQueue implements IScoreQueue {
  AppFailure? markSentFailure;
  int? pendingCallsBeforeFailure;
  int _pendingCalls = 0;
  final List<QueuedScore> items = <QueuedScore>[];
  int _nextId = 1;

  void seed(ScoreEntry entry) {
    items.add(QueuedScore(id: QueueId(_nextId++), entry: entry));
  }

  @override
  Future<Result<Unit, AppFailure>> enqueue(ScoreEntry s) async {
    seed(s);
    return const Success(Unit.value);
  }

  @override
  Future<Result<List<QueuedScore>, AppFailure>> pending(GameId game) async {
    _pendingCalls++;
    if (pendingCallsBeforeFailure case final limit?
        when _pendingCalls > limit) {
      return const Failure(AppFailure(FailureKind.unavailable));
    }
    return Success(
      List<QueuedScore>.unmodifiable(
        items.where((q) => q.entry.gameId == game),
      ),
    );
  }

  @override
  Future<Result<Unit, AppFailure>> markSent(List<QueueId> ids) async {
    if (markSentFailure case final failure?) return Failure(failure);
    final sent = ids.toSet();
    items.removeWhere((q) => sent.contains(q.id));
    return const Success(Unit.value);
  }
}

final class _FakeLeaderboardGateway implements ILeaderboardGateway {
  AppFailure? failure;
  int? failOnSubmitCall;
  Leaderboard? topResult;
  int submitCalls = 0;
  int topCalls = 0;

  @override
  Future<Result<Unit, AppFailure>> submit(ScoreEntry s) async {
    submitCalls++;
    final err = failure;
    if (err != null &&
        (failOnSubmitCall == null || submitCalls == failOnSubmitCall)) {
      return Failure(err);
    }
    return const Success(Unit.value);
  }

  @override
  Future<Result<Leaderboard, AppFailure>> top(LeaderboardQuery q) async {
    topCalls++;
    final err = failure;
    if (err != null) return Failure(err);
    return Success(
      topResult ?? Leaderboard(entries: const <LeaderboardEntry>[]),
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
