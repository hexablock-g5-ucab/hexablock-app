import 'dart:async';

import 'package:hexa_application/hexa_application.dart';

/// A use case written by hand for the view model tests: every call records
/// its input and waits until the test answers that call by its position, so
/// a test can answer a later call before an earlier one, or make a call
/// throw.
final class ControlledUseCase<I, O> implements UseCase<I, O> {
  final List<I> inputs = [];

  final List<Completer<Result<O, AppFailure>>> _calls = [];

  void answer(int call, Result<O, AppFailure> result) =>
      _calls[call].complete(result);

  void breakWith(int call, Object error) => _calls[call].completeError(error);

  @override
  Future<Result<O, AppFailure>> execute(I input) {
    inputs.add(input);
    final call = Completer<Result<O, AppFailure>>();
    _calls.add(call);
    return call.future;
  }
}
