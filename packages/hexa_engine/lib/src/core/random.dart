/// Source of randomness that travels in the game state, so a turn can be
/// replayed and undone exactly (NFR-008).
abstract interface class IRandom {
  /// The seed the sequence starts from.
  int get seed;

  /// How many numbers have been drawn since the seed. Together with [seed]
  /// it is the reproducible position that is saved and restored.
  int get cursor;

  /// The next integer in `[0, max)`. Throws an [ArgumentError] when [max] is
  /// not positive, without consuming a draw.
  int nextInt(int max);

  /// The next double in `[0, 1)`.
  double nextDouble();

  /// An independent generator at the same position: drawing from one does
  /// not move the other.
  IRandom copy();
}

/// SplitMix64. It is counter-based: the n-th number depends only on the seed
/// and n, so rebuilding a generator from `(seed, cursor)` is one step instead
/// of replaying `cursor` draws.
///
/// It relies on the wrapping 64-bit integers of the Dart VM and AOT
/// compilers. JavaScript numbers would give other sequences; the app ships as
/// an Android APK, not for the web.
class SeededRandom implements IRandom {
  /// Creates a generator at position [cursor] of the sequence of [seed].
  SeededRandom(this.seed, {int cursor = 0})
    : _cursor = cursor,
      _state = _mix(seed) + cursor * _gamma {
    if (cursor < 0) {
      throw ArgumentError.value(cursor, 'cursor', 'must not be negative');
    }
  }

  /// The golden-ratio increment of SplitMix64.
  static const int _gamma = 0x9e3779b97f4a7c15;

  /// 2^-53: scales the top 53 bits of a draw into `[0, 1)`.
  static const double _unit = 1 / (1 << 53);

  @override
  final int seed;

  int _cursor;
  int _state;

  @override
  int get cursor => _cursor;

  @override
  int nextInt(int max) {
    if (max <= 0) {
      throw ArgumentError.value(max, 'max', 'must be positive');
    }
    // Dart's % is never negative for a positive divisor.
    return _next() % max;
  }

  @override
  double nextDouble() => (_next() >>> 11) * _unit;

  @override
  IRandom copy() => SeededRandom(seed, cursor: _cursor);

  int _next() {
    _cursor++;
    _state += _gamma;
    return _mix(_state);
  }

  /// The SplitMix64 finaliser, a bijection on 64-bit integers.
  static int _mix(int value) {
    var z = value;
    z = (z ^ (z >>> 30)) * 0xbf58476d1ce4e5b9;
    z = (z ^ (z >>> 27)) * 0x94d049bb133111eb;
    return z ^ (z >>> 31);
  }
}
