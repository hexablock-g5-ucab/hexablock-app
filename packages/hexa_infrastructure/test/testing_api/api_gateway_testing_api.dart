import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/fake_http_adapter.dart';
import '../fakes/in_memory_session_store.dart';
import '../mothers/auth_request_mother.dart';
import '../mothers/http_reply_mother.dart';
import '../mothers/server_address_mother.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the API gateway against a scripted transport. The transport
/// is the mock of the out-of-process API: the requests it records are the
/// behaviour under test.
class ApiGatewayTestApi {
  final FakeHttpAdapter _transport = FakeHttpAdapter();
  final InMemorySessionStore _sessions = InMemorySessionStore();
  Uri _address = ServerAddressMother.production();
  Result<Object, AppFailure>? _result;

  // Server address and session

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

  ApiGatewayTestApi givenTheServerMergesTheSortProgress() =>
      _json(200, HttpReplyMother.mergedSortProgress());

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

  DioApiGateway _gateway() => DioApiGateway(
    dio: Dio()..httpClientAdapter = _transport,
    baseUrl: _address,
    session: _sessions,
  );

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
