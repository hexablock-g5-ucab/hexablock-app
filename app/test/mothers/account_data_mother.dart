import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// The data on the device when player A signs out and player B signs in, and
/// what the API answers meanwhile (UC-003 A11, BR-003-13).
class AccountDataMother {
  static const GameId _lines = GameId('hexa-lines');
  static const GameId _sort = GameId('hexa-sort');
  static const GameId _merge = GameId('hexa-merge');

  /// The suite's catalogue, in the order it registers the games.
  static List<GameId> everyGame() => const [_lines, _sort, _merge];

  /// Player A's progress: a best in each endless game and the first Sort
  /// level completed.
  static List<Progress> playerAProgress() => [
    Progress(gameId: _lines, data: {'bestScore': 300}),
    Progress(
      gameId: _sort,
      data: {
        'completed': ['sort-001'],
      },
    ),
    Progress(gameId: _merge, data: {'bestScore': 512}),
  ];

  /// What the API answers to player A's last sync of [game].
  static Map<String, Object> playerAMergedReply(GameId game) => switch (game) {
    _lines => _reply(game, 300),
    _merge => _reply(game, 512),
    _ => {
      ..._reply(game, 0),
      'levels': [
        {
          'levelId': 'sort-001',
          'bestScore': 0,
          'completedAt': '2026-12-08T10:00:00.000Z',
        },
      ],
    },
  };

  /// What the API answers to a sync of [game] for a brand-new account.
  static Map<String, Object> newAccountReply(GameId game) => _reply(game, 0);

  /// A `503` problem: the API is down (A7).
  static Map<String, Object> serviceUnavailable() => {
    'type': 'about:blank',
    'title': 'Service Unavailable',
    'status': 503,
    'detail': 'Try again later',
    'instance': '/progress/hexa-lines',
  };

  /// A guest's Lines progress, kept on the device before any sign-in.
  static Progress guestLinesProgress() =>
      Progress(gameId: _lines, data: {'bestScore': guestLinesBest()});

  static int guestLinesBest() => 420;

  /// The only Sort level of the bundled catalogue used by the suite tests.
  static String sortLevelPath() => 'assets/levels/sort/sort-001.json';

  static String sortLevelJson() => '''
{
  "schemaVersion": 1, "gameId": "hexa-sort", "levelId": "sort-001",
  "order": 1, "board": {"shape": "hexagon", "radius": 2},
  "spec": {"goal": {"type": "score", "target": 100},
           "colors": ["red", "blue"], "seed": 42}
}
''';

  static Map<String, Object> _reply(GameId game, int best) => {
    'gameId': game.value,
    'bestScore': best,
    'data': <String, Object>{},
    'levels': <Object>[],
  };
}
