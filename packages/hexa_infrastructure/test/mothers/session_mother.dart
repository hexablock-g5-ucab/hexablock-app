import 'package:hexa_application/hexa_application.dart';

/// Sessions on the device and the tokens the API issues.
class SessionMother {
  static Session stored() => const Session('stored-token');

  static String storedToken() => 'stored-token';

  /// A stored value with no token in it (BR-003-1).
  static Session withEmptyToken() => const Session('');

  static String issuedToken() => 'issued-token';
}
