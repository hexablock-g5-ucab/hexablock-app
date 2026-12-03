import 'package:hexa_engine/hexa_engine.dart';

import '../ports/seed_provider.dart';
import '../session/game_catalog.dart';
import '../session/game_session.dart';
import 'result.dart';
import 'use_case.dart';

/// Input to [StartGameUseCase].
final class StartGameRequest {
  const StartGameRequest({required this.game, this.setup});

  final GameId game;
  final GameSetup? setup;
}

/// Input to [ApplyMoveUseCase].
final class MoveRequest<TMove> {
  const MoveRequest({required this.session, required this.move});

  final GameSession<Object, dynamic, GameState<Object>> session;
  final TMove move;
}

/// Output produced by [ApplyMoveUseCase], [UndoMoveUseCase] and
/// [RedoMoveUseCase].
final class MoveResult {
  MoveResult({
    required List<GameEvent> events,
    required this.outcome,
    required this.score,
  }) : events = List<GameEvent>.unmodifiable(events);

  final List<GameEvent> events;
  final GameOutcome outcome;
  final Score score;
}

/// Creates and starts a new [GameSession] for the requested variant using
/// [GameCatalog] and [ISeedProvider].
final class StartGameUseCase
    implements
        UseCase<
          StartGameRequest,
          GameSession<Object, dynamic, GameState<Object>>
        > {
  const StartGameUseCase({required this._catalog, required this._seeds});

  final GameCatalog _catalog;
  final ISeedProvider _seeds;

  @override
  Future<Result<GameSession<Object, dynamic, GameState<Object>>, AppFailure>>
  execute(StartGameRequest input) async {
    switch (_catalog.byId(input.game)) {
      case None():
        return const Failure(AppFailure(FailureKind.invalidInput));
      case Some(value: final module):
        final setup =
            input.setup ??
            GameSetup(
              seed: _seeds.newSeed(),
              boardRadius: module.defaultBoardRadius,
            );
        final session = module.createSession(setup)..start();
        return Success(session);
    }
  }
}

/// Applies a typed player move to an active [GameSession], converting engine or
/// session rejections into `Failure(FailureKind.invalidInput)`.
final class ApplyMoveUseCase<TMove>
    implements UseCase<MoveRequest<TMove>, MoveResult> {
  const ApplyMoveUseCase();

  @override
  Future<Result<MoveResult, AppFailure>> execute(
    MoveRequest<TMove> input,
  ) async {
    final turn = input.session.move(input.move);
    if (turn.events.any((event) => event is MoveRejected)) {
      return const Failure(AppFailure(FailureKind.invalidInput));
    }
    return Success(
      MoveResult(
        events: turn.events,
        outcome: input.session.engine.outcome,
        score: input.session.engine.score,
      ),
    );
  }
}

/// Undoes the last accepted move when the session's engine implements
/// [IUndoable], reconciling the session state afterwards.
final class UndoMoveUseCase
    implements
        UseCase<GameSession<Object, dynamic, GameState<Object>>, MoveResult> {
  const UndoMoveUseCase();

  @override
  Future<Result<MoveResult, AppFailure>> execute(
    GameSession<Object, dynamic, GameState<Object>> session,
  ) async {
    final engine = session.engine;
    if (engine is! IUndoable) {
      return const Failure(AppFailure(FailureKind.unsupported));
    }
    final undoable = engine as IUndoable;
    if (!undoable.undo()) {
      return const Failure(AppFailure(FailureKind.historyEmpty));
    }
    session.reconcileAfterHistoryChange();
    return Success(
      MoveResult(
        events: const <GameEvent>[],
        outcome: engine.outcome,
        score: engine.score,
      ),
    );
  }
}

/// Redoes the last undone move when the session's engine implements
/// [IRedoable], reconciling the session state afterwards.
final class RedoMoveUseCase
    implements
        UseCase<GameSession<Object, dynamic, GameState<Object>>, MoveResult> {
  const RedoMoveUseCase();

  @override
  Future<Result<MoveResult, AppFailure>> execute(
    GameSession<Object, dynamic, GameState<Object>> session,
  ) async {
    final engine = session.engine;
    if (engine is! IRedoable) {
      return const Failure(AppFailure(FailureKind.unsupported));
    }
    final redoable = engine as IRedoable;
    if (!redoable.redo()) {
      return const Failure(AppFailure(FailureKind.historyEmpty));
    }
    session.reconcileAfterHistoryChange();
    return Success(
      MoveResult(
        events: const <GameEvent>[],
        outcome: engine.outcome,
        score: engine.score,
      ),
    );
  }
}
