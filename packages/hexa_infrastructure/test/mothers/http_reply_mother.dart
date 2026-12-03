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

  /// Merged progress of a game outside the level games that saves its own
  /// `levels` entry (BR-003-4 as before this increment).
  static Map<String, Object> mergedProgressWithLevelsOfAnEndlessGame() => {
    'gameId': 'hexa-merge',
    'bestScore': 1500,
    'data': {'unlocked': 4},
    'levels': [
      {
        'levelId': 'merge-001',
        'bestScore': 1500,
        'completedAt': '2026-12-01T10:00:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  /// Sort progress after another device completed `sort-002` (BR-003-12).
  static Map<String, Object> mergedSortProgressFromTwoDevices() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 0,
        'completedAt': '2026-12-03T12:00:00.000Z',
        'data': <String, Object>{},
      },
      {
        'levelId': 'sort-002',
        'bestScore': 0,
        'completedAt': '2026-12-02T09:30:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  /// Sort progress with a level stored but not completed.
  static Map<String, Object?> mergedSortProgressWithAnUncompletedLevel() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 0,
        'completedAt': '2026-12-03T12:00:00.000Z',
        'data': <String, Object>{},
      },
      {
        'levelId': 'sort-002',
        'bestScore': 300,
        'completedAt': null,
        'data': <String, Object>{},
      },
    ],
  };

  /// What the API answers for a Sort player who has completed nothing.
  static Map<String, Object> mergedSortProgressWithoutLevels() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': <Object>[],
  };

  /// Sort progress whose game data still holds a `completed` list (D7).
  static Map<String, Object> mergedSortProgressWithCompletedInData() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': {
      'completed': ['sort-009'],
    },
    'levels': <Object>[],
  };

  static Map<String, Object> mergedSortProgressWithALevelWithoutId() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': [
      {
        'bestScore': 0,
        'completedAt': '2026-12-03T12:00:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  static Map<String, Object> mergedSortProgressWithABlankCompletedLevel() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': [
      {
        'levelId': '  ',
        'bestScore': 0,
        'completedAt': '2026-12-03T12:00:00.000Z',
        'data': <String, Object>{},
      },
    ],
  };

  /// A player who finished with no points, the lowest score the API keeps.
  static List<Object> leaderboardWithAZeroScore() => [
    {
      'rank': 1,
      'displayName': 'Ana',
      'score': 0,
      'moves': 3,
      'elapsedMs': 9000,
      'createdAt': '2026-12-02T18:00:00.000Z',
    },
  ];

  static Map<String, Object> mergedSortProgressWithATextCompletionDate() => {
    'gameId': 'hexa-sort',
    'bestScore': 0,
    'data': <String, Object>{},
    'levels': [
      {
        'levelId': 'sort-001',
        'bestScore': 0,
        'completedAt': 'yesterday',
        'data': <String, Object>{},
      },
    ],
  };

  /// The stored score the API answers a Lines submission with; it has no id.
  static Map<String, Object?> recordedLinesScore() => {
    'gameId': 'hexa-lines',
    'levelId': null,
    'score': 1234,
    'moves': 57,
    'elapsedMs': 187000,
    'createdAt': '2026-12-03T12:00:00.000Z',
  };

  static Map<String, Object> recordedSortLevelScore() => {
    'gameId': 'hexa-sort',
    'levelId': 'sort-003',
    'score': 450,
    'moves': 22,
    'elapsedMs': 95000,
    'createdAt': '2026-12-03T12:00:00.000Z',
  };

  static Map<String, Object?> recordedScoreOfAnotherGame() => {
    'gameId': 'hexa-merge',
    'levelId': null,
    'score': 1234,
    'moves': 57,
    'elapsedMs': 187000,
    'createdAt': '2026-12-03T12:00:00.000Z',
  };

  /// Two ranked rows of the Lines leaderboard, best first.
  static List<Object> rankedLinesPlayers() => [
    {
      'rank': 1,
      'displayName': 'Ana',
      'score': 4500,
      'moves': 80,
      'elapsedMs': 300000,
      'createdAt': '2026-12-02T18:00:00.000Z',
    },
    {
      'rank': 2,
      'displayName': 'Daniel',
      'score': 3000,
      'moves': 64,
      'elapsedMs': 240000,
      'createdAt': '2026-12-03T08:15:00.000Z',
    },
  ];

  static List<Object> emptyLeaderboard() => <Object>[];

  static Map<String, Object> leaderboardThatIsNotAList() => {
    'entries': <Object>[],
  };

  static List<Object> leaderboardWithARowWithoutDisplayName() => [
    {
      'rank': 1,
      'score': 4500,
      'moves': 80,
      'elapsedMs': 300000,
      'createdAt': '2026-12-02T18:00:00.000Z',
    },
  ];

  static List<Object> leaderboardWithANegativeScore() => [
    {
      'rank': 1,
      'displayName': 'Ana',
      'score': -1,
      'moves': 80,
      'elapsedMs': 300000,
      'createdAt': '2026-12-02T18:00:00.000Z',
    },
  ];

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
