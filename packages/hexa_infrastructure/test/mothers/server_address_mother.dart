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

  static Uri linesScoresEndpoint() =>
      Uri.parse('https://api.hexablock.test/games/hexa-lines/scores');

  static Uri sortScoresEndpoint() =>
      Uri.parse('https://api.hexablock.test/games/hexa-sort/scores');

  /// The game-wide Lines leaderboard with the default limit (D1).
  static Uri linesLeaderboardEndpoint() => Uri.parse(
    'https://api.hexablock.test/games/hexa-lines/leaderboard?limit=50',
  );

  static Uri linesLeaderboardEndpointUnderPrefix() => Uri.parse(
    'https://api.hexablock.test/v1/games/hexa-lines/leaderboard?limit=50',
  );

  /// The Lines leaderboard with the largest limit the API accepts.
  static Uri linesLeaderboardEndpointForAHundred() => Uri.parse(
    'https://api.hexablock.test/games/hexa-lines/leaderboard?limit=100',
  );

  /// The Lines leaderboard with the smallest limit the API accepts.
  static Uri linesLeaderboardEndpointForOne() => Uri.parse(
    'https://api.hexablock.test/games/hexa-lines/leaderboard?limit=1',
  );

  static Uri sortLevelLeaderboardEndpoint() => Uri.parse(
    'https://api.hexablock.test/games/hexa-sort/leaderboard'
    '?levelId=sort-003&limit=50',
  );

  static Uri sortLevelsEndpoint() =>
      Uri.parse('https://api.hexablock.test/games/hexa-sort/levels');

  static Uri sortLevelsEndpointUnderPrefix() =>
      Uri.parse('https://api.hexablock.test/v1/games/hexa-sort/levels');
}
