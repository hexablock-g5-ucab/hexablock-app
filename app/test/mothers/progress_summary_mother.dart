import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

class ProgressSummaryMother {
  static const lines = GameId('hexa-lines');
  static const sort = GameId('hexa-sort');
  static const unknown = GameId('unregistered');
  static Progress stored(GameId game, String key, Object value) =>
      Progress(gameId: game, data: {key: value});
}
