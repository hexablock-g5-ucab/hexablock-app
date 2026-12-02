import 'package:hexa_application/hexa_application.dart';

/// Sessions of a signed-in player.
class SessionMother {
  static String accessToken() => 'eyJhbGciOiJIUzI1NiJ9.player.signature';

  static Session signedIn() =>
      const Session('eyJhbGciOiJIUzI1NiJ9.player.signature');
}
