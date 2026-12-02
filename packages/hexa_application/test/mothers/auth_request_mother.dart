import 'package:hexa_application/hexa_application.dart';

/// Sign-in and registration requests as the player fills them in.
class AuthRequestMother {
  static String password() => 'correct-horse-9';

  static LoginRequest signIn() => LoginRequest(
    email: EmailAddress('player@example.com'),
    password: 'correct-horse-9',
  );

  static RegisterRequest registration() => RegisterRequest(
    email: EmailAddress('player@example.com'),
    password: 'correct-horse-9',
    displayName: 'Daniel',
  );
}
