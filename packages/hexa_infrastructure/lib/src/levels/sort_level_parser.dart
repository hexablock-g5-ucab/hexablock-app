import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Parses and validates `hexa-sort` level envelopes into [GameSetup].
final class SortLevelParser implements ILevelParser {
  const SortLevelParser();

  static const int _schemaVersion = 1;
  static const Set<String> _difficulties = {'easy', 'medium', 'hard'};
  static const Failure<GameSetup, AppFailure> _invalid = Failure(
    AppFailure(FailureKind.invalidInput),
  );

  @override
  Result<GameSetup, AppFailure> parse(Map<String, Object> json) {
    if (json['schemaVersion'] != _schemaVersion ||
        json['gameId'] != HexaSortFactory.gameId.value) {
      return _invalid;
    }
    final levelId = json['levelId'];
    final order = json['order'];
    if (levelId is! String ||
        levelId.trim().isEmpty ||
        order is! int ||
        order < 1) {
      return _invalid;
    }
    final version = json['version'];
    if (version != null && (version is! int || version < 1)) {
      return _invalid;
    }
    final difficulty = json['difficulty'];
    if (difficulty != null &&
        (difficulty is! String || !_difficulties.contains(difficulty))) {
      return _invalid;
    }
    final radius = _boardRadius(json['board']);
    if (radius == null) {
      return _invalid;
    }
    final spec = json['spec'];
    if (spec is! Map<Object?, Object?>) {
      return _invalid;
    }
    final seed = spec['seed'];
    final colors = _parseColors(spec['colors']);
    final goal = _parseGoal(spec['goal']);
    if (seed is! int || colors == null || goal == null) {
      return _invalid;
    }
    try {
      final setup = SortLevelBuilder()
          .withLevelId(LevelId(levelId))
          .withBoardRadius(radius)
          .withGoal(goal)
          .withColors(colors)
          .withSeed(seed)
          .build();
      return Success(setup);
    } on Error {
      return _invalid;
    }
  }

  static int? _boardRadius(Object? board) {
    if (board case {'shape': 'hexagon', 'radius': final int radius}
        when radius >= 1) {
      return radius;
    }
    return null;
  }

  static List<TileColor>? _parseColors(Object? raw) {
    if (raw is! List<Object?>) return null;
    final parsed = <TileColor>[];
    for (final item in raw) {
      if (item is! String) return null;
      final color = _colorByName(item);
      if (color == null) return null;
      parsed.add(color);
    }
    if (parsed.length < 2 || parsed.toSet().length != parsed.length) {
      return null;
    }
    return parsed;
  }

  static ILevelGoal? _parseGoal(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    switch (raw['type']) {
      case 'score':
        final target = raw['target'];
        if (target is! int || target < 1) return null;
        return ScoreGoal(target);
      case 'colors':
        final req = raw['required'];
        if (req is! Map<Object?, Object?> || req.isEmpty) return null;
        final mapped = <TileColor, int>{};
        for (final entry in req.entries) {
          final key = entry.key;
          final value = entry.value;
          if (key is! String || value is! int || value < 1) return null;
          final color = _colorByName(key);
          if (color == null) return null;
          mapped[color] = value;
        }
        return ColorsClearedGoal(mapped);
      default:
        return null;
    }
  }

  static TileColor? _colorByName(String name) {
    for (final color in TileColor.values) {
      if (color.name == name) return color;
    }
    return null;
  }
}
