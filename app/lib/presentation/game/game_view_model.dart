import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:material_ui/material_ui.dart';

import 'game_service_facade.dart';
import 'game_ui_models.dart';

/// Presentation ViewModel mediating between [GameScreen] / [HexBoardView] and
/// [GameServiceFacade]. Remains completely variant-agnostic (OCP).
class GameViewModel<TMove> extends ChangeNotifier {
  GameViewModel({
    required this._facade,
    required this._input,
    required this.gameId,
  });

  final GameServiceFacade<TMove> _facade;
  final IMoveInput<TMove> _input;
  final GameId gameId;

  GameSession<Object, dynamic, GameState<Object>>? _session;
  UiState _state = const UiState();
  List<CellVM<Object>> _board = const <CellVM<Object>>[];

  IMoveInput<TMove> get input => _input;

  UiState get state => _state;

  List<CellVM<Object>> get board => _board;

  GameState<Object>? get gameState => _session?.engine.state;

  SessionState<Object, dynamic, GameState<Object>>? get sessionState =>
      _session?.state;

  bool get isReady => _session != null;

  /// Clears transient gesture/rejection banners when a module updates its own
  /// local control selection (such as tray slot or piece rotation).
  void notifyControlsChanged() {
    _state = _state.copyWith(
      lastEvents: const <GameEvent>[],
      gestureIgnored: false,
      moveRejected: false,
    );
    notifyListeners();
  }

  Future<void> startNewGame({GameSetup? setup}) async {
    final previous = _session;
    final result = await _facade.start(
      StartGameRequest(game: gameId, setup: setup),
    );
    if (result case Success(value: final nextSession)) {
      _session = nextSession;
      _input.reset();
      _syncFromSession();
      notifyListeners();
      await previous?.close();
    }
  }

  Future<void> onGesture(BoardGesture gesture) async {
    final session = _session;
    if (session == null) return;

    final move = _input.toMove(gesture, _state);
    if (move == null) {
      _state = _state.copyWith(
        gestureIgnored: true,
        moveRejected: false,
        lastEvents: const <GameEvent>[],
      );
      notifyListeners();
      return;
    }

    final result = await _facade.move(
      MoveRequest<TMove>(session: session, move: move),
    );
    switch (result) {
      case Failure():
        _state = _state.copyWith(
          moveRejected: true,
          gestureIgnored: false,
          lastEvents: const <GameEvent>[],
        );
        notifyListeners();
      case Success(value: final moveResult):
        onAnimationsDone();
        _input.reset();
        _syncFromSession(lastEvents: moveResult.events);
        notifyListeners();
    }
  }

  Future<void> onUndo() async {
    final session = _session;
    if (session == null || session.engine is! IUndoable) return;
    final result = await _facade.undo(session);
    if (result is Success<MoveResult, AppFailure>) {
      _input.reset();
      _syncFromSession();
      notifyListeners();
    }
  }

  Future<void> onRedo() async {
    final session = _session;
    if (session == null || session.engine is! IRedoable) return;
    final result = await _facade.redo(session);
    if (result is Success<MoveResult, AppFailure>) {
      _input.reset();
      _syncFromSession();
      notifyListeners();
    }
  }

  void onContinuePlaying() {
    final session = _session;
    if (session == null) return;
    session.continuePlaying();
    _syncFromSession();
    notifyListeners();
  }

  void onAnimationsDone() {
    _session?.finishResolving();
  }

  void _syncFromSession({List<GameEvent> lastEvents = const <GameEvent>[]}) {
    final session = _session;
    if (session == null) return;
    final engine = session.engine;
    final boardObj = engine.state.board;
    _board = List<CellVM<Object>>.unmodifiable([
      for (final coord in boardObj.shape.cells)
        CellVM<Object>(
          coord: coord,
          content: switch (boardObj[coord]) {
            final cell? => Some<Object>(cell),
            null => const None<Object>(),
          },
        ),
    ]);
    final canUndo = engine is IUndoable && (engine as IUndoable).canUndo;
    final canRedo = engine is IRedoable && (engine as IRedoable).canRedo;
    final isVictory =
        session.state is VictoryState<Object, dynamic, GameState<Object>>;
    _state = UiState(
      score: engine.score,
      outcome: engine.outcome,
      canUndo: canUndo,
      canRedo: canRedo,
      isVictory: isVictory,
      canContinueAfterVictory:
          isVictory && engine.outcome == GameOutcome.ongoing,
      lastEvents: List<GameEvent>.unmodifiable(lastEvents),
    );
  }

  @override
  void dispose() {
    _session?.close();
    super.dispose();
  }
}
