import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Event-driven audio coordinator with variant sound mapping and mute support.
class AudioManager {
  AudioManager({Map<Type, String> sounds = const <Type, String>{}})
    : _sounds = <Type, String>{...sounds};

  final Map<Type, String> _sounds;
  bool _muted = false;

  bool get isMuted => _muted;

  /// Registers or updates variant event sound mappings without losing [isMuted].
  void registerSounds(Map<Type, String> sounds) {
    _sounds.addAll(sounds);
  }

  String? assetFor(GameEvent event) => _sounds[event.runtimeType];

  void onEvent(GameEvent event) {
    if (_muted) return;
    // Device audio playback adapter connects here once audio assets land.
    assetFor(event);
  }

  void setMuted(bool muted) {
    _muted = muted;
  }
}

/// Facade bundling decorated gameplay [UseCase] collaborators and [AudioManager]
/// for [GameViewModel].
final class GameServiceFacade<TMove> {
  GameServiceFacade({
    required UseCase<
      StartGameRequest,
      GameSession<Object, dynamic, GameState<Object>>
    >
    startUseCase,
    required UseCase<MoveRequest<TMove>, MoveResult> moveUseCase,
    required UseCase<
      GameSession<Object, dynamic, GameState<Object>>,
      MoveResult
    >
    undoUseCase,
    required UseCase<
      GameSession<Object, dynamic, GameState<Object>>,
      MoveResult
    >
    redoUseCase,
    UseCase<GameResult, Object>? finishUseCase,
    AudioManager? audio,
  }) : _start = startUseCase,
       _move = moveUseCase,
       _undo = undoUseCase,
       _redo = redoUseCase,
       _finish = finishUseCase,
       _audio = audio ?? AudioManager();

  final UseCase<
    StartGameRequest,
    GameSession<Object, dynamic, GameState<Object>>
  >
  _start;
  final UseCase<MoveRequest<TMove>, MoveResult> _move;
  final UseCase<GameSession<Object, dynamic, GameState<Object>>, MoveResult>
  _undo;
  final UseCase<GameSession<Object, dynamic, GameState<Object>>, MoveResult>
  _redo;
  final UseCase<GameResult, Object>? _finish;
  final AudioManager _audio;

  Future<Result<GameSession<Object, dynamic, GameState<Object>>, AppFailure>>
  start(StartGameRequest request) => _start.execute(request);

  Future<Result<MoveResult, AppFailure>> move(
    MoveRequest<TMove> request,
  ) async {
    final result = await _move.execute(request);
    if (result case Success(value: final moveResult)) {
      moveResult.events.forEach(_audio.onEvent);
    }
    return result;
  }

  Future<Result<MoveResult, AppFailure>> undo(
    GameSession<Object, dynamic, GameState<Object>> session,
  ) => _undo.execute(session);

  Future<Result<MoveResult, AppFailure>> redo(
    GameSession<Object, dynamic, GameState<Object>> session,
  ) => _redo.execute(session);

  Future<Result<Object, AppFailure>> finish(GameResult result) async {
    final finishUseCase = _finish;
    if (finishUseCase == null) {
      return const Success(Object());
    }
    return finishUseCase.execute(result);
  }

  void setMuted(bool muted) => _audio.setMuted(muted);
}
