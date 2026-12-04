import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Controllable [IClock] fake for deterministic Sort UI timestamp tests.
final class FakeClock implements IClock {
  FakeClock([this.current = Duration.zero]);

  Duration current;

  void advance(Duration delta) {
    current += delta;
  }

  @override
  Duration elapsed() => current;
}

/// Deterministic fixtures for Hexa Sort UI and input unit/widget tests.
abstract final class SortUiMother {
  static GameSetup scoreLevel({
    String levelId = 'sort-001',
    int target = 100,
    int boardRadius = 1,
    int seed = 24,
    List<TileColor> colors = const <TileColor>[TileColor.red, TileColor.blue],
  }) => SortLevelBuilder()
      .withLevelId(LevelId(levelId))
      .withBoardRadius(boardRadius)
      .withGoal(ScoreGoal(target))
      .withColors(colors)
      .withSeed(seed)
      .build();

  static GameSetup colorsGoalLevel({
    String levelId = 'sort-002',
    Map<TileColor, int> required = const <TileColor, int>{
      TileColor.red: 10,
      TileColor.blue: 10,
    },
    int boardRadius = 1,
    int seed = 7,
  }) => SortLevelBuilder()
      .withLevelId(LevelId(levelId))
      .withBoardRadius(boardRadius)
      .withGoal(ColorsClearedGoal(required))
      .withColors(required.keys.toList())
      .withSeed(seed)
      .build();

  /// Seed 24 with `[red, blue]` yields three 5-blue stacks (`bbbbb`);
  /// placing slot 0 at `(0, 0)` and slot 1 at `(1, 0)` clears 10 chips and
  /// reaches `ScoreGoal(100)`. Passing [target] above 100 keeps the match
  /// ongoing after the first clear.
  static GameSetup victoryInTwoMovesSetup({int target = 100}) => scoreLevel(
    levelId: 'sort-win',
    target: target,
    boardRadius: 1,
    seed: 24,
    colors: const <TileColor>[TileColor.red, TileColor.blue],
  );

  /// Seed 2 with all 5 colors on radius 1 (`ScoreGoal(1000)`) fills all 7 cells
  /// in 7 moves without reaching the goal, triggering defeat.
  static GameSetup defeatInSevenMovesSetup() => scoreLevel(
    levelId: 'sort-lose',
    target: 1000,
    boardRadius: 1,
    seed: 2,
    colors: TileColor.values,
  );

  static const List<HexCoord> radius1Order = <HexCoord>[
    HexCoord(0, 0),
    HexCoord(-1, 1),
    HexCoord(0, 1),
    HexCoord(1, 0),
    HexCoord(1, -1),
    HexCoord(0, -1),
    HexCoord(-1, 0),
  ];

  static ColorStack multiColorStack() => ColorStack(const <TileColor>[
    TileColor.red,
    TileColor.blue,
    TileColor.green,
    TileColor.yellow,
    TileColor.purple,
  ]);
}
