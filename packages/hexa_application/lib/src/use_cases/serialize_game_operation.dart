import 'dart:async';

import 'package:hexa_engine/hexa_engine.dart';

final _operations = Expando<Map<GameId, Completer<void>>>();

/// Orders operations on the same port instance and game in this isolate.
Future<T> serializeGameOperation<T>(
  Object port,
  GameId game,
  Future<T> Function() operation,
) async {
  final operations = _operations[port] ??= <GameId, Completer<void>>{};
  final previous = operations[game];
  final current = Completer<void>();
  operations[game] = current;
  try {
    if (previous != null) await previous.future;
    return await operation();
  } finally {
    if (identical(operations[game], current)) operations.remove(game);
    current.complete();
  }
}
