/// The email address of an account (BR-003-7).
final class EmailAddress {
  /// Throws an [ArgumentError] when [value] is blank, contains whitespace,
  /// does not have exactly one `@` with text on both sides, or is longer
  /// than 254 characters. The message never repeats the value.
  EmailAddress(this.value) {
    final at = value.indexOf('@');
    final wellFormed =
        value.length <= _maxLength &&
        !value.contains(_whitespace) &&
        at > 0 &&
        at == value.lastIndexOf('@') &&
        at < value.length - 1;
    if (!wellFormed) {
      throw ArgumentError('is not a valid email address', 'value');
    }
  }

  static const int _maxLength = 254;

  static final RegExp _whitespace = RegExp(r'\s');

  final String value;
}

/// What the player enters to sign in. Its text form hides the credentials
/// (BR-003-6).
final class LoginRequest {
  const LoginRequest({required this.email, required this.password});

  final EmailAddress email;

  final String password;

  @override
  String toString() => 'LoginRequest(<credentials hidden>)';
}

/// What the player enters to create an account. Its text form hides the
/// credentials (BR-003-6).
final class RegisterRequest {
  const RegisterRequest({
    required this.email,
    required this.password,
    required this.displayName,
  });

  final EmailAddress email;

  final String password;

  final String displayName;

  @override
  String toString() => 'RegisterRequest(<credentials hidden>)';
}
