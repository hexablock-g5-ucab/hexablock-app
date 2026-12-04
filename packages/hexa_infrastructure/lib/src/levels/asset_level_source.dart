import 'dart:convert';

import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Pure-Dart asset boundary for loading bundled level JSON strings per game.
abstract interface class ILevelAssetLoader {
  Future<List<String>> loadLevelJsonStrings(GameId game);
}

/// Loads, validates and orders bundled level definitions using [GameCatalog].
final class AssetLevelSource implements ILevelSource {
  const AssetLevelSource({required this._catalog, required this._loader});

  static const Failure<Never, AppFailure> _unavailable = Failure(
    AppFailure(FailureKind.unavailable),
  );

  final GameCatalog _catalog;
  final ILevelAssetLoader _loader;

  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async {
    final ILevelParser parser;
    switch (_catalog.byId(game)) {
      case Some(value: GameModule(levelParser: Some(:final value))):
        parser = value;
      case _:
        return const Failure(AppFailure(FailureKind.unsupported));
    }

    final List<String> rawList;
    try {
      rawList = await _loader.loadLevelJsonStrings(game);
    } on Object {
      return _unavailable;
    }
    if (rawList.isEmpty) {
      return _unavailable;
    }

    final entries = <({int order, String levelId, GameSetup setup})>[];
    for (final raw in rawList) {
      final Object? decoded;
      try {
        decoded = jsonDecode(raw);
      } on Object {
        return _unavailable;
      }
      if (decoded is! Map<String, Object?> || decoded.containsValue(null)) {
        return _unavailable;
      }
      final order = decoded['order'];
      final levelId = decoded['levelId'];
      if (order is! int ||
          order < 1 ||
          levelId is! String ||
          levelId.trim().isEmpty) {
        return _unavailable;
      }
      final envelope = <String, Object>{
        for (final entry in decoded.entries) entry.key: entry.value!,
      };
      switch (parser.parse(envelope)) {
        case Failure():
          return _unavailable;
        case Success(value: final setup):
          entries.add((order: order, levelId: levelId, setup: setup));
      }
    }

    entries.sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.levelId.compareTo(b.levelId);
    });
    return Success(
      List<GameSetup>.unmodifiable([for (final entry in entries) entry.setup]),
    );
  }
}
