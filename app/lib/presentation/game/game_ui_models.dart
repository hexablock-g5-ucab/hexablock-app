import 'package:hexa_engine/hexa_engine.dart';

/// Categorizes player interactions on the hexagonal board or tray.
enum GestureKind { tap, drag, swipe }

/// Normalized gesture translated into a variant move by [IMoveInput].
final class BoardGesture {
  const BoardGesture({
    required this.kind,
    this.from,
    this.to,
    this.trayIndex,
    this.direction,
  });

  final GestureKind kind;
  final HexCoord? from;
  final HexCoord? to;
  final int? trayIndex;
  final HexDirection? direction;
}

/// Immutable board cell view-model exposed to [HexBoardView].
final class CellVM<TCell extends Object> {
  const CellVM({required this.coord, required this.content});

  final HexCoord coord;
  final Optional<TCell> content;
}

/// Immutable presentation snapshot exposed by [GameViewModel].
final class UiState {
  const UiState({
    this.score = const Score(),
    this.outcome = GameOutcome.ongoing,
    this.canUndo = false,
    this.canRedo = false,
    this.isVictory = false,
    this.canContinueAfterVictory = false,
    this.lastEvents = const <GameEvent>[],
    this.gestureIgnored = false,
    this.moveRejected = false,
  });

  final Score score;
  final GameOutcome outcome;
  final bool canUndo;
  final bool canRedo;
  final bool isVictory;
  final bool canContinueAfterVictory;
  final List<GameEvent> lastEvents;
  final bool gestureIgnored;
  final bool moveRejected;

  UiState copyWith({
    Score? score,
    GameOutcome? outcome,
    bool? canUndo,
    bool? canRedo,
    bool? isVictory,
    bool? canContinueAfterVictory,
    List<GameEvent>? lastEvents,
    bool? gestureIgnored,
    bool? moveRejected,
  }) => UiState(
    score: score ?? this.score,
    outcome: outcome ?? this.outcome,
    canUndo: canUndo ?? this.canUndo,
    canRedo: canRedo ?? this.canRedo,
    isVictory: isVictory ?? this.isVictory,
    canContinueAfterVictory:
        canContinueAfterVictory ?? this.canContinueAfterVictory,
    lastEvents: lastEvents ?? this.lastEvents,
    gestureIgnored: gestureIgnored ?? this.gestureIgnored,
    moveRejected: moveRejected ?? this.moveRejected,
  );
}

/// Translates a [BoardGesture] and current [UiState] into a variant's `TMove`,
/// returning `null` when the gesture does not represent a complete move.
abstract interface class IMoveInput<TMove> {
  TMove? toMove(BoardGesture gesture, UiState ui);

  void reset();
}
