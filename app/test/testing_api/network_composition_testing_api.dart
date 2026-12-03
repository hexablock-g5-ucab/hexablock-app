import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/composition/network_composition.dart';

import '../fakes/in_memory_secret_storage.dart';
import '../fakes/recording_transport.dart';
import '../mothers/api_address_mother.dart';
import '../mothers/api_reply_mother.dart';
import '../mothers/player_request_mother.dart';
import '../mothers/session_mother.dart';
import '../mothers/timeout_mother.dart';

/// Scenarios for the app composed against the API. The recording transport
/// is the mock of the out-of-process API: every composition gets it, so no
/// request leaves the test. The keystore plugin runs against its in-memory
/// test platform. Every call composes the app again, as after a restart.
class NetworkCompositionTestApi {
  NetworkCompositionTestApi() {
    FlutterSecureStorage.setMockInitialValues({});
  }

  final RecordingTransport _transport = RecordingTransport();
  String? _configuredAddress;
  ISecretStorage? _injectedStorage;
  Result<Object, AppFailure>? _result;
  ArgumentError? _refusal;

  // Configured address

  /// The default: no `API_BASE_URL` was given at build time.
  NetworkCompositionTestApi givenNoAddressIsConfigured() => this;

  NetworkCompositionTestApi givenTheConfiguredAddressHasAPathPrefix() {
    _configuredAddress = ApiAddressMother.withPathPrefix();
    return this;
  }

  NetworkCompositionTestApi givenTheConfiguredAddressIs(String address) {
    _configuredAddress = address;
    return this;
  }

  NetworkCompositionTestApi givenTheConfiguredAddressIsForLocalDevelopment() {
    _configuredAddress = ApiAddressMother.localDevelopment();
    return this;
  }

  // Device and server

  /// Saving is asynchronous, so this `given*` returns a future.
  Future<NetworkCompositionTestApi> givenAPreviousRunSavedASession() async {
    await _compose().sessionStore.save(SessionMother.stored());
    return this;
  }

  /// The app is composed with an in-memory device storage instead of the
  /// keystore, and a session was saved straight into that storage, not
  /// through the app, as a login screen test prepares it.
  Future<NetworkCompositionTestApi>
  givenASessionWasSavedInAnInjectedDeviceStorage() async {
    final storage = InMemorySecretStorage();
    await LocalSessionStore(storage).save(SessionMother.stored());
    _injectedStorage = storage;
    return this;
  }

  NetworkCompositionTestApi givenTheServerIssuesAToken() {
    _transport.replyWithJson(200, ApiReplyMother.accessToken());
    return this;
  }

  NetworkCompositionTestApi givenTheServerMergesTheLinesProgress() {
    _transport.replyWithJson(200, ApiReplyMother.mergedLinesProgress());
    return this;
  }

  NetworkCompositionTestApi givenTheServerRanksTheLinesPlayers() {
    _transport.replyWithJson(200, ApiReplyMother.rankedLinesPlayers());
    return this;
  }

  // Actions

  Future<NetworkCompositionTestApi> whenThePlayerSignsIn() async {
    _result = await _compose().auth.login(PlayerRequestMother.signIn());
    return this;
  }

  Future<NetworkCompositionTestApi> whenTheLinesProgressIsSynced() async {
    _result = await _compose().progress.sync(
      PlayerRequestMother.linesProgress(),
    );
    return this;
  }

  Future<NetworkCompositionTestApi> whenTheLinesLeaderboardIsRead() async {
    _result = await _compose().leaderboard.top(
      PlayerRequestMother.linesLeaderboard(),
    );
    return this;
  }

  /// Keeps the [ArgumentError] of a refused address for the `then*` methods.
  NetworkCompositionTestApi whenTheAppIsComposed() {
    try {
      _compose();
    } on ArgumentError catch (refusal) {
      _refusal = refusal;
    }
    return this;
  }

  // Outcomes

  NetworkCompositionTestApi thenItSucceeds() {
    expect(_result, isA<Success<Object, AppFailure>>());
    return this;
  }

  NetworkCompositionTestApi thenTheRequestWentTo(Uri endpoint) {
    expect(_onlyRequest().uri, endpoint);
    return this;
  }

  NetworkCompositionTestApi thenTheRequestCarriedTheStoredSession() {
    expect(_header('authorization'), SessionMother.storedBearer());
    return this;
  }

  NetworkCompositionTestApi thenTheRequestWaitsNoLongerThanAgreed() {
    final request = _onlyRequest();
    expect(request.connectTimeout, TimeoutMother.connect());
    expect(request.sendTimeout, TimeoutMother.send());
    expect(request.receiveTimeout, TimeoutMother.receive());
    return this;
  }

  NetworkCompositionTestApi thenTheAppRefusesTheAddress() {
    expect(_refusal, isA<ArgumentError>());
    return this;
  }

  /// Passes only what the scenario configured, so the defaults under test
  /// are the composition's own.
  NetworkComposition _compose() => switch ((
    _configuredAddress,
    _injectedStorage,
  )) {
    (null, null) => NetworkComposition(transport: _transport),
    (final String address, null) => NetworkComposition(
      baseUrl: address,
      transport: _transport,
    ),
    (null, final ISecretStorage storage) => NetworkComposition(
      storage: storage,
      transport: _transport,
    ),
    (final String address, final ISecretStorage storage) => NetworkComposition(
      baseUrl: address,
      storage: storage,
      transport: _transport,
    ),
  };

  RequestOptions _onlyRequest() {
    expect(_transport.requests, hasLength(1));
    return _transport.requests.single;
  }

  String? _header(String name) {
    for (final header in _onlyRequest().headers.entries) {
      if (header.key.toLowerCase() == name) return '${header.value}';
    }
    return null;
  }
}
