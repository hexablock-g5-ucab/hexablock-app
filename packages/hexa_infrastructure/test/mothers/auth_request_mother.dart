import 'package:hexa_application/hexa_application.dart';

/// Sign-in and registration input, and the JSON bodies the API expects for
/// them. Bodies are separate literals, never derived from the requests.
class AuthRequestMother {
  static LoginRequest signIn() => LoginRequest(
    email: EmailAddress('player@example.com'),
    password: 'correct-horse-9',
  );

  static Map<String, Object> signInBody() => {
    'email': 'player@example.com',
    'password': 'correct-horse-9',
  };

  static RegisterRequest registration() => RegisterRequest(
    email: EmailAddress('player@example.com'),
    password: 'correct-horse-9',
    displayName: 'Daniel',
  );

  static Map<String, Object> registrationBody() => {
    'email': 'player@example.com',
    'password': 'correct-horse-9',
    'displayName': 'Daniel',
  };
}
