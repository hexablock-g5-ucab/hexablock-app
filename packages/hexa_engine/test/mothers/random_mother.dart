/// Test data for the seeded generator: seeds, draw counts and bounds.
class RandomMother {
  static int seed() => 42;

  static int otherSeed() => 7;

  /// A seed whose low 31 bits equal those of [highSeed].
  static int lowSeed() => 1;

  /// [lowSeed] plus 2^31: the two differ only above bit 31.
  static int highSeed() => 1 + (1 << 31);

  /// Draws made before rebuilding or copying a generator.
  static int warmUpDraws() => 5;

  /// Length of the sequences that are compared.
  static int sequenceLength() => 20;

  /// Bound for the integers of a compared sequence.
  static int sequenceMax() => 1000000;

  /// Draws used to check bounds and spread.
  static int manyDraws() => 1000;

  static int smallMax() => 7;

  static int maxOfOne() => 1;

  /// Invalid request input: a bound of zero.
  static int zeroMax() => 0;

  /// Invalid request input: a negative bound.
  static int negativeMax() => -1;

  /// Invalid request input: a negative cursor.
  static int negativeCursor() => -1;
}
