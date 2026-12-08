import 'dart:async';

import 'package:hexa_engine/hexa_engine.dart';

import 'sound_player.dart';

/// Event-driven audio coordinator with variant sound mapping, fallback
/// default effect, looping background music, and shared mute state (`FR-013`).
class AudioManager {
  AudioManager({
    Map<Type, String> sounds = const <Type, String>{},
    this._player = const NoOpSoundPlayer(),
    this._defaultSound,
    this._musicAsset = defaultMusicAsset,
    this._muted = false,
  }) : _sounds = <Type, String>{...sounds};

  static const String defaultEventSound = 'audio/default_event.wav';
  static const String defaultMusicAsset = 'audio/bgm_loop.wav';

  final Map<Type, String> _sounds;
  final ISoundPlayer _player;
  final String? _defaultSound;
  final String? _musicAsset;
  bool _muted;
  bool _musicRequested = false;
  Future<void>? _musicInFlight;
  int _musicRevision = 0;

  bool get isMuted => _muted;

  bool get isMusicActive => _musicRequested && !_muted;

  /// Registers or updates variant event sound mappings without losing [isMuted].
  void registerSounds(Map<Type, String> sounds) {
    _sounds.addAll(sounds);
  }

  /// Resolves the mapped asset for [event], ignoring unmapped [ScoreChanged]
  /// so score bookkeeping never overrides move, clear, or outcome sounds.
  String? assetFor(GameEvent event) {
    final mapped = _sounds[event.runtimeType];
    if (mapped != null) return mapped;
    if (event is ScoreChanged) return null;
    return _defaultSound;
  }

  /// Plays the sound effect mapped to [event] unless muted or unmapped.
  void onEvent(GameEvent event) {
    if (_muted) return;
    final asset = assetFor(event);
    if (asset == null || asset.trim().isEmpty) return;
    _runSafely(() => _player.playEffect(asset));
  }

  /// Requests looping background music, playing immediately unless muted.
  void startMusic() {
    _musicRequested = true;
    if (_muted) return;
    _enqueueMusicPlay();
  }

  /// Stops looping background music and clears any pending resume on unmute.
  void stopMusic() {
    _musicRequested = false;
    _scheduleMusicStep((_) => _player.stopMusic());
  }

  /// Mutes or unmutes audio, stopping or resuming requested background music.
  void setMuted(bool muted) {
    if (_muted == muted) return;
    _muted = muted;
    if (_muted) {
      _scheduleMusicStep((_) => _player.stopMusic());
      return;
    }
    if (_musicRequested) {
      _enqueueMusicPlay();
    }
  }

  /// Releases underlying audio resources after awaiting pending music steps.
  Future<void> dispose() async {
    _musicRequested = false;
    _musicRevision++;
    final pending = _musicInFlight;
    if (pending != null) {
      await pending.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    }
    await _player.dispose();
  }

  void _enqueueMusicPlay() {
    final asset = _musicAsset;
    if (asset == null || asset.trim().isEmpty) return;
    _scheduleMusicStep((revision) async {
      if (_muted || !_musicRequested || revision != _musicRevision) return;
      await _player.playMusic(asset);
    });
  }

  void _scheduleMusicStep(Future<void> Function(int revision) action) {
    final revision = ++_musicRevision;
    final previous = _musicInFlight;
    final settledPrevious = previous?.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    final run = settledPrevious == null
        ? Future<void>.sync(() => action(revision))
        : settledPrevious.then(
            (_) => Future<void>.sync(() => action(revision)),
          );
    final guarded = run.then(
      (_) {},
      onError: (Object error, StackTrace stack) {
        if (error is! Exception) {
          Error.throwWithStackTrace(error, stack);
        }
      },
    );
    late final Future<void> current;
    current = guarded.whenComplete(() {
      if (identical(_musicInFlight, current)) {
        _musicInFlight = null;
      }
    });
    _musicInFlight = current;
    unawaited(current);
  }

  void _runSafely(Future<void> Function() action) {
    unawaited(
      Future<void>.sync(action).then(
        (_) {},
        onError: (Object error, StackTrace stack) {
          if (error is! Exception) {
            Error.throwWithStackTrace(error, stack);
          }
        },
      ),
    );
  }
}
