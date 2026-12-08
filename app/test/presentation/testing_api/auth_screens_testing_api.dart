import 'package:flutter_test/flutter_test.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:hexablock/presentation/auth/account_view_model.dart';
import 'package:hexablock/presentation/auth/auth_ui_models.dart';
import 'package:hexablock/presentation/auth/register_view_model.dart';
import 'package:hexablock/presentation/auth/sign_in_view_model.dart';
import 'package:hexablock/presentation/screens/sign_in_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scripted_use_case.dart';
import '../mothers/auth_input_mother.dart';

/// Scenarios for the sign-in and registration screens. The use cases are
/// hand-written fakes, so no request leaves the test. Widgets are found by
/// key, so the scenarios hold in every language.
final class AuthScreensTestApi {
  AuthScreensTestApi(this._tester);

  final WidgetTester _tester;

  final ScriptedUseCase<LoginRequest, Session> _login = ScriptedUseCase(
    AuthInputMother.signedIn(),
  );
  final ScriptedUseCase<GameId, Progress> _sync = ScriptedUseCase(
    AuthInputMother.synced(),
  );
  final ScriptedUseCase<RegisterRequest, Unit> _register = ScriptedUseCase(
    AuthInputMother.registered(),
  );
  final ScriptedUseCase<Unit, bool> _hasSession = ScriptedUseCase(
    AuthInputMother.sessionStored(),
  );
  final ScriptedUseCase<Unit, Unit> _signOut = ScriptedUseCase(
    AuthInputMother.signedOut(),
  );
  int _signedInCalls = 0;
  int _signedOutCalls = 0;
  final List<String> _messages = [];

  static const _signInEmail = Key('sign-in-email');
  static const _signInPassword = Key('sign-in-password');
  static const _signInSubmit = Key('sign-in-submit');
  static const _signInOpenRegister = Key('sign-in-open-register');
  static const _signInFormError = Key('sign-in-form-error');
  static const _signInNotice = Key('sign-in-notice');
  static const _registerEmail = Key('register-email');
  static const _registerPassword = Key('register-password');
  static const _registerConfirmPassword = Key('register-confirm-password');
  static const _registerDisplayName = Key('register-display-name');
  static const _registerSubmit = Key('register-submit');
  static const _accountStatus = Key('account-status');
  static const _accountSignOut = Key('account-sign-out');
  static const _accountSignOutError = Key('account-sign-out-error');

  // Given

  AuthScreensTestApi givenTheApiAcceptsTheCredentials() {
    _login.answer(AuthInputMother.signedIn());
    return this;
  }

  AuthScreensTestApi givenTheSignInFailsWith(FailureKind kind) {
    _login.answer(AuthInputMother.failure(kind));
    return this;
  }

  AuthScreensTestApi givenTheApiCreatesTheAccount() {
    _register.answer(AuthInputMother.registered());
    return this;
  }

