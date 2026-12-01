import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../fakes/counter_game.dart';
import '../mothers/score_mother.dart';

/// Scenarios for the score value object and the bonus multiplier.
class ScoreTestApi {
  late Score _score;
  late Score _original;
  Score? _result;
  late IScoringPolicy<CounterState> _inner;
  late double _factor;
  IScoringPolicy<CounterState>? _bonus;
  int? _points;
  List<Score>? _ranked;
  bool? _equal;
  ArgumentError? _rejection;

  ScoreTestApi givenATotalOfTen() {
    _score = ScoreMother.ten();
    _original = ScoreMother.ten();
    return this;
  }

  ScoreTestApi givenAPolicyScoringThePlacedValue() {
    _inner = PlacedValueScoring();
    return this;
  }

  ScoreTestApi givenAPolicyScoringTheTilesAdded() {
    _inner = TileGainScoring();
    return this;
  }

  ScoreTestApi givenAFactorOf(double factor) {
    _factor = factor;
    return this;
  }

  ScoreTestApi whenPointsAreAdded() {
    _result = _score.add(ScoreMother.points());
    return this;
  }

  ScoreTestApi whenComparedWithAnotherTotalOfTen() {
    _equal = _score == ScoreMother.ten();
    return this;
  }

  ScoreTestApi whenTotalsAreRanked() {
    _ranked = [ScoreMother.ten(), ScoreMother.five()]..sort();
    return this;
  }

  ScoreTestApi whenNoTotalIsGiven() {
    _result = const Score();
    return this;
  }

  /// Scores a turn that placed [value] through the bonus.
  ScoreTestApi whenTheBonusScoresATurnPlacing(int value) {
    _bonus = BonusMultiplierDecorator<CounterState>(
      inner: _inner,
      factor: _factor,
    );
    _points = _bonus!.pointsFor(
      ScoreMother.oneTile(),
      ScoreMother.oneTile(),
      ScoreMother.turnPlacing(value),
    );
    return this;
  }

  ScoreTestApi whenTheBonusScoresATurnFromOneTileToThree() {
    _bonus = BonusMultiplierDecorator<CounterState>(
      inner: _inner,
      factor: _factor,
    );
    _points = _bonus!.pointsFor(
      ScoreMother.oneTile(),
      ScoreMother.threeTiles(),
      const [],
    );
    return this;
  }

  ScoreTestApi whenTheBonusIsCreated() {
    try {
      _bonus = BonusMultiplierDecorator<CounterState>(
        inner: PlacedValueScoring(),
        factor: _factor,
      );
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }

  ScoreTestApi thenTheTotalIs(int value) {
    expect(_result?.value, value);
    return this;
  }

  ScoreTestApi thenTheOriginalTotalIsUnchanged() {
    expect(_score, _original);
    expect(_score.value, ScoreMother.ten().value);
    return this;
  }

  ScoreTestApi thenTheyAreEqualWithTheSameHash() {
    expect(_equal, isTrue);
    expect(_score.hashCode, ScoreMother.ten().hashCode);
    return this;
  }

  ScoreTestApi thenTheLowerTotalComesFirst() {
    expect(_ranked, [ScoreMother.five(), ScoreMother.ten()]);
    return this;
  }

  ScoreTestApi thenThePointsAre(int points) {
    expect(_points, points);
    return this;
  }

  ScoreTestApi thenTheBonusIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_rejection?.name, 'factor');
    expect(_bonus, isNull);
    return this;
  }
}
