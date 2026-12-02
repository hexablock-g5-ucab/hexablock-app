/// A signed-in player: the access token the API issued. Its text form hides
/// the token (BR-003-6).
final class Session {
  const Session(this.accessToken);

  final String accessToken;

  @override
  String toString() => 'Session(<token hidden>)';
}
