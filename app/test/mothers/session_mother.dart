import 'package:hexa_application/hexa_application.dart';

/// Sessions on the device and the tokens they carry.
class SessionMother {
  static Session stored() => const Session('stored-token');

  static String storedToken() => 'stored-token';

  /// The header value the API expects for the stored session (BR-003-2).
  static String storedBearer() => 'Bearer stored-token';
}
