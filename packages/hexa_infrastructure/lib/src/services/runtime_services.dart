import 'dart:async';
import 'dart:math' as math;

import 'package:hexa_application/hexa_application.dart';

/// Cryptographically unpredictable seed source for player-facing matches.
final class SecureSeedProvider implements ISeedProvider {
  SecureSeedProvider([math.Random? random])
    : _random = random ?? math.Random.secure();

  final math.Random _random;

  @override
  int newSeed() => _random.nextInt(1 << 30);
}

/// Monotonic elapsed-time adapter backed by Dart's [Stopwatch].
final class StopwatchClock implements IClock {
  StopwatchClock([Stopwatch? stopwatch])
    : _stopwatch = stopwatch ?? (Stopwatch()..start());

  final Stopwatch _stopwatch;

  void reset() => _stopwatch
    ..reset()
    ..start();

  @override
  Duration elapsed() => _stopwatch.elapsed;
}

/// Diagnostic logger writing non-sensitive operation summaries to standard
/// output or a custom sink.
final class DebugLogger implements ILogger {
  const DebugLogger([this._sink]);

  final void Function(String line)? _sink;

  @override
  void info(String message) => _emit('[INFO] $message');

  @override
  void error(String message, Type errorType, StackTrace stackTrace) =>
      _emit('[ERROR] $message ($errorType)');

  void _emit(String line) {
    final sink = _sink;
    if (sink != null) {
      sink(line);
      return;
    }
    Zone.current.print(line);
  }
}
