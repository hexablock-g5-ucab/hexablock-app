import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Stands in for a variant's level parser (the Sort parser does not exist
/// yet). It reads the seed from `spec.seed` and the radius from
/// `board.radius` of the whole envelope it receives, and refuses the levels
/// it was told to.
final class FakeLevelParser implements ILevelParser {
  final Set<String> _refused = {};

  void refuse(LevelId level) => _refused.add(level.value);

  @override
  Result<GameSetup, AppFailure> parse(Map<String, Object> json) {
    final levelId = json['levelId']! as String;
    if (_refused.contains(levelId)) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    final spec = json['spec']! as Map<String, Object?>;
    final board = json['board']! as Map<String, Object?>;
    return Success(
      GameSetup(
        seed: spec['seed']! as int,
        boardRadius: board['radius']! as int,
        levelId: Some(LevelId(levelId)),
      ),
    );
  }
}

/// A registered game that only answers for its level parser; nothing here
/// plays a game.
final class FakeGameModule implements GameModule {
  FakeGameModule(this.id, this.levelParser);

  @override
  final GameId id;

  @override
  final Optional<ILevelParser> levelParser;

  @override
  String get name => id.value;

  @override
  ProgressKind get progressKind => ProgressKind.levels;

  @override
  int get defaultBoardRadius => 2;

  @override
  GameSession<Object, dynamic, GameState<Object>> createSession(
    GameSetup setup,
  ) => throw StateError('The level source never starts a game');

  @override
  IProgressModel createProgressModel() =>
      throw StateError('The level source never records progress');
}
