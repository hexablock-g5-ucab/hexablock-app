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
  late final AuthComposition _auth = AuthComposition.from(
    _network,
    _persistence,
    games: AuthReplyMother.linesOnly(),
    logger: DebugLogger(_logLines.add),
  );

  // Given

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
