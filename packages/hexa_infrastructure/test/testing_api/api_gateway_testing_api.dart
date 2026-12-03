import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/fake_http_adapter.dart';
import '../fakes/in_memory_session_store.dart';
import '../mothers/auth_request_mother.dart';
import '../mothers/http_reply_mother.dart';
import '../mothers/progress_mother.dart';
import '../mothers/server_address_mother.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the API gateway against a scripted transport. The transport
/// is the mock of the out-of-process API: the requests it records are the
/// behaviour under test.
class ApiGatewayTestApi {
  final FakeHttpAdapter _transport = FakeHttpAdapter();
  final InMemorySessionStore _sessions = InMemorySessionStore();
  Uri _address = ServerAddressMother.production();
  int? _leaderboardLimit;
  DateTime Function() _now = ProgressMother.syncInstant;
  Result<Object, AppFailure>? _result;
  ArgumentError? _refusal;

  // Clock, server address and session

  /// The device clock reads local time, as `DateTime.now()` does.
  ApiGatewayTestApi givenTheClockReadsLocalTime() {
    _now = ProgressMother.localSyncInstant;
    return this;
  }

  ApiGatewayTestApi givenTheServerAddressHasAPathPrefix() {
    _address = ServerAddressMother.withPathPrefix();
    return this;
  }

  ApiGatewayTestApi givenASignedInPlayer() {
    _sessions.hold(SessionMother.stored());
    return this;
  }

  /// The default: nothing is stored.
  ApiGatewayTestApi givenASignedOutPlayer() => this;

  ApiGatewayTestApi givenTheSessionCannotBeRead() {
    _sessions.failEveryRead();
    return this;
  }

  // What the server answers

  ApiGatewayTestApi givenTheServerIssuesAToken() =>
      _json(200, HttpReplyMother.accessToken());

  ApiGatewayTestApi givenTheServerAnswersWithoutAToken() =>
      _json(200, HttpReplyMother.withoutAccessToken());

  ApiGatewayTestApi givenTheServerAnswersWithAnEmptyToken() =>
      _json(200, HttpReplyMother.emptyAccessToken());

  ApiGatewayTestApi givenTheServerCreatesTheAccount() =>
      _json(201, HttpReplyMother.profile());

  ApiGatewayTestApi givenTheServerMergesTheLinesProgress() =>
      _json(200, HttpReplyMother.mergedLinesProgress());

  ApiGatewayTestApi givenTheServerMergesTheEndlessProgressWithLevels() =>
      _json(200, HttpReplyMother.mergedProgressWithLevelsOfAnEndlessGame());

  ApiGatewayTestApi givenAnotherDeviceCompletedASecondSortLevel() =>
      _json(200, HttpReplyMother.mergedSortProgressFromTwoDevices());

  ApiGatewayTestApi givenTheServerKeepsASortLevelThatIsNotCompleted() =>
      _json(200, HttpReplyMother.mergedSortProgressWithAnUncompletedLevel());

  ApiGatewayTestApi givenTheServerHasNoSortLevels() =>
      _json(200, HttpReplyMother.mergedSortProgressWithoutLevels());

  ApiGatewayTestApi givenTheServerKeepsCompletedLevelsInTheGameData() =>
      _json(200, HttpReplyMother.mergedSortProgressWithCompletedInData());

  ApiGatewayTestApi givenTheServerAnswersWithALevelWithoutId() =>
      _json(200, HttpReplyMother.mergedSortProgressWithALevelWithoutId());

  ApiGatewayTestApi givenTheServerAnswersWithABlankCompletedLevel() =>
      _json(200, HttpReplyMother.mergedSortProgressWithABlankCompletedLevel());

  ApiGatewayTestApi givenAPlayerIsRankedWithZeroPoints() =>
      _json(200, HttpReplyMother.leaderboardWithAZeroScore());

  ApiGatewayTestApi givenTheServerAnswersWithATextCompletionDate() =>
      _json(200, HttpReplyMother.mergedSortProgressWithATextCompletionDate());

  ApiGatewayTestApi givenTheServerRecordsTheLinesScore() =>
      _json(201, HttpReplyMother.recordedLinesScore());

