/// Addresses the app can be configured with, and the endpoint addresses the
/// requests must reach. Tests only compare against them: the recording
/// transport answers every request, so nothing is sent to these hosts.
class ApiAddressMother {
  static Uri deployedSignInEndpoint() =>
      Uri.parse('https://hexablock-api-production.up.railway.app/auth/login');

  static Uri deployedLinesProgressEndpoint() => Uri.parse(
    'https://hexablock-api-production.up.railway.app/progress/hexa-lines',
  );

  /// The game-wide Lines leaderboard with the gateway's default limit.
  static Uri deployedLinesLeaderboardEndpoint() => Uri.parse(
    'https://hexablock-api-production.up.railway.app'
    '/games/hexa-lines/leaderboard?limit=50',
  );

  /// A configured address with a path prefix and no trailing slash.
  static String withPathPrefix() => 'https://api.hexablock.test/v1';

  static Uri signInEndpointUnderPrefix() =>
      Uri.parse('https://api.hexablock.test/v1/auth/login');

  /// A local API without TLS, for desktop or web runs (D6).
  static String localDevelopment() => 'http://localhost:8080';

  static Uri localSignInEndpoint() =>
      Uri.parse('http://localhost:8080/auth/login');

  /// Values of `API_BASE_URL` that are not an absolute web address, each
  /// with the condition that names its test.
  static List<(String, String)> notWebAddresses() => const [
    ('is_empty', ''),
    ('has_no_scheme', 'api.hexablock.test'),
    ('is_not_http', 'ftp://api.hexablock.test'),
    ('has_no_host', 'https:///v1'),
  ];
}
