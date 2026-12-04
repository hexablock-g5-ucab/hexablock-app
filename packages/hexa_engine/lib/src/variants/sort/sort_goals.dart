import '../../core/game_event.dart';
import '../../pieces/tile_color.dart';
import '../../scoring/scoring_policy.dart';
import 'hexa_sort_rules.dart';

/// Goal contract evaluated against the current [SortState].
abstract interface class ILevelGoal {
  bool isMet(SortState state);

  double progress(SortState state);
}

/// Reach at least [target] points (excluding completion time bonus).
final class ScoreGoal implements ILevelGoal {
  ScoreGoal(this.target) {
    if (target < 1) {
      throw ArgumentError.value(target, 'target', 'must be at least 1');
    }
  }

  final int target;

  @override
  bool isMet(SortState state) => state.points >= target;

  @override
  double progress(SortState state) => (state.points / target).clamp(0.0, 1.0);
}

/// Clear at least the required chip counts for each color in [required].
final class ColorsClearedGoal implements ILevelGoal {
  ColorsClearedGoal(Map<TileColor, int> required)
    : _required = Map<TileColor, int>.unmodifiable(required) {
    if (_required.isEmpty || _required.values.any((count) => count < 1)) {
      throw ArgumentError.value(
        required,
        'required',
        'must map at least one color to >= 1 chips',
      );
    }
  }

  final Map<TileColor, int> _required;

  Map<TileColor, int> get required => _required;

  @override
  bool isMet(SortState state) => _required.entries.every(
    (entry) => (state.cleared[entry.key] ?? 0) >= entry.value,
  );

  @override
  double progress(SortState state) {
    var earned = 0;
    var total = 0;
    for (final entry in _required.entries) {
      total += entry.value;
      final cleared = state.cleared[entry.key] ?? 0;
      earned += cleared > entry.value ? entry.value : cleared;
    }
    return (earned / total).clamp(0.0, 1.0);
  }
}

/// Completion time bonus tiers (`RULES.md` §2).
final class TimeTiers {
  const TimeTiers();

  int bonus(Duration elapsed) {
    if (elapsed.isNegative) {
      throw ArgumentError.value(elapsed, 'elapsed', 'must not be negative');
    }
    if (elapsed <= const Duration(minutes: 1)) return 100;
    if (elapsed <= const Duration(seconds: 150)) return 50;
    if (elapsed <= const Duration(minutes: 5)) return 10;
    return 0;
  }
}

/// Scoring policy summing match points earned and one-time victory bonus.
final class SortGoalScoring implements IScoringPolicy<SortState> {
  const SortGoalScoring({this._tiers = const TimeTiers()});

  final TimeTiers _tiers;

  @override
  int pointsFor(SortState before, SortState after, List<GameEvent> events) {
    final delta = after.points - before.points;
    final wonNow = !before.goal.isMet(before) && after.goal.isMet(after);
    return delta + (wonNow ? _tiers.bonus(after.elapsed) : 0);
  }
}