  ApiGatewayTestApi givenTheServerRecordsTheSortLevelScore() =>
      _json(201, HttpReplyMother.recordedSortLevelScore());

  ApiGatewayTestApi givenTheServerAnswersWithAScoreOfAnotherGame() =>
      _json(201, HttpReplyMother.recordedScoreOfAnotherGame());

  ApiGatewayTestApi givenTwoPlayersAreRanked() =>
      _json(200, HttpReplyMother.rankedLinesPlayers());

  ApiGatewayTestApi givenNobodyHasScored() =>
      _json(200, HttpReplyMother.emptyLeaderboard());

  ApiGatewayTestApi givenTheServerAnswersWithALeaderboardThatIsNotAList() =>
      _json(200, HttpReplyMother.leaderboardThatIsNotAList());

  ApiGatewayTestApi givenTheServerAnswersWithARowWithoutADisplayName() =>
      _json(200, HttpReplyMother.leaderboardWithARowWithoutDisplayName());

  ApiGatewayTestApi givenTheServerAnswersWithANegativeRankedScore() =>
      _json(200, HttpReplyMother.leaderboardWithANegativeScore());

  // Gateway configuration

  ApiGatewayTestApi givenTheLeaderboardLimitIs(int limit) {
    _leaderboardLimit = limit;
    return this;
  }

  ApiGatewayTestApi givenTheServerAnswersWithProgressOfAnotherGame() =>
      _json(200, HttpReplyMother.mergedProgressOfAnotherGame());

  ApiGatewayTestApi givenTheServerAnswersWithATextBestScore() =>
      _json(200, HttpReplyMother.mergedProgressWithTextBestScore());

  ApiGatewayTestApi givenTheServerAnswersWithGameDataThatIsNotAnObject() =>
      _json(200, HttpReplyMother.mergedProgressWithListData());

  ApiGatewayTestApi givenTheServerAnswersWithLevelsThatAreNotAList() =>
      _json(200, HttpReplyMother.mergedProgressWithObjectLevels());

  ApiGatewayTestApi givenTheServerAnswersWithAProblem(int status) => _json(
    status,
    HttpReplyMother.problem(status),
    contentType: HttpReplyMother.problemJson(),
  );

  /// Something in front of the API answers [status] with an HTML page.
  ApiGatewayTestApi givenAPageIsAnswered(int status) {
    _transport.replyWithText(
      status,
      HttpReplyMother.page(),
      contentType: HttpReplyMother.html(),
    );
    return this;
  }

  ApiGatewayTestApi givenTheConnectionTimesOut() {
    _transport.failWith(DioExceptionType.connectionTimeout);
    return this;
  }

  ApiGatewayTestApi givenThereIsNoConnection() {
    _transport.failWith(DioExceptionType.connectionError);
    return this;
  }

  // Actions

  Future<ApiGatewayTestApi> whenThePlayerSignsIn() async {
    _result = await _gateway().login(AuthRequestMother.signIn());
    return this;
  }

  Future<ApiGatewayTestApi> whenThePlayerRegisters() async {
    _result = await _gateway().register(AuthRequestMother.registration());
    return this;
  }

  Future<ApiGatewayTestApi> whenTheProgressIsSynced(Progress progress) async {
    _result = await _gateway().sync(progress);
    return this;
  }

  Future<ApiGatewayTestApi> whenTheScoreIsSubmitted(ScoreEntry score) async {
    _result = await _gateway().submit(score);
    return this;
  }

  Future<ApiGatewayTestApi> whenTheLeaderboardIsRead(
    LeaderboardQuery query,
  ) async {
    _result = await _gateway().top(query);
    return this;
  }

  /// Keeps the [ArgumentError] of a refused limit for the `then*` methods.
  ApiGatewayTestApi whenTheGatewayIsBuilt() {
    try {
      _gateway();
    } on ArgumentError catch (refusal) {
      _refusal = refusal;
    }
    return this;
  }

  // Outcomes

  ApiGatewayTestApi thenTheSessionHoldsTheIssuedToken() {
    expect(_success<Session>().accessToken, SessionMother.issuedToken());
    return this;
  }

  ApiGatewayTestApi thenTheAccountIsCreated() {
    expect(_success<Unit>(), same(Unit.value));
    return this;
  }

