import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Tries [primary] first and falls back to [fallback] when unavailable or empty.
final class FallbackLevelSource implements ILevelSource {
  const FallbackLevelSource({required this._primary, required this._fallback});

  final ILevelSource _primary;
  final ILevelSource _fallback;

  @override
  Future<Result<List<GameSetup>, AppFailure>> levels(GameId game) async =>
      switch (await _primary.levels(game)) {
        Success(:final value) when value.isNotEmpty => Success(value),
        Failure(error: AppFailure(kind: FailureKind.unsupported)) =>
          const Failure(AppFailure(FailureKind.unsupported)),
        _ => _fallback.levels(game),
      };
}
