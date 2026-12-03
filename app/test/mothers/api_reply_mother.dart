/// Bodies the API answers with.
class ApiReplyMother {
  static Map<String, Object> accessToken() => {'accessToken': 'issued-token'};

  static Map<String, Object> mergedLinesProgress() => {
    'gameId': 'hexa-lines',
    'bestScore': 500,
    'data': <String, Object>{},
    'levels': <Object>[],
  };

  static List<Object> rankedLinesPlayers() => [
    {
      'rank': 1,
      'displayName': 'Ana',
      'score': 4500,
      'moves': 80,
      'elapsedMs': 300000,
      'createdAt': '2026-12-02T18:00:00.000Z',
    },
  ];
}
