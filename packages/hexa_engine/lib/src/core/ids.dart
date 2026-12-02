/// Identifies a variant, such as `hexa-lines`. A value object, distinct from
/// [LevelId] even for the same text.
class GameId {
  const GameId(this.value);

  final String value;

  @override
  bool operator ==(Object other) => other is GameId && other.value == value;

  @override
  int get hashCode => Object.hash(GameId, value);

  @override
  String toString() => 'GameId($value)';
}

/// Identifies a level of a variant, such as `sort-1`. A value object,
/// distinct from [GameId] even for the same text.
class LevelId {
  const LevelId(this.value);

  final String value;

  @override
  bool operator ==(Object other) => other is LevelId && other.value == value;

  @override
  int get hashCode => Object.hash(LevelId, value);

  @override
  String toString() => 'LevelId($value)';
}
