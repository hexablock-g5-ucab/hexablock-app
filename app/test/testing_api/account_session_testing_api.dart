import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:hexablock/composition/network_composition.dart';
import 'package:hexablock/composition/suite_composition.dart';
import 'package:hexablock/main.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/in_memory_secret_storage.dart';
import '../fakes/recording_transport.dart';
import '../mothers/session_mother.dart';

/// Scenarios for the profile button of Home on the production suite (UC-003
/// A4, A11). The device storage lives in memory and the recording transport
/// stands in for the API, so no request leaves the test.
final class AccountSessionTestApi {
  AccountSessionTestApi(this._tester);

  final WidgetTester _tester;
  final RecordingTransport _transport = RecordingTransport();
  late final NetworkComposition _network = NetworkComposition(
    storage: InMemorySecretStorage(),
    transport: _transport,
  );

  static const _homeProfile = Key('home-auth');
  static const _accountStatus = Key('account-status');
  static const _accountSignOut = Key('account-sign-out');
  static const _signInSubmit = Key('sign-in-submit');

  // Given

  Future<AccountSessionTestApi> givenThePlayerIsSignedIn() async {
    await _network.sessionStore.save(SessionMother.stored());
    return this;
  }

  Future<AccountSessionTestApi> givenHomeIsOpen() async {
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = const Size(900, 1000);
    addTearDown(_tester.view.resetPhysicalSize);
    addTearDown(_tester.view.resetDevicePixelRatio);
    final suite = SuiteComposition(
      network: _network,
      progress: InMemoryProgressRepository(),
      scores: InMemoryScoreQueue(),
      audio: AudioManager(),
    );
    addTearDown(suite.settings.dispose);
    await _tester.pumpWidget(
      MyApp(providers: suite.providers, settings: suite.settings),
    );
    await _tester.pumpAndSettle();
    return this;
  }

  Future<AccountSessionTestApi> givenThePlayerOpenedTheProfile() async {
    await _tap(_homeProfile);
    return this;
  }

  Future<AccountSessionTestApi> givenThePlayerSignedOut() async {
    await _tap(_accountSignOut);
    return this;
  }

  // When

  Future<AccountSessionTestApi> whenThePlayerOpensTheProfile() async {
    await _tap(_homeProfile);
    return this;
  }

  Future<AccountSessionTestApi> whenThePlayerTapsSignOut() async {
    await _tap(_accountSignOut);
    return this;
  }

  // Then

  AccountSessionTestApi thenTheAccountViewIsVisible() {
    expect(find.byKey(_accountStatus), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsOneWidget);
    expect(find.byKey(_signInSubmit), findsNothing);
    return this;
  }

  AccountSessionTestApi thenTheSignInFormIsVisible() {
    expect(find.byKey(_signInSubmit), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsNothing);
    return this;
  }

  AccountSessionTestApi thenHomeIsVisible() {
    expect(find.byKey(_homeProfile), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsNothing);
    expect(find.byKey(_signInSubmit), findsNothing);
    return this;
  }

  Future<AccountSessionTestApi> thenNoSessionIsStored() async {
    final stored = await _network.sessionStore.read();
    expect(
      stored,
      isA<Success<Optional<Session>, AppFailure>>().having(
        (s) => s.value,
        'session',
        isA<None<Session>>(),
      ),
    );
    return this;
  }

  AccountSessionTestApi thenNothingWasSentToTheApi() {
    expect(_transport.requests, isEmpty);
    return this;
  }

  // Helpers

  Future<void> _tap(Key key) async {
    final target = find.byKey(key);
    await _tester.ensureVisible(target);
    await _tester.tap(target);
    await _tester.pumpAndSettle();
  }
}
