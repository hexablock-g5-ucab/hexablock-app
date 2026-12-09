import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/composition/auth_composition.dart';
import 'package:hexablock/composition/network_composition.dart';
import 'package:hexablock/composition/persistence_composition.dart';

import '../fakes/in_memory_secret_storage.dart';
import '../fakes/recording_transport.dart';
import '../mothers/account_data_mother.dart';
import '../mothers/auth_reply_mother.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the auth side of the composition root, wired to the real
/// gateway, session store and progress store. The recording transport is
/// the mock of the out-of-process API, so no request leaves the test; the
/// device storage and the database live in memory.
class AuthCompositionTestApi {
  AuthCompositionTestApi() {
    addTearDown(_persistence.close);
  }

  final RecordingTransport _transport = RecordingTransport();
  final List<String> _logLines = [];
  late final NetworkComposition _network = NetworkComposition(
    storage: InMemorySecretStorage(),
    transport: _transport,
  );
  final PersistenceComposition _persistence = PersistenceComposition(
    executor: NativeDatabase.memory(),
  );
  List<GameId> _games = AuthReplyMother.linesOnly();
  int _requestsBeforeLastAction = 0;
  late final AuthComposition _auth = AuthComposition.from(
    _network,
    _persistence,
    games: _games,
    logger: DebugLogger(_logLines.add),
  );

  // Given

  /// Signs in and out over Lines, Sort and Merge, like the suite. Call it
  /// before anything else.
  AuthCompositionTestApi givenEveryGameOfTheSuite() {
    _games = AccountDataMother.everyGame();
    return this;
  }

  /// Player A is signed in and has progress in every game on the device.
  Future<AuthCompositionTestApi> givenPlayerAIsSignedInWithProgress() async {
    await givenThePlayerIsSignedIn();
    for (final progress in AccountDataMother.playerAProgress()) {
      await _persistence.progress.save(progress);
    }
    return this;
  }

  /// A guest has played Lines on the device and never signed in.
  Future<AuthCompositionTestApi> givenAGuestHasLinesProgress() async {
    await _persistence.progress.save(AccountDataMother.guestLinesProgress());
    return this;
  }

  /// Player A signed out while the API was reachable.
  Future<AuthCompositionTestApi> givenPlayerASignedOut() async {
    for (final game in _games) {
      _transport.replyWithJson(200, AccountDataMother.playerAMergedReply(game));
    }
    await whenThePlayerSignsOut();
    return this;
  }

  /// The API signs in a brand-new account B, with no progress of its own.
  AuthCompositionTestApi givenTheApiSignsInANewAccount() {
    _transport.replyWithJson(200, AuthReplyMother.accessToken());
    for (final game in _games) {
      _transport.replyWithJson(200, AccountDataMother.newAccountReply(game));
    }
    return this;
  }

  /// The API merges the progress that sign out sends for every game.
  AuthCompositionTestApi givenTheApiMergesTheProgressOnSignOut() {
    for (final game in _games) {
      _transport.replyWithJson(200, AccountDataMother.playerAMergedReply(game));
    }
    return this;
  }

  AuthCompositionTestApi givenTheApiAcceptsTheSignInAndMergesTheProgress() {
    _transport
      ..replyWithJson(200, AuthReplyMother.accessToken())
      ..replyWithJson(200, AuthReplyMother.mergedLinesProgress());
    return this;
  }

  AuthCompositionTestApi givenTheApiCreatesTheAccount() {
    _transport.replyWithJson(201, AuthReplyMother.registeredProfile());
    return this;
  }

  Future<AuthCompositionTestApi> givenThePlayerIsSignedIn() async {
    await _network.sessionStore.save(SessionMother.stored());
    return this;
  }

  // When

  Future<AuthCompositionTestApi> whenThePlayerSignsOut() async {
    await _auth.createAccountViewModel().signOut();
    return this;
  }

  Future<AuthCompositionTestApi> whenThePlayerSignsIn() async {
    _requestsBeforeLastAction = _transport.requests.length;
    await _auth.createSignInViewModel().submit(
      email: AuthReplyMother.email(),
      password: AuthReplyMother.password(),
    );
    return this;
  }

