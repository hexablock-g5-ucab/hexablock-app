/// Bodies the API (or something in front of it) answers with.
class HttpReplyMother {
  static String json() => 'application/json';

  static String problemJson() => 'application/problem+json';

  static String html() => 'text/html';

  static Map<String, Object> accessToken() => {'accessToken': 'issued-token'};

  static Map<String, Object> withoutAccessToken() => {'token': 'issued-token'};

  static Map<String, Object> emptyAccessToken() => {'accessToken': ''};

  static Map<String, Object> profile() => {
    'id': '5b1f0a52-34a1-4c4a-9d55-2f7f3f5e4a10',
    'email': 'player@example.com',
    'displayName': 'Daniel',
    'role': 'PLAYER',
  };

  /// An RFC 9457 body as the API's ProblemDetailsFilter writes it.
  static Map<String, Object> problem(int status) => {
    'type': 'about:blank',
    'title': 'Error',
    'status': status,
    'detail': 'Explanation of this occurrence.',
    'instance': '/auth/login',
  };

  /// A page from a proxy or captive portal instead of the API.
  static String page() => '<html><body>Sign in to the Wi-Fi</body></html>';

  static Map<String, Object> mergedLinesProgress() => {
    'gameId': 'hexa-lines',
    'bestScore': 500,
    'data': <String, Object>{},
    'levels': <Object>[],
  };

  static Map<String, Object> mergedSortProgress() => {
    'gameId': 'hexa-sort',
    'bestScore': 1500,
    'data': {'unlocked': 4},
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 1500,
        'completedAt': '2026-12-01T10:00:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  static Map<String, Object> mergedProgressOfAnotherGame() => {
    'gameId': 'hexa-merge',
    'bestScore': 500,
    'data': <String, Object>{},
    'levels': <Object>[],
  };

  static Map<String, Object> mergedProgressWithTextBestScore() => {
    'gameId': 'hexa-lines',
    'bestScore': '500',
    'data': <String, Object>{},
    'levels': <Object>[],
  };

  static Map<String, Object> mergedProgressWithListData() => {
    'gameId': 'hexa-lines',
    'bestScore': 500,
    'data': <Object>[],
    'levels': <Object>[],
  };

  static Map<String, Object> mergedProgressWithObjectLevels() => {
    'gameId': 'hexa-lines',
    'bestScore': 500,
    'data': <String, Object>{},
    'levels': <String, Object>{},
  };
}
