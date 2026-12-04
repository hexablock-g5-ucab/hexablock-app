import '../../board/hex_board.dart';
import '../../core/game_rules.dart';
import '../../core/game_setup.dart';
import '../../core/ids.dart';
import '../../core/level_builder.dart';
import '../../core/optional.dart';
import '../../core/random.dart';
import '../../core/variant_factory.dart';
import '../../geometry/hex_geometry.dart';
import '../../pieces/piece_source.dart';
import '../../pieces/tile_color.dart';
import '../../progress/level_progress.dart';
import '../../progress/progress_model.dart';
import '../../scoring/scoring_policy.dart';
import 'color_stack.dart';
import 'hexa_sort_rules.dart';
import 'sort_goals.dart';

/// Builder assembling validated Hexa Sort [GameSetup] instances.
final class SortLevelBuilder implements ILevelBuilder<GameSetup> {
  LevelId? _levelId;
  int? _boardRadius;
  ILevelGoal? _goal;
  List<TileColor>? _colors;
  int? _seed;

  SortLevelBuilder withLevelId(LevelId levelId) {
    _levelId = levelId;
    return this;
  }

  SortLevelBuilder withBoardRadius(int radius) {
    _boardRadius = radius;
    return this;
  }

  SortLevelBuilder withGoal(ILevelGoal goal) {
    _goal = goal;
    return this;
  }

  SortLevelBuilder withColors(List<TileColor> colors) {
    _colors = colors;
    return this;
  }

  SortLevelBuilder withSeed(int seed) {
    _seed = seed;
    return this;
  }

  @override
  GameSetup build() {
    final radius = _boardRadius;
    final goal = _goal;
    final rawColors = _colors;
    final seed = _seed;
    if (radius == null || goal == null || rawColors == null || seed == null) {
      throw StateError('SortLevelBuilder requires radius, goal, colors, seed');
    }
    if (radius < 1) {
      throw ArgumentError.value(radius, 'boardRadius', 'must be at least 1');
    }
    final palette = List<TileColor>.unmodifiable(rawColors.toSet().toList());
    if (palette.length < 2) {
      throw ArgumentError.value(
        rawColors,
        'colors',
        'must contain at least 2 unique colors',
      );
    }
    if (goal is ColorsClearedGoal &&
        !goal.required.keys.every(palette.contains)) {
      throw ArgumentError.value(
        goal,
        'goal',
        'required colors must be included in level colors',
      );
    }
    final levelId = _levelId;
    return GameSetup(
      seed: seed,
      boardRadius: radius,
      levelId: levelId == null ? const None() : Some(levelId),
      spec: <String, Object>{'goal': goal, 'colors': palette},
    );
  }
}

/// Abstract Factory assembling the domain components for `hexa-sort`.
final class HexaSortFactory
    implements
        GameVariantFactory<ColorStack, PlaceStack, SortState, ColorStack> {
  const HexaSortFactory();

  static const GameId gameId = GameId('hexa-sort');

  @override
  GameId get id => gameId;

  @override
  BoardShape createBoardShape(GameSetup setup) =>
      HexagonShape(setup.boardRadius);

  @override
  IPieceSource<ColorStack> createPieceSource(GameSetup setup) =>
      SortStackSource(_colorsOf(setup));

  @override
  IGameRules<ColorStack, PlaceStack, SortState> createRules(GameSetup setup) =>
      HexaSortRules(createPieceSource(setup));

  @override
  IScoringPolicy<SortState> createScoring(GameSetup setup) =>
      const SortGoalScoring();

  @override
  IProgressModel createProgressModel() => LevelProgress();

  @override
  SortState createInitialState(GameSetup setup) {
    final source = createPieceSource(setup);
    final random = SeededRandom(setup.seed);
    return SortState(
      board: HexBoard<ColorStack>(createBoardShape(setup)),
      random: random,
      tray: List<ColorStack?>.generate(3, (_) => source.next(random)),
      goal: _goalOf(setup),
    );
  }

  static ILevelGoal _goalOf(GameSetup setup) {
    final goal = setup.spec['goal'];
    if (goal is! ILevelGoal) {
      throw ArgumentError.value(setup, 'setup', 'missing Sort goal in spec');
    }
    return goal;
  }

  static List<TileColor> _colorsOf(GameSetup setup) {
    final colors = setup.spec['colors'];
    if (colors is! List<TileColor>) {
      throw ArgumentError.value(setup, 'setup', 'missing Sort colors in spec');
    }
    return colors;
  }
}
