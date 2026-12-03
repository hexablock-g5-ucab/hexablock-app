import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexablock/presentation/auth/auth_ui_models.dart';
import 'package:hexablock/presentation/auth/register_view_model.dart';

import '../../fakes/scripted_use_case.dart';
import '../mothers/auth_input_mother.dart';

/// Scenarios for the registration form (UC-003 A1). The register use case is
/// a hand-written fake, so no request leaves the test.
final class RegisterViewModelTestApi {
  final ScriptedUseCase<RegisterRequest, Unit> _register = ScriptedUseCase(
    AuthInputMother.registered(),
  );
  late final RegisterViewModel _vm = RegisterViewModel(register: _register);
  bool? _busyWhilePending;

  // Given

  RegisterViewModelTestApi givenTheApiCreatesTheAccount() {
    _register.answer(AuthInputMother.registered());
    return this;
  }

  RegisterViewModelTestApi givenTheRegistrationFailsWith(FailureKind kind) {
    _register.answer(AuthInputMother.failure(kind));
    return this;
  }

  // When

  Future<RegisterViewModelTestApi> whenThePlayerRegisters({
    String? email,
    String? password,
    String? confirmPassword,
    String? displayName,
  }) async {
    final chosen = password ?? AuthInputMother.password();
    await _vm.submit(
      email: email ?? AuthInputMother.email(),
      password: chosen,
      confirmPassword: confirmPassword ?? chosen,
      displayName: displayName ?? AuthInputMother.displayName(),
    );
    return this;
  }

  /// The first registration waits for the API while the player submits
  /// again.
  Future<RegisterViewModelTestApi>
  whenThePlayerSubmitsTwiceWhileTheFirstIsPending() async {
    _register.hold();
    Future<void> submit() => _vm.submit(
      email: AuthInputMother.email(),
      password: AuthInputMother.password(),
      confirmPassword: AuthInputMother.password(),
      displayName: AuthInputMother.displayName(),
    );
    final first = submit();
    _busyWhilePending = _vm.state.isBusy;
    final second = submit();
    _register.release();
    await Future.wait([first, second]);
    return this;
  }

  // Then

  RegisterViewModelTestApi thenTheAccountWasCreatedFor(String email) {
    expect(_vm.registeredEmail, email);
    return this;
  }

  RegisterViewModelTestApi thenNoAccountWasCreated() {
    expect(_vm.registeredEmail, isNull);
    return this;
  }

  RegisterViewModelTestApi thenTheRegistrationSent({
    required String email,
    required String password,
    required String displayName,
  }) {
    final sent = _register.inputs.single;
    expect(sent.email.value, email);
    expect(sent.password, password);
    expect(sent.displayName, displayName);
    return this;
  }

  RegisterViewModelTestApi thenNoRegistrationWasAttempted() {
    expect(_register.inputs, isEmpty);
    return this;
  }

  RegisterViewModelTestApi thenExactlyOneRegistrationWasAttempted() {
    expect(_register.inputs, hasLength(1));
    return this;
  }

  RegisterViewModelTestApi thenTheFormWasBusyWhilePending() {
    expect(_busyWhilePending, isTrue);
    return this;
  }

  RegisterViewModelTestApi thenTheFormIsNoLongerBusy() {
    expect(_vm.state.isBusy, isFalse);
    return this;
  }

  RegisterViewModelTestApi thenTheFormShows(AuthFormError error) {
    expect(_vm.state.formError, error);
    return this;
  }

  RegisterViewModelTestApi thenTheFormShowsNoError() {
    expect(_vm.state.formError, isNull);
    return this;
  }

  RegisterViewModelTestApi thenTheFieldShows(
    AuthField field,
    AuthFieldError error,
  ) {
    expect(_vm.state.errorFor(field), error);
    return this;
  }

  RegisterViewModelTestApi thenTheFieldShowsNoError(AuthField field) {
    expect(_vm.state.errorFor(field), isNull);
    return this;
  }
}
