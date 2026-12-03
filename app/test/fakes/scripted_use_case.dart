import 'dart:async';

import 'package:hexa_application/hexa_application.dart';

/// A use case written by hand for the view model tests: it records every
/// input it receives and answers with the scripted result. While [hold] is
/// on, it waits until [release] is called, so a test can submit twice while
/// the first call is pending.
final class ScriptedUseCase<I, O> implements UseCase<I, O> {
  ScriptedUseCase(this._result);

  Result<O, AppFailure> _result;

  final List<I> inputs = [];

  Completer<void>? _gate;

  void answer(Result<O, AppFailure> result) => _result = result;

  void hold() => _gate = Completer<void>();

  void release() => _gate?.complete();

  @override
  Future<Result<O, AppFailure>> execute(I input) async {
    inputs.add(input);
    await _gate?.future;
    return _result;
  }
}
