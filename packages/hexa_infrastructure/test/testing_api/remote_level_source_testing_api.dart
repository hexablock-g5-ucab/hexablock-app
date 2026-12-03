import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/fake_http_adapter.dart';
import '../fakes/fake_level_parser.dart';
import '../mothers/http_reply_mother.dart';
import '../mothers/level_envelope_mother.dart';
import '../mothers/server_address_mother.dart';

/// Scenarios for the remote level source against a scripted transport and a
/// catalog with a test parser. The transport is the mock of the
/// out-of-process API: the requests it records are the behaviour under test.
class RemoteLevelSourceTestApi {
  final FakeHttpAdapter _transport = FakeHttpAdapter();
  final FakeLevelParser _parser = FakeLevelParser();
  final GameCatalog _catalog = GameCatalog();
  Uri _address = ServerAddressMother.production();
  Result<List<GameSetup>, AppFailure>? _result;

  // Catalog and server address

  RemoteLevelSourceTestApi givenSortHasALevelParser() {
    _catalog.register(
      FakeGameModule(LevelEnvelopeMother.sortGame(), Some(_parser)),
    );
    return this;
  }

  /// Sort is registered, but its module offers no level parser.
  RemoteLevelSourceTestApi givenSortHasNoLevelParser() {
    _catalog.register(
      FakeGameModule(LevelEnvelopeMother.sortGame(), const None()),
    );
    return this;
  }

  RemoteLevelSourceTestApi givenTheParserRefusesTheSecondLevel() {
    _parser.refuse(LevelEnvelopeMother.secondLevel());
    return this;
  }

  RemoteLevelSourceTestApi givenTheServerAddressHasAPathPrefix() {
    _address = ServerAddressMother.withPathPrefix();
    return this;
  }

  // What the server answers

  RemoteLevelSourceTestApi givenTheServerPublishesTwoLevels() =>
      _json(200, LevelEnvelopeMother.twoPublishedSortLevels());

  RemoteLevelSourceTestApi givenNoLevelIsPublished() =>
      _json(200, LevelEnvelopeMother.noLevels());

  RemoteLevelSourceTestApi givenTheServerAnswersWithLevelsThatAreNotAList() =>
      _json(200, LevelEnvelopeMother.levelsThatAreNotAList());

  RemoteLevelSourceTestApi givenTheServerAnswersWith(List<Object?> levels) =>
      _json(200, levels);

  RemoteLevelSourceTestApi givenTheServerAnswersWithAProblem(int status) =>
      _json(
        status,
        HttpReplyMother.problem(status),
        contentType: HttpReplyMother.problemJson(),
      );

  // Actions

  Future<RemoteLevelSourceTestApi> whenTheSortLevelsAreLoaded() async {
    _result = await _source().levels(LevelEnvelopeMother.sortGame());
    return this;
  }

  // Outcomes

  /// Level id, seed and board radius of each setup, in the order handed back.
  RemoteLevelSourceTestApi thenTheSetupsAre(List<(LevelId, int, int)> setups) {
    final result = _result;
    expect(result, isA<Success<List<GameSetup>, AppFailure>>());
    final built = (result! as Success<List<GameSetup>, AppFailure>).value;
    expect([
      for (final setup in built)
        (
          switch (setup.levelId) {
            Some(:final value) => value,
            None() => null,
          },
          setup.seed,
          setup.boardRadius,
        ),
    ], equals(setups));
    return this;
  }

  RemoteLevelSourceTestApi thenThereAreNoLevels() => thenTheSetupsAre(const []);

  RemoteLevelSourceTestApi thenTheFailureIs(FailureKind kind) {
    final result = _result;
    expect(result, isA<Failure<List<GameSetup>, AppFailure>>());
    expect((result! as Failure<List<GameSetup>, AppFailure>).error.kind, kind);
    return this;
  }

  // Requests the API received

  RemoteLevelSourceTestApi thenTheRequestWas(String method, Uri url) {
    expect(_transport.requests, hasLength(1));
    expect(_transport.requests.single.method, method);
    expect(_transport.requests.single.url, url);
    return this;
  }

  RemoteLevelSourceTestApi thenNoAuthorizationWasSent() {
    expect(
      _transport.requests.single.headers.containsKey('authorization'),
      isFalse,
    );
    return this;
  }

  RemoteLevelSourceTestApi thenNoRequestWasSent() {
    expect(_transport.requests, isEmpty);
    return this;
  }

  RemoteLevelSource _source() => RemoteLevelSource(
    dio: Dio()..httpClientAdapter = _transport,
    baseUrl: _address,
    catalog: _catalog,
  );

  RemoteLevelSourceTestApi _json(
    int status,
    Object body, {
    String? contentType,
  }) {
    _transport.replyWithJson(
      status,
      body,
      contentType: contentType ?? HttpReplyMother.json(),
    );
    return this;
  }
}