  Future<AuthScreensTestApi> givenTheSignInScreenIsOpen({
    AuthNotice? notice,
  }) async {
    _useSmallPhone();
    await _tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: SignInScreen(
          createViewModel: _createSignInViewModel,
          createRegisterViewModel: () => RegisterViewModel(register: _register),
          onSignedIn: () => _signedInCalls++,
          notice: notice,
        ),
      ),
    );
    await _tester.pumpAndSettle();
    return this;
  }

  AuthScreensTestApi givenTheSessionCannotBeRead() {
    _hasSession.answer(AuthInputMother.failure(FailureKind.unavailable));
    return this;
  }

  AuthScreensTestApi givenSigningOutIsSlow() {
    _signOut.hold();
    return this;
  }

  AuthScreensTestApi givenSigningOutFailsWith(FailureKind kind) {
    _signOut.answer(AuthInputMother.failure(kind));
    return this;
  }

  /// The profile route of Home: the account view with a session, the
  /// sign-in form without one (A4, A11).
  Future<AuthScreensTestApi> givenTheAccountScreenIsOpen() async {
    _useSmallPhone();
    await _tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: AccountScreen(
          createViewModel: () =>
              AccountViewModel(hasSession: _hasSession, signOut: _signOut),
          createSignInViewModel: _createSignInViewModel,
          createRegisterViewModel: () => RegisterViewModel(register: _register),
          onSignedIn: () => _signedInCalls++,
          onSignedOut: () => _signedOutCalls++,
        ),
      ),
    );
    await _tester.pumpAndSettle();
    return this;
  }

  Future<AuthScreensTestApi> givenThePlayerTypedTheirCredentials() async {
    await _type(_signInEmail, AuthInputMother.email());
    await _type(_signInPassword, AuthInputMother.password());
    return this;
  }

  Future<AuthScreensTestApi> givenThePlayerTypedAnInvalidEmail() async {
    await _type(_signInEmail, AuthInputMother.invalidEmail());
    await _type(_signInPassword, AuthInputMother.password());
    return this;
  }

  Future<AuthScreensTestApi> givenThePlayerTriedToSignIn() async {
    await _tap(_signInSubmit);
    return this;
  }

  Future<AuthScreensTestApi> givenThePlayerOpenedTheRegisterForm() async {
    await _tap(_signInOpenRegister);
    return this;
  }

  Future<AuthScreensTestApi> givenThePlayerFilledTheRegisterForm() async {
    await _type(_registerEmail, AuthInputMother.email());
    await _type(_registerPassword, AuthInputMother.password());
    await _type(_registerConfirmPassword, AuthInputMother.password());
    await _type(_registerDisplayName, AuthInputMother.displayName());
    return this;
  }

  // When

  Future<AuthScreensTestApi> whenThePlayerTapsSignIn() async {
    await _tap(_signInSubmit);
    return this;
  }

  Future<AuthScreensTestApi> whenThePlayerTapsCreateAccount() async {
    await _tap(_registerSubmit);
    return this;
  }

  /// The game flow opens sign-in with a notice, for example after a `401`
  /// during progress sync.
  Future<AuthScreensTestApi> whenTheSignInScreenOpensWith(AuthNotice notice) =>
      givenTheSignInScreenIsOpen(notice: notice);

  Future<AuthScreensTestApi> whenThePlayerOpensTheRegisterForm() async {
    await _tap(_signInOpenRegister);
    return this;
  }

  Future<AuthScreensTestApi> whenThePlayerTapsSignOut() async {
    await _tap(_accountSignOut);
    return this;
  }

  /// Taps sign out again while the first request is still pending, then
  /// lets it finish.
  Future<AuthScreensTestApi> whenThePlayerTapsSignOutTwice() async {
    final button = find.byKey(_accountSignOut);
    await _tester.tap(button);
    await _tester.pump();
    await _tester.tap(button, warnIfMissed: false);
    await _tester.pump();
    _signOut.release();
    await _tester.pumpAndSettle();
    return this;
  }

  /// The profile route opens while the session store is read.
  Future<AuthScreensTestApi> whenTheAccountScreenOpens() =>
      givenTheAccountScreenIsOpen();

  /// Resolves the text of every field error, form error and notice.
  Future<AuthScreensTestApi> whenEveryAuthMessageIsShownIn(
    String language,
  ) async {
    await _tester.pumpWidget(
      MaterialApp(
        locale: Locale(language),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Builder(
          builder: (context) {
            final text = context.l10n;
            _messages
              ..clear()
              ..addAll([
                for (final error in AuthFieldError.values)
                  text.authFieldError(error),
                for (final error in AuthFormError.values)
                  text.authFormError(error),
                for (final notice in AuthNotice.values) text.authNotice(notice),
                text.auth_errorSignOutFailed,
              ]);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return this;
  }

  // Then

  AuthScreensTestApi thenTheCallerIsToldThePlayerSignedIn() {
    expect(_signedInCalls, 1);
    return this;
  }

  AuthScreensTestApi thenTheCallerIsNotToldAnything() {
    expect(_signedInCalls, 0);
    return this;
  }

  AuthScreensTestApi thenTheFormErrorIsVisible() {
    expect(find.byKey(_signInFormError), findsOneWidget);
    return this;
  }

  AuthScreensTestApi thenNoFormErrorIsVisible() {
    expect(find.byKey(_signInFormError), findsNothing);
    return this;
  }

  AuthScreensTestApi thenNoSignInFieldShowsAnError() {
    for (final key in [_signInEmail, _signInPassword]) {
      final field = _tester.widget<TextField>(find.byKey(key));
      expect(field.decoration?.errorText, isNull, reason: '$key');
    }
    return this;
  }

  AuthScreensTestApi thenTheAccountViewIsVisible() {
    expect(find.byKey(_accountStatus), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsOneWidget);
    return this;
  }

  AuthScreensTestApi thenTheSignInFormIsVisible() {
    expect(find.byKey(_signInSubmit), findsOneWidget);
    expect(find.byKey(_accountSignOut), findsNothing);
    return this;
  }

  AuthScreensTestApi thenTheSignOutErrorIsVisible() {
    expect(find.byKey(_accountSignOutError), findsOneWidget);
    return this;
  }

  AuthScreensTestApi thenTheCallerIsNotToldThePlayerSignedOut() {
    expect(_signedOutCalls, 0);
    return this;
  }

  AuthScreensTestApi thenTheCallerIsToldThePlayerSignedOut() {
    expect(_signedOutCalls, 1);
    return this;
  }

  AuthScreensTestApi thenSignOutWasRequestedOnce() {
    expect(_signOut.inputs, hasLength(1));
    return this;
  }

  AuthScreensTestApi thenTheSignInNoticeIsVisible() {
    expect(find.byKey(_signInNotice), findsOneWidget);
    return this;
  }

  AuthScreensTestApi thenTheSignInNoticeSays(AuthNotice notice) {
    final shown = find.descendant(
      of: find.byKey(_signInNotice),
      matching: find.byType(Text),
    );
    final expected = _tester.element(shown).l10n.authNotice(notice);
    expect(_tester.widget<Text>(shown).data, expected);
    return this;
  }

  AuthScreensTestApi thenTheRegisterFormIsClosed() {
    expect(find.byKey(_registerSubmit), findsNothing);
    return this;
  }

  AuthScreensTestApi thenTheSignInEmailIsFilledWithTheNewAccount() {
    expect(_textOf(_signInEmail), AuthInputMother.email());
    return this;
  }

  AuthScreensTestApi thenNoSignInWasAttempted() {
    expect(_login.inputs, isEmpty);
    return this;
  }

  AuthScreensTestApi thenEveryPasswordFieldIsHidden() {
    for (final key in [
      _signInPassword,
      _registerPassword,
      _registerConfirmPassword,
    ]) {
      final field = _tester.widget<TextField>(
        find.byKey(key, skipOffstage: false),
      );
      expect(field.obscureText, isTrue, reason: '$key');
    }
    return this;
  }

  AuthScreensTestApi thenEveryMessageIsPresentAndDistinct() {
    expect(_messages, isNotEmpty);
    for (final message in _messages) {
      expect(message.trim(), isNotEmpty);
    }
    expect(_messages.toSet(), hasLength(_messages.length));
    return this;
  }

  // Helpers

  SignInViewModel _createSignInViewModel() => SignInViewModel(
    login: _login,
    syncProgress: _sync,
    games: AuthInputMother.twoGames(),
  );

  void _useSmallPhone() {
    _tester.view.devicePixelRatio = 1;
    _tester.view.physicalSize = const Size(360, 640);
    addTearDown(_tester.view.resetDevicePixelRatio);
    addTearDown(_tester.view.resetPhysicalSize);
  }

  Future<void> _type(Key key, String value) async {
    final field = find.byKey(key);
    await _tester.ensureVisible(field);
    await _tester.enterText(field, value);
    await _tester.pump();
  }

  Future<void> _tap(Key key) async {
    final target = find.byKey(key);
    await _tester.ensureVisible(target);
    await _tester.tap(target);
    await _tester.pumpAndSettle();
  }

  String? _textOf(Key key) =>
      _tester.widget<TextField>(find.byKey(key)).controller?.text;
}
