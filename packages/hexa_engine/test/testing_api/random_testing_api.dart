import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/random_mother.dart';

/// Scenarios for the seeded generator (NFR-008).
class RandomTestApi {
  /// The lowest and highest doubles drawn must fall this close to 0 and 1.
  static const double _spreadEdge = 0.05;

  late IRandom _random;
  late IRandom _other;
  late int _cursorBefore;
  late int _maxDrawn;
  final List<int> _sequence = [];
  final List<int> _otherSequence = [];
  final List<int> _integers = [];
  final List<double> _doubles = [];
  int _drawCount = 0;
  ArgumentError? _rejection;

  RandomTestApi givenAGenerator() {
    _random = SeededRandom(RandomMother.seed());
    return this;
  }

  RandomTestApi givenAGeneratorThatHasDrawnSeveralTimes() {
    _random = SeededRandom(RandomMother.seed());
    _drawSeveral(_random);
    return this;
  }

  RandomTestApi givenTwoGeneratorsWithTheSameSeed() {
    _random = SeededRandom(RandomMother.seed());
    _other = SeededRandom(RandomMother.seed());
    return this;
  }

  RandomTestApi givenTwoGeneratorsWithDifferentSeeds() {
    _random = SeededRandom(RandomMother.seed());
    _other = SeededRandom(RandomMother.otherSeed());
    return this;
  }

  RandomTestApi givenTwoGeneratorsWhoseSeedsDifferOnlyAboveBit31() {
    _random = SeededRandom(RandomMother.lowSeed());
    _other = SeededRandom(RandomMother.highSeed());
    return this;
  }

  RandomTestApi givenAGeneratorRebuiltFromTheSeedAndCursorOfAnother() {
    _random = SeededRandom(RandomMother.seed());
    _drawSeveral(_random);
    _other = SeededRandom(_random.seed, cursor: _random.cursor);
    return this;
  }

  RandomTestApi givenAGeneratorAndItsCopyAfterSomeDraws() {
    _random = SeededRandom(RandomMother.seed());
    _drawSeveral(_random);
    _other = _random.copy();
    return this;
  }

  RandomTestApi whenCreatedFromASeed() {
    _random = SeededRandom(RandomMother.seed());
    return this;
  }

  RandomTestApi whenCreatedWithANegativeCursor() {
    try {
      _random = SeededRandom(
        RandomMother.seed(),
        cursor: RandomMother.negativeCursor(),
      );
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }

  RandomTestApi whenBothDrawASequence() {
    _sequence.addAll(_drawSequence(_random));
    _otherSequence.addAll(_drawSequence(_other));
    return this;
  }

  /// Draws only from the copy built by
  /// [givenAGeneratorAndItsCopyAfterSomeDraws].
  RandomTestApi whenOnlyTheCopyDrawsASequence() {
    _cursorBefore = _random.cursor;
    _otherSequence.addAll(_drawSequence(_other));
    return this;
  }

  RandomTestApi whenItDrawsManyIntegersBelowASmallMax() =>
      _drawManyIntegersBelow(RandomMother.smallMax());

  RandomTestApi whenItDrawsManyIntegersBelowOne() =>
      _drawManyIntegersBelow(RandomMother.maxOfOne());

  RandomTestApi whenItDrawsManyDoubles() {
    for (var i = 0; i < RandomMother.manyDraws(); i++) {
      _doubles.add(_random.nextDouble());
    }
    return this;
  }

  RandomTestApi whenItDrawsIntegersAndDoublesInTurn() {
    for (var i = 0; i < RandomMother.sequenceLength(); i++) {
      _random.nextInt(RandomMother.smallMax());
      _random.nextDouble();
      _drawCount += 2;
    }
    return this;
  }

  RandomTestApi whenItDrawsBelowZero() =>
      _drawRejectedBelow(RandomMother.zeroMax());

  RandomTestApi whenItDrawsBelowANegativeMax() =>
      _drawRejectedBelow(RandomMother.negativeMax());

  RandomTestApi thenBothSequencesMatch() {
    expect(_sequence, hasLength(RandomMother.sequenceLength()));
    expect(_otherSequence, _sequence);
    return this;
  }

  RandomTestApi thenTheSequencesDiffer() {
    expect(_sequence, hasLength(RandomMother.sequenceLength()));
    expect(_otherSequence, isNot(_sequence));
    return this;
  }

  RandomTestApi thenTheOriginalHasNotMoved() {
    expect(_otherSequence, hasLength(RandomMother.sequenceLength()));
    expect(_random.cursor, _cursorBefore);
    return this;
  }

  RandomTestApi thenEveryIntegerIsBetweenZeroAndTheMax() {
    expect(_integers, hasLength(RandomMother.manyDraws()));
    expect(
      _integers,
      everyElement(allOf(greaterThanOrEqualTo(0), lessThan(_maxDrawn))),
    );
    return this;
  }

  RandomTestApi thenEveryValueBelowTheMaxAppears() {
    expect(_integers.toSet(), {for (var v = 0; v < _maxDrawn; v++) v});
    return this;
  }

  RandomTestApi thenEveryIntegerIsZero() {
    expect(_integers, hasLength(RandomMother.manyDraws()));
    expect(_integers, everyElement(0));
    return this;
  }

  RandomTestApi thenEveryDoubleIsInTheUnitInterval() {
    expect(_doubles, hasLength(RandomMother.manyDraws()));
    expect(
      _doubles,
      everyElement(allOf(greaterThanOrEqualTo(0.0), lessThan(1.0))),
    );
    return this;
  }

  RandomTestApi thenTheDoublesSpreadAcrossTheInterval() {
    expect(_doubles.any((d) => d < _spreadEdge), isTrue);
    expect(_doubles.any((d) => d > 1 - _spreadEdge), isTrue);
    return this;
  }

  RandomTestApi thenTheCursorCountsEveryDraw() {
    expect(_random.cursor, _drawCount);
    return this;
  }

  RandomTestApi thenTheCursorIsZero() {
    expect(_random.cursor, 0);
    return this;
  }

  RandomTestApi thenTheCursorIsUnchanged() {
    expect(_random.cursor, _cursorBefore);
    return this;
  }

  RandomTestApi thenTheDrawIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_rejection?.name, 'max');
    return this;
  }

  RandomTestApi thenTheGeneratorIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_rejection?.name, 'cursor');
    return this;
  }

  void _drawSeveral(IRandom random) {
    for (var i = 0; i < RandomMother.warmUpDraws(); i++) {
      random.nextInt(RandomMother.sequenceMax());
    }
  }

  List<int> _drawSequence(IRandom random) => [
    for (var i = 0; i < RandomMother.sequenceLength(); i++)
      random.nextInt(RandomMother.sequenceMax()),
  ];

  RandomTestApi _drawManyIntegersBelow(int max) {
    _maxDrawn = max;
    for (var i = 0; i < RandomMother.manyDraws(); i++) {
      _integers.add(_random.nextInt(max));
    }
    return this;
  }

  RandomTestApi _drawRejectedBelow(int max) {
    _cursorBefore = _random.cursor;
    try {
      _random.nextInt(max);
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }
}
