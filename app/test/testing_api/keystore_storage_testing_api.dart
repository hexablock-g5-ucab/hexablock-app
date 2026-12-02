import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/platform/keystore_secret_storage.dart';

import '../fakes/failing_secure_storage.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the session kept in the device keystore. The plugin runs
/// against its in-memory test platform, so no real keystore is used. Every
/// call builds a new store and adapter on the same keystore, as the app does
/// after a restart.
class KeystoreStorageTestApi {
  KeystoreStorageTestApi() {
    FlutterSecureStorage.setMockInitialValues({});
  }

  FlutterSecureStorage _keystore = const FlutterSecureStorage();
  Result<Object, AppFailure>? _result;

  /// The default: the keystore is empty.
  KeystoreStorageTestApi givenNothingIsStored() => this;

  /// Saving is asynchronous, so this `given*` returns a future.
  Future<KeystoreStorageTestApi> givenAPreviousRunSavedASession() async {
    await _store().save(SessionMother.stored());
    return this;
  }

  Future<KeystoreStorageTestApi> givenThePlayerSignedOut() async {
    await _store().clear();
    return this;
  }

  KeystoreStorageTestApi givenTheKeystoreFails() {
    _keystore = FailingSecureStorage();
    return this;
  }

  Future<KeystoreStorageTestApi> whenTheSessionIsRead() async {
    _result = await _store().read();
    return this;
  }

  Future<KeystoreStorageTestApi> whenASessionIsSaved() async {
    _result = await _store().save(SessionMother.stored());
    return this;
  }

  Future<KeystoreStorageTestApi> whenTheSessionIsCleared() async {
    _result = await _store().clear();
    return this;
  }

  KeystoreStorageTestApi thenTheStoredSessionIsFound() {
    final found = _success<Optional<Session>>();
    expect(found, isA<Some<Session>>());
    expect(
      (found as Some<Session>).value.accessToken,
      SessionMother.storedToken(),
    );
    return this;
  }

  KeystoreStorageTestApi thenNoSessionIsFound() {
    expect(_success<Optional<Session>>(), isA<None<Session>>());
    return this;
  }

  KeystoreStorageTestApi thenTheFailureIs(FailureKind kind) {
    final result = _result;
    expect(result, isA<Failure<Object, AppFailure>>());
    expect((result! as Failure<Object, AppFailure>).error.kind, kind);
    return this;
  }

  LocalSessionStore _store() =>
      LocalSessionStore(KeystoreSecretStorage(_keystore));

  T _success<T extends Object>() {
    final result = _result;
    expect(result, isA<Success<T, AppFailure>>());
    return (result! as Success<T, AppFailure>).value;
  }
}
