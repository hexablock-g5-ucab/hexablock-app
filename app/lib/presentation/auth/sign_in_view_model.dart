import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_input_rules.dart';
import 'auth_ui_models.dart';

/// Sign-in form state for [SignInScreen] (UC-003 main flow, FR-015). It
/// reaches the API only through [LoginUseCase] and [SyncProgressUseCase],
/// and never keeps or logs the password.
class SignInViewModel extends ChangeNotifier {
  SignInViewModel({
    required this._login,
    required this._syncProgress,
    required List<GameId> games,
  }) : _games = List<GameId>.unmodifiable(games);

  final UseCase<LoginRequest, Session> _login;
  final UseCase<GameId, Progress> _syncProgress;
  final List<GameId> _games;

  AuthFormState _state = const AuthFormState();
  bool _signedIn = false;
  bool _disposed = false;

  AuthFormState get state => _state;

  /// The session is stored and the post-sign-in sync has run.
  bool get isSignedIn => _signedIn;

  /// Checks the input, signs in, then syncs the progress of every game
  /// (UC-003 resolved decision). A sync failure keeps the local progress
  /// (A7) and does not undo the sign-in. Ignored while a request is pending.
  Future<void> submit({required String email, required String password}) async {
    if (_state.isBusy || _signedIn) return;

    final address = AuthInputRules.email(email);
    final passwordError = AuthInputRules.signInPassword(password);
    if (address == null || passwordError != null) {
      _emit(
        AuthFormState(
          fieldErrors: {
            if (address == null) AuthField.email: AuthFieldError.invalidEmail,
            AuthField.password: ?passwordError,
          },
        ),
      );
      return;
    }

    _emit(const AuthFormState(isBusy: true));
    try {
      final result = await _login.execute(
        LoginRequest(email: address, password: password),
      );
      switch (result) {
        case Failure(:final error):
          _emit(AuthFormState(formError: _formErrorFor(error.kind)));
        case Success():
          for (final game in _games) {
            await _syncProgress.execute(game);
          }
          _signedIn = true;
          _emit(const AuthFormState());
      }
    } catch (_) {
      // BR-003-9: a defect propagates, but the form must not stay locked.
      _emit(const AuthFormState());
      rethrow;
    }
  }

  /// Drops every field and form error, for example when the form comes back
  /// from a created account (A1). The screen opens registration only while
  /// no request is pending.
  void clearErrors() => _emit(const AuthFormState());

  void clearFieldError(AuthField field) {
    if (_state.errorFor(field) == null) return;
    _emit(
      AuthFormState(
        isBusy: _state.isBusy,
        fieldErrors: Map.of(_state.fieldErrors)..remove(field),
        formError: _state.formError,
      ),
    );
  }

  static AuthFormError _formErrorFor(FailureKind kind) => switch (kind) {
    FailureKind.unauthorized => AuthFormError.wrongCredentials,
    FailureKind.invalidInput => AuthFormError.checkDetails,
    FailureKind.unavailable => AuthFormError.noConnection,
    FailureKind.unsupported => AuthFormError.notSupported,
    FailureKind.conflict ||
    FailureKind.historyEmpty => AuthFormError.unexpected,
  };

  void _emit(AuthFormState next) {
    _state = next;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
