import 'package:hexa_engine/hexa_engine.dart';

import '../use_cases/result.dart';
import 'game_session.dart';

/// Categorizes how a game variant tracks player progress.
enum ProgressKind { highScore, levels }

/// Parses a serialized JSON level definition into a validated [GameSetup].
abstract interface class ILevelParser {
  Result<GameSetup, AppFailure> parse(Map<String, Object> json);
}

/// Pure-Dart application descriptor for a game variant (no Flutter imports).
/// Closes generic type parameters when creating a [GameSession].
abstract interface class GameModule {
  GameId get id;

  String get name;

  ProgressKind get progressKind;

  int get defaultBoardRadius;

  GameSession<Object, dynamic, GameState<Object>> createSession(
    GameSetup setup,
  );

  IProgressModel createProgressModel();

  Optional<ILevelParser> get levelParser;
}

/// Registry of available [GameModule] instances queried by application use cases.
class GameCatalog {
  final Map<GameId, GameModule> _modules = <GameId, GameModule>{};

  void register(GameModule module) {
    _modules[module.id] = module;
  }

  Optional<GameModule> byId(GameId id) {
    final found = _modules[id];
    return found == null ? const None() : Some(found);
  }

  List<GameModule> all() => List<GameModule>.unmodifiable(_modules.values);
}
