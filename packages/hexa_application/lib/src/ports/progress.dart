import 'package:hexa_engine/hexa_engine.dart';

/// The progress of one game, as exchanged with the server. [data] holds what
/// the game's `IProgressModel.toJson()` produced (BR-003-3).
final class Progress {
  /// Copies [data] into an unmodifiable map.
  Progress({required this.gameId, required Map<String, Object> data})
    : data = Map<String, Object>.unmodifiable(data);

  final GameId gameId;

  final Map<String, Object> data;
}