  ApiGatewayTestApi thenTheMergedProgressIs(
    GameId gameId,
    Map<String, Object> data,
  ) {
    final progress = _success<Progress>();
    expect(progress.gameId, gameId);
    expect(progress.data, equals(data));
    return this;
  }

  /// The merged data is handed to a fresh `LevelProgress`, as
  /// `SaveProgressUseCase` does after a sync, and it must read it.
  ApiGatewayTestApi thenTheLevelProgressRestores(Set<LevelId> completed) {
    final model = LevelProgress()..restore(_success<Progress>().data);
    expect(model.completed, equals(completed));
    return this;
  }

  ApiGatewayTestApi thenTheScoreIsAccepted() {
    expect(_success<Unit>(), same(Unit.value));
    return this;
  }

  /// Display names and scores, in the order the gateway handed them back.
  ApiGatewayTestApi thenTheLeaderboardIs(List<(String, int)> entries) {
    expect([
      for (final entry in _success<Leaderboard>().entries)
        (entry.displayName, entry.score.value),
    ], equals(entries));
    return this;
  }

  ApiGatewayTestApi thenTheLeaderboardIsEmpty() {
    expect(_success<Leaderboard>().entries, isEmpty);
    return this;
  }

  ApiGatewayTestApi thenTheGatewayIsRefused() {
    expect(_refusal, isA<ArgumentError>());
    return this;
  }

  ApiGatewayTestApi thenTheFailureIs(FailureKind kind) {
    final result = _result;
    expect(result, isA<Failure<Object, AppFailure>>());
    expect((result! as Failure<Object, AppFailure>).error.kind, kind);
    return this;
  }

  // Requests the API received

  ApiGatewayTestApi thenTheRequestWas(String method, Uri url) {
    expect(_transport.requests, hasLength(1));
    expect(_transport.requests.single.method, method);
    expect(_transport.requests.single.url, url);
    return this;
  }

  ApiGatewayTestApi thenTheRequestBodyWas(Map<String, Object> body) {
    expect(_transport.requests.single.body, equals(body));
    return this;
  }

  /// The completion date of the only level sent is UTC text (ending in `Z`)
  /// for the same moment as [instant], whatever the machine's time zone.
  ApiGatewayTestApi thenTheCompletionWasSentInUtcAt(DateTime instant) {
    final body = _transport.requests.single.body! as Map<String, Object?>;
    final level =
        (body['levels']! as List<Object?>).single! as Map<String, Object?>;
    final completedAt = level['completedAt']! as String;
    expect(completedAt, endsWith('Z'));
    expect(DateTime.parse(completedAt).isAtSameMomentAs(instant), isTrue);
    return this;
  }

  ApiGatewayTestApi thenTheStoredTokenWasSent() {
    expect(
      _transport.requests.single.headers['authorization'],
      'Bearer ${SessionMother.storedToken()}',
    );
    return this;
  }

  ApiGatewayTestApi thenNoAuthorizationWasSent() {
    expect(
      _transport.requests.single.headers.containsKey('authorization'),
      isFalse,
    );
    return this;
  }

  ApiGatewayTestApi thenNoRequestWasSent() {
    expect(_transport.requests, isEmpty);
    return this;
  }

  /// Passes a limit only when the scenario configured one, so the default
  /// under test is the gateway's own. The level games are the default too.
  DioApiGateway _gateway() => switch (_leaderboardLimit) {
    null => DioApiGateway(
      dio: Dio()..httpClientAdapter = _transport,
      baseUrl: _address,
      session: _sessions,
      now: _now,
    ),
    final int limit => DioApiGateway(
      dio: Dio()..httpClientAdapter = _transport,
      baseUrl: _address,
      session: _sessions,
      now: _now,
      leaderboardLimit: limit,
    ),
  };

  T _success<T extends Object>() {
    final result = _result;
    expect(result, isA<Success<T, AppFailure>>());
    return (result! as Success<T, AppFailure>).value;
  }

  ApiGatewayTestApi _json(int status, Object body, {String? contentType}) {
    _transport.replyWithJson(
      status,
      body,
      contentType: contentType ?? HttpReplyMother.json(),
    );
    return this;
  }
}
