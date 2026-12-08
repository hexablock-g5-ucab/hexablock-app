/// A field of the sign-in or registration form.
enum AuthField { email, password, confirmPassword, displayName }

/// Why a field was rejected, shown under that field (D4).
enum AuthFieldError {
  invalidEmail,
  passwordRequired,
  passwordTooShort,
  passwordTooLong,
  passwordsDoNotMatch,
  displayNameRequired,
  displayNameTooLong,
  emailAlreadyRegistered,
}

/// Why the whole form failed, shown in one banner above the button (D4).
enum AuthFormError {
  wrongCredentials,
  checkDetails,
  noConnection,
  notSupported,
  unexpected,
}

/// Why the sign-in screen was opened with a message (D3, D6).
enum AuthNotice { accountCreated, sessionExpired }

/// What the profile route shows (UC-003 A4, A11).
enum AccountStatus {
  /// The session store is being read.
  checking,

  /// A session is stored: the account view with sign out.
  signedIn,

  /// No session, or one the device cannot read (A10): the sign-in form.
  signedOut,
}

/// Immutable snapshot of the profile route.
final class AccountState {
  const AccountState({
    this.status = AccountStatus.checking,
    this.isBusy = false,
    this.signOutFailed = false,
  });

  final AccountStatus status;

  /// Sign out is in flight; another tap is ignored.
  final bool isBusy;

  /// The last sign out could not clear the device storage (A10).
  final bool signOutFailed;
}

/// Immutable snapshot of a sign-in or registration form.
final class AuthFormState {
  const AuthFormState({
    this.isBusy = false,
    this.fieldErrors = const <AuthField, AuthFieldError>{},
    this.formError,
  });

  /// A request is in flight; the form ignores another submission.
  final bool isBusy;

  final Map<AuthField, AuthFieldError> fieldErrors;

  final AuthFormError? formError;

  AuthFieldError? errorFor(AuthField field) => fieldErrors[field];
}
