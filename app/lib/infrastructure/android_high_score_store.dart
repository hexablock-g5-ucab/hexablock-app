import 'package:flutter/services.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Bridges the application port to the device's Android SQLite store.
final class AndroidHighScoreStore implements IHighScoreStore {
  const AndroidHighScoreStore();

  static const _channel = MethodChannel('com.ucab.hexablock/high_scores');

  @override
  Future<Result<Score, AppFailure>> read(GameId gameId) =>
      _invoke('read', {'gameId': gameId.value});

  @override
  Future<Result<Score, AppFailure>> keepBest(GameId gameId, Score candidate) =>
      _invoke('keepBest', {'gameId': gameId.value, 'score': candidate.value});

  Future<Result<Score, AppFailure>> _invoke(
    String method,
    Map<String, Object> arguments,
  ) async {
    try {
      final score = await _channel.invokeMethod<int>(method, arguments);
      if (score == null || score < 0) {
        return const Failure(AppFailure(FailureKind.unavailable));
      }
      return Success(Score(score));
    } on MissingPluginException {
      return const Failure(AppFailure(FailureKind.unsupported));
    } on PlatformException {
      return const Failure(AppFailure(FailureKind.unavailable));
    }
  }
}
