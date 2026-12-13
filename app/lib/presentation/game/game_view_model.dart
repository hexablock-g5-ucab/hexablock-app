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
    required this._clock,
  });

  final GameServiceFacade<TMove> _facade;
  final IMoveInput<TMove> _input;
  final GameId gameId;
  final IClock _clock;

  GameSession<Object, dynamic, GameState<Object>>? _session;
  UiState _state = const UiState();
  List<CellVM<Object>> _board = const <CellVM<Object>>[];
  Optional<LevelId> _currentLevelId = const None<LevelId>();
  Duration _matchStartElapsed = Duration.zero;
  int _acceptedMoves = 0;
  GameResult? _terminalResult;
  bool _finishSaved = false;
  bool _starting = false;
  bool _disposed = false;
  Future<void>? _finishInFlight;

  IMoveInput<TMove> get input => _input;

  // Immutable input for the presentation of the latest successful turn.
  ({GameState<Object> before, TMove move, List<GameEvent> events})? _visualTurn;
  ({GameState<Object> before, TMove move, List<GameEvent> events})?
  get visualTurn => _visualTurn;

  UiState get state => _state;

  List<CellVM<Object>> get board => _board;

  GameState<Object>? get gameState => _session?.engine.state;

  SessionState<Object, dynamic, GameState<Object>>? get sessionState =>
      _session?.state;

  Optional<LevelId> get currentLevelId => _currentLevelId;

  bool get isReady => _session != null;

  bool get hasUnsavedTerminalResult => _terminalResult != null && !_finishSaved;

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
    if (_starting || _disposed) return;
    _starting = true;
    try {
      await retrySaveIfNeeded();
      if (hasUnsavedTerminalResult || _disposed) return;
      final previous = _session;
      final result = await _facade.start(
        StartGameRequest(game: gameId, setup: setup),
      );
      if (result case Success(value: final nextSession)) {
        if (_disposed) {
          await nextSession.close();
          return;
        }
        _session = nextSession;
        _currentLevelId = setup?.levelId ?? const None<LevelId>();
        _matchStartElapsed = _clock.elapsed();
        _acceptedMoves = 0;
        _terminalResult = null;
        _finishSaved = false;
        _finishInFlight = null;
        _input.reset();
        _syncFromSession();
        final finish = _recordTerminalResultIfNeeded();
        notifyListeners();
        await previous?.close();
        await finish;
      }
    } finally {
      _starting = false;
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

    final before = session.engine.state;
    final result = await _facade.move(
      MoveRequest<TMove>(session: session, move: move),
    );
    if (_disposed || !identical(_session, session)) return;
    switch (result) {
      case Failure():
        _state = _state.copyWith(
          moveRejected: true,
          gestureIgnored: false,
          lastEvents: const <GameEvent>[],
        );
        notifyListeners();
      case Success(value: final moveResult):
        _acceptedMoves += 1;
        onAnimationsDone();
        _input.reset();
        _syncFromSession(lastEvents: moveResult.events);
        _visualTurn = (before: before, move: move, events: moveResult.events);
        final finish = _recordTerminalResultIfNeeded();
        notifyListeners();
        await finish;
    }
  }

  Future<void> onUndo() async {
    final session = _session;
    if (session == null || session.engine is! IUndoable) return;
    final result = await _facade.undo(session);
    if (result is Success<MoveResult, AppFailure>) {
      if (_acceptedMoves > 0) _acceptedMoves -= 1;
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
      _acceptedMoves += 1;
      _input.reset();
      _syncFromSession();
      final finish = _recordTerminalResultIfNeeded();
      notifyListeners();
      await finish;
    }
  }

  /// Retries persisting the finished match if a previous attempt failed (for
  /// example when the best score saved locally and score queueing failed).
  Future<void> retrySaveIfNeeded() async {
    final inFlight = _finishInFlight;
    if (inFlight != null) {
      await inFlight;
      return;
    }
    final pending = _terminalResult;
    if (pending == null || _finishSaved) return;
    await _dispatchFinish(pending);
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

  Future<void> _recordTerminalResultIfNeeded() async {
    final session = _session;
    if (session == null || _terminalResult != null) return;
    final outcome = session.engine.outcome;
    if (outcome == GameOutcome.ongoing) return;

    final rawElapsed = _clock.elapsed() - _matchStartElapsed;
    final elapsed = rawElapsed.isNegative ? Duration.zero : rawElapsed;
    final finished = GameResult(
      gameId: gameId,
      score: session.engine.score,
      outcome: outcome,
      levelId: _currentLevelId,
      moves: _acceptedMoves,
      elapsed: elapsed,
    );
    _terminalResult = finished;
    await _dispatchFinish(finished);
  }

  Future<void> _dispatchFinish(GameResult finished) async {
    if (_finishSaved) return;
    final existing = _finishInFlight;
    if (existing != null) {
      await existing;
      return;
    }
    final operation = () async {
      final result = await _facade.finish(finished);
      if (result is Success<Object, AppFailure> &&
          identical(_terminalResult, finished)) {
        _finishSaved = true;
      }
    }();
    _finishInFlight = operation;
    try {
      await operation;
    } finally {
      if (identical(_finishInFlight, operation)) {
        _finishInFlight = null;
        if (!_disposed) notifyListeners();
      }
    }
  }

  void _syncFromSession({List<GameEvent> lastEvents = const <GameEvent>[]}) {
    _visualTurn = null;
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
    _disposed = true;
    _session?.close();
    super.dispose();
  }
}
