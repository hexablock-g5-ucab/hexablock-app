/// Where the API lives and the endpoint addresses the gateway must call.
class ServerAddressMother {
  static Uri production() => Uri.parse('https://api.hexablock.test');

  /// An address with a path prefix and no trailing slash (BR-003-8).
  static Uri withPathPrefix() => Uri.parse('https://api.hexablock.test/v1');

  static Uri signInEndpoint() =>
      Uri.parse('https://api.hexablock.test/auth/login');

  static Uri signInEndpointUnderPrefix() =>
      Uri.parse('https://api.hexablock.test/v1/auth/login');

  static Uri registerEndpoint() =>
      Uri.parse('https://api.hexablock.test/auth/register');

  static Uri linesProgressEndpoint() =>
      Uri.parse('https://api.hexablock.test/progress/hexa-lines');
}
