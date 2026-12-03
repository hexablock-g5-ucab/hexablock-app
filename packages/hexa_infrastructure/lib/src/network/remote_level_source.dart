import 'package:dio/dio.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

import 'api_client.dart';
import 'problem_json_mapper.dart';

/// Levels published on the HexaBlock API through the public
/// `GET /games/{gameId}/levels` (FR-018, BR-003-11).
///
/// The source checks the identity part of each envelope (a JSON object with
/// no `null`, `schemaVersion` 1, the requested `gameId` and a non-blank
/// `levelId`) and hands the whole envelope to the game's [ILevelParser] from
/// the [GameCatalog], which owns the board, the order and the spec. One level
/// that fails either check fails the whole list with `unavailable` (D3), so
/// the unlock order is never built from a list with a gap.
final class RemoteLevelSource implements ILevelSource {
  RemoteLevelSource({
    required Dio dio,
    required Uri baseUrl,
    required this._catalog,
    ProblemJsonMapper mapper = const ProblemJsonMapper(),
  }) : _api = ApiClient(dio: dio, baseUrl: baseUrl, mapper: mapper);

  /// The only level wire format version this client reads.
  static const int _schemaVersion = 1;

  static const Failure<Never, AppFailure> _malformed = Failure(
    AppFailure(FailureKind.unavailable),
  );

  final ApiClient _api;
  final GameCatalog _catalog;

  /// `unsupported`, with no request, when the game has no level parser.
  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async {
    final ILevelParser parser;
    switch (_catalog.byId(game)) {
      case Some(value: GameModule(levelParser: Some(:final value))):
        parser = value;
      case _:
        return const Failure(AppFailure(FailureKind.unsupported));
    }
    final reply = await _api.send(
      'GET',
      'games/${Uri.encodeComponent(game.value)}/levels',
    );
    switch (reply) {
      case Failure(:final error):
        return Failure(error);
      case Success(value: final List<Object?> items):
        final setups = <GameSetup>[];
        for (final item in items) {
          final envelope = _envelopeOf(item, game);
          if (envelope == null) {
            return _malformed;
          }
          switch (parser.parse(envelope)) {
            case Failure():
              return _malformed;
            case Success(value: final setup):
              setups.add(setup);
          }
        }
        return Success(setups);
      case Success():
        return _malformed;
    }
  }

  /// [item] as an envelope of [game] the parser can read, or `null`.
  static Map<String, Object>? _envelopeOf(Object? item, GameId game) {
    if (item is! Map<String, Object?> || item.containsValue(null)) {
      return null;
    }
    if (item
        case {
          'schemaVersion': _schemaVersion,
          'gameId': final String gameId,
          'levelId': final String levelId,
        }
        when gameId == game.value && levelId.trim().isNotEmpty) {
      return {for (final entry in item.entries) entry.key: entry.value!};
    }
    return null;
  }
}
