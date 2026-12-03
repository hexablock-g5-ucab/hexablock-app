import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/presentation/auth/auth_ui_models.dart';
import 'package:hexablock/presentation/auth/sign_in_view_model.dart';

import '../../fakes/scripted_use_case.dart';
import '../mothers/auth_input_mother.dart';

/// Scenarios for the sign-in form (UC-003 main flow, A2, A3, A7, A9). The
/// sign-in and progress sync use cases are hand-written fakes, so no request
/// leaves the test.
final class SignInViewModelTestApi {
  final ScriptedUseCase<LoginRequest, Session> _login = ScriptedUseCase(
    AuthInputMother.signedIn(),
  );
  final ScriptedUseCase<GameId, Progress> _sync = ScriptedUseCase(
    AuthInputMother.synced(),
  );
  List<GameId> _games = AuthInputMother.twoGames();
  SignInViewModel? _vm;
  bool? _busyWhilePending;

  SignInViewModel get _viewModel => _vm ??= SignInViewModel(
    login: _login,
    syncProgress: _sync,
    games: _games,
  );

  // Given

  SignInViewModelTestApi givenTheApiAcceptsTheCredentials() {
    _login.answer(AuthInputMother.signedIn());
    return this;
  }

  SignInViewModelTestApi givenTheSignInFailsWith(FailureKind kind) {
    _login.answer(AuthInputMother.failure(kind));
    return this;
  }

  SignInViewModelTestApi givenTheRegisteredGames(List<GameId> games) {
    _games = games;
    return this;
  }

  SignInViewModelTestApi givenTheProgressSyncFailsWith(FailureKind kind) {
    _sync.answer(AuthInputMother.failure(kind));
    return this;
  }

  // When

  Future<SignInViewModelTestApi> whenThePlayerSignsIn({
    String? email,
    String? password,
  }) async {
    await _viewModel.submit(
      email: email ?? AuthInputMother.email(),
      password: password ?? AuthInputMother.password(),
    );
    return this;
  }

  /// The first sign-in waits for the API while the player submits again.
  Future<SignInViewModelTestApi>
  whenThePlayerSubmitsTwiceWhileTheFirstIsPending() async {
    _login.hold();
    final first = _viewModel.submit(
      email: AuthInputMother.email(),
      password: AuthInputMother.password(),
    );
    _busyWhilePending = _viewModel.state.isBusy;
    final second = _viewModel.submit(
      email: AuthInputMother.email(),
      password: AuthInputMother.password(),
    );
    _login.release();
    await Future.wait([first, second]);
    return this;
  }

  // Then

  SignInViewModelTestApi thenThePlayerIsSignedIn() {
    expect(_viewModel.isSignedIn, isTrue);
    return this;
  }

  SignInViewModelTestApi thenThePlayerIsNotSignedIn() {
    expect(_viewModel.isSignedIn, isFalse);
    return this;
  }

  SignInViewModelTestApi thenTheFormIsNoLongerBusy() {
    expect(_viewModel.state.isBusy, isFalse);
    return this;
  }

  SignInViewModelTestApi thenTheFormWasBusyWhilePending() {
    expect(_busyWhilePending, isTrue);
    return this;
  }

  SignInViewModelTestApi thenTheFormShows(AuthFormError error) {
    expect(_viewModel.state.formError, error);
    return this;
  }

  SignInViewModelTestApi thenTheFormShowsNoError() {
    expect(_viewModel.state.formError, isNull);
    return this;
  }

  SignInViewModelTestApi thenTheFieldShows(
    AuthField field,
    AuthFieldError error,
  ) {
    expect(_viewModel.state.errorFor(field), error);
    return this;
  }

  SignInViewModelTestApi thenNoFieldShowsAnError() {
    for (final field in AuthField.values) {
      expect(_viewModel.state.errorFor(field), isNull, reason: '$field');
    }
    return this;
  }

  SignInViewModelTestApi thenNoSignInWasAttempted() {
    expect(_login.inputs, isEmpty);
    return this;
  }

  SignInViewModelTestApi thenExactlyOneSignInWasAttempted() {
    expect(_login.inputs, hasLength(1));
    return this;
  }

  SignInViewModelTestApi thenTheSignInSentTheEmail(String email) {
    expect(_login.inputs.single.email.value, email);
    return this;
  }

  SignInViewModelTestApi thenTheSignInSentThePassword(String password) {
    expect(_login.inputs.single.password, password);
    return this;
  }

  SignInViewModelTestApi thenTheProgressOfEachGameWasSyncedOnce(
    List<GameId> games,
  ) {
    expect(_sync.inputs, orderedEquals(games));
    return this;
  }

  SignInViewModelTestApi thenNoProgressWasSynced() {
    expect(_sync.inputs, isEmpty);
    return this;
  }
}
