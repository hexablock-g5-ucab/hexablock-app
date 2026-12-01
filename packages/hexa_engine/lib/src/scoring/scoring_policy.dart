import '../core/game_event.dart';

/// How a variant turns an accepted turn into points (Strategy).
abstract interface class IScoringPolicy<TState> {
  /// The points of the turn from [before] to [after] that produced the rule
  /// [events].
  int pointsFor(TState before, TState after, List<GameEvent> events);
}

/// Multiplies the points of another policy and rounds to the nearest whole
/// point, halves away from zero (Decorator).
class BonusMultiplierDecorator<TState> implements IScoringPolicy<TState> {
  /// Throws an [ArgumentError] when [factor] is not a positive, finite
  /// number.
  BonusMultiplierDecorator({required this._inner, required double factor})
    : _factor = factor {
    if (!(factor > 0) || !factor.isFinite) {
      throw ArgumentError.value(
        factor,
        'factor',
        'must be positive and finite',
      );
    }
  }

  final IScoringPolicy<TState> _inner;
  final double _factor;

  @override
  int pointsFor(TState before, TState after, List<GameEvent> events) =>
      (_inner.pointsFor(before, after, events) * _factor).round();
}