  Future<AuthCompositionTestApi> whenThePlayerRegisters() async {
    await _auth.createRegisterViewModel().submit(
      email: AuthReplyMother.email(),
      password: AuthReplyMother.password(),
      confirmPassword: AuthReplyMother.password(),
      displayName: AuthReplyMother.displayName(),
    );
    return this;
  }

  // Then

  Future<AuthCompositionTestApi> thenTheIssuedSessionIsStored() async {
    final stored = await _network.sessionStore.read();
    expect(stored, isA<Success<Optional<Session>, AppFailure>>());
    final session = (stored as Success<Optional<Session>, AppFailure>).value;
    expect(session, isA<Some<Session>>());
    expect(
      (session as Some<Session>).value.accessToken,
      AuthReplyMother.accessToken()['accessToken'],
    );
    return this;
  }

  Future<AuthCompositionTestApi> thenNoSessionIsStored() async {
    final stored = await _network.sessionStore.read();
    expect(stored, isA<Success<Optional<Session>, AppFailure>>());
    expect(
      (stored as Success<Optional<Session>, AppFailure>).value,
      isA<None<Session>>(),
    );
    return this;
  }

  AuthCompositionTestApi thenTheLinesProgressWasSentWithTheIssuedToken() {
    expect(_transport.requests, hasLength(2));
    final sync = _transport.requests[1];
    expect(sync.method, 'PUT');
    expect(sync.uri.path, endsWith(AuthReplyMother.linesProgressPath()));
    final authorization = [
      for (final header in sync.headers.entries)
        if (header.key.toLowerCase() == 'authorization') '${header.value}',
    ];
    expect(authorization, [AuthReplyMother.issuedBearer()]);
    return this;
  }

  /// Each progress sync of the last sign-in sent a fresh install's progress:
  /// a best of 0, no game data and no levels (BR-003-13).
  AuthCompositionTestApi thenNothingOfPlayerAWasUploaded() {
    final syncs = [
      for (final request in _transport.requests.skip(_requestsBeforeLastAction))
        if (request.method == 'PUT') request,
    ];
    expect(syncs, hasLength(_games.length));
    for (final sync in syncs) {
      final body = sync.data as Map<String, Object?>;
      expect(body['bestScore'], 0, reason: sync.uri.path);
      expect(body['data'], isEmpty, reason: sync.uri.path);
      expect(body.containsKey('levels'), isFalse, reason: sync.uri.path);
    }
    return this;
  }

  /// The first sign-in uploaded the guest's Lines best (UC-003 resolved
  /// decision: sync after sign-in).
  AuthCompositionTestApi thenTheGuestBestWasUploaded() {
    final sync = _transport.requests.singleWhere((r) => r.method == 'PUT');
    expect(
      (sync.data as Map<String, Object?>)['bestScore'],
      AccountDataMother.guestLinesBest(),
    );
    return this;
  }

  AuthCompositionTestApi thenOnlyTheRegistrationWasSent() {
    expect(_transport.requests, hasLength(1));
    expect(_transport.requests.single.method, 'POST');
    expect(_transport.requests.single.uri.path, endsWith('/auth/register'));
    return this;
  }

  AuthCompositionTestApi thenTheSignInWasLogged() {
    expect(_logLines, anyElement(contains('LoginUseCase')));
    return this;
  }

  AuthCompositionTestApi thenTheSignOutWasLogged() {
    expect(_logLines, anyElement(contains('SignOutUseCase')));
    return this;
  }

  AuthCompositionTestApi thenNoLogLineContainsTheStoredToken() {
    expect(_logLines, isNotEmpty);
    for (final line in _logLines) {
      expect(line, isNot(contains(SessionMother.storedToken())));
    }
    return this;
  }

  AuthCompositionTestApi thenNoLogLineContainsThePassword() {
    expect(_logLines, isNotEmpty);
    for (final line in _logLines) {
      expect(line, isNot(contains(AuthReplyMother.password())));
    }
    return this;
  }
}
