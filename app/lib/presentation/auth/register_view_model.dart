import 'package:hexa_application/hexa_application.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_input_rules.dart';
import 'auth_ui_models.dart';

/// Registration form state for [RegisterScreen] (UC-003 A1, FR-015). It
/// reaches the API only through [RegisterUseCase]. Registering does not sign
/// the player in: the screen hands [registeredEmail] back to sign-in.
class RegisterViewModel extends ChangeNotifier {
  RegisterViewModel({required this._register});

  final UseCase<RegisterRequest, Unit> _register;

  AuthFormState _state = const AuthFormState();
  String? _registeredEmail;
  bool _disposed = false;

  AuthFormState get state => _state;

  /// The address of the account just created, or `null` until then.
  String? get registeredEmail => _registeredEmail;

  /// Checks the input against the API rules, then creates the account.
  /// Ignored while a request is pending.
  Future<void> submit({
    required String email,
    required String password,
    required String confirmPassword,
    required String displayName,
  }) async {
    if (_state.isBusy || _registeredEmail != null) return;

    final address = AuthInputRules.email(email);
    final fieldErrors = <AuthField, AuthFieldError>{
      if (address == null) AuthField.email: AuthFieldError.invalidEmail,
      AuthField.password: ?AuthInputRules.newPassword(password),
      AuthField.confirmPassword: ?AuthInputRules.confirmation(
        password,
        confirmPassword,
      ),
      AuthField.displayName: ?AuthInputRules.displayName(displayName),
    };
    if (address == null || fieldErrors.isNotEmpty) {
      _emit(AuthFormState(fieldErrors: fieldErrors));
      return;
    }

    _emit(const AuthFormState(isBusy: true));
    try {
      final result = await _register.execute(
        RegisterRequest(
          email: address,
          password: password,
          displayName: displayName.trim(),
        ),
      );
      switch (result) {
        case Failure(error: AppFailure(kind: FailureKind.conflict)):
          _emit(
            const AuthFormState(
              fieldErrors: {
                AuthField.email: AuthFieldError.emailAlreadyRegistered,
              },
            ),
          );
        case Failure(:final error):
          _emit(AuthFormState(formError: _formErrorFor(error.kind)));
        case Success():
          _registeredEmail = address.value;
          _emit(const AuthFormState());
      }
    } catch (_) {
      // BR-003-9: a defect propagates, but the form must not stay locked.
      _emit(const AuthFormState());
      rethrow;
    }
  }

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
    FailureKind.invalidInput => AuthFormError.checkDetails,
    FailureKind.unavailable => AuthFormError.noConnection,
    FailureKind.unsupported => AuthFormError.notSupported,
    FailureKind.unauthorized ||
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
