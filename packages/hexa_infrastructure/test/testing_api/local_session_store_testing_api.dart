import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/in_memory_secret_storage.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the session kept on the device. Every call builds a new
/// store on the same device storage, as the app does after a restart.
class LocalSessionStoreTestApi {
  ISecretStorage _device = InMemorySecretStorage();
  Result<Object, AppFailure>? _result;
  StateError? _defect;

  LocalSessionStoreTestApi givenNothingIsStored() => this;

  /// Saving is asynchronous, so this `given*` returns a future.
  Future<LocalSessionStoreTestApi> givenAPreviousRunSavedASession() async {
    await _store().save(SessionMother.stored());
    return this;
  }

  Future<LocalSessionStoreTestApi> givenAPreviousRunSavedAnEmptyToken() async {
    await _store().save(SessionMother.withEmptyToken());
    return this;
  }

  Future<LocalSessionStoreTestApi> givenThePlayerSignedOut() async {
    await _store().clear();
    return this;
  }

  LocalSessionStoreTestApi givenTheDeviceStorageFails() {
    _device = FailingSecretStorage();
    return this;
  }

  LocalSessionStoreTestApi givenTheStorageAdapterHasADefect() {
    _device = DefectiveSecretStorage();
    return this;
  }

  Future<LocalSessionStoreTestApi> whenTheSessionIsRead() async {
    _result = await _store().read();
    return this;
  }

  Future<LocalSessionStoreTestApi> whenASessionIsSaved() async {
    _result = await _store().save(SessionMother.stored());
    return this;
  }

  Future<LocalSessionStoreTestApi> whenTheSessionIsCleared() async {
    _result = await _store().clear();
    return this;
  }

  /// Keeps a [StateError] for the `then*` methods.
  Future<LocalSessionStoreTestApi>
  whenTheSessionIsReadDespiteTheDefect() async {
    try {
      _result = await _store().read();
    } on StateError catch (error) {
      _defect = error;
    }
    return this;
  }

  LocalSessionStoreTestApi thenTheStoredSessionIsFound() {
    final found = _success<Optional<Session>>();
    expect(found, isA<Some<Session>>());
    expect(
      (found as Some<Session>).value.accessToken,
      SessionMother.storedToken(),
    );
    return this;
  }

  LocalSessionStoreTestApi thenNoSessionIsFound() {
    expect(_success<Optional<Session>>(), isA<None<Session>>());
    return this;
  }

  LocalSessionStoreTestApi thenItIsConfirmed() {
    expect(_success<Unit>(), same(Unit.value));
    return this;
  }

  LocalSessionStoreTestApi thenTheFailureIs(FailureKind kind) {
    final result = _result;
    expect(result, isA<Failure<Object, AppFailure>>());
    expect((result! as Failure<Object, AppFailure>).error.kind, kind);
    return this;
  }

  LocalSessionStoreTestApi thenTheDefectPropagates() {
    expect(_defect, isA<StateError>());
    expect(_result, isNull);
    return this;
  }

  LocalSessionStore _store() => LocalSessionStore(_device);

  T _success<T extends Object>() {
    final result = _result;
    expect(result, isA<Success<T, AppFailure>>());
    return (result! as Success<T, AppFailure>).value;
  }
}
