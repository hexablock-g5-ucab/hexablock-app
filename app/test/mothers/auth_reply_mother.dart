import 'package:hexa_engine/hexa_engine.dart';

/// What the API answers to the account requests, and the games the app
/// syncs after a sign-in.
class AuthReplyMother {
  static Map<String, Object> accessToken() => {'accessToken': 'issued-token'};

  static String issuedBearer() => 'Bearer issued-token';

  /// The `201` profile; the client keeps nothing from it (UC-003 A1).
  static Map<String, Object> registeredProfile() => {
    'id': '0b6f3c1e-2a4d-4f7e-9c1a-5d8e7f6a3b2c',
    'email': 'player@example.com',
    'displayName': 'Daniel',
    'role': 'PLAYER',
  };

  static Map<String, Object> mergedLinesProgress() => {
    'gameId': 'hexa-lines',
    'bestScore': 500,
    'data': <String, Object>{},
    'levels': <Object>[],
  };

  static List<GameId> linesOnly() => const [GameId('hexa-lines')];

  static String linesProgressPath() => '/progress/hexa-lines';

  static String email() => 'player@example.com';

  static String password() => 'correct-horse-9';

  static String displayName() => 'Daniel';
}
