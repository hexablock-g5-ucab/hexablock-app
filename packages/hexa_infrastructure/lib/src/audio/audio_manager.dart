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
  Future<void> _musicOperations = Future<void>.value();

  bool get isMuted => _muted;

  bool get isMusicActive => _musicRequested && !_muted;

  /// Registers or updates variant event sound mappings without losing [isMuted].
  void registerSounds(Map<Type, String> sounds) {
    _sounds.addAll(sounds);
  }

  /// Resolves the mapped asset for [event], falling back to the default sound.
  String? assetFor(GameEvent event) =>
      _sounds[event.runtimeType] ?? _defaultSound;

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
    final asset = _musicAsset;
    if (asset == null || asset.trim().isEmpty) return;
    _runMusic(() => _player.playMusic(asset));
  }

  /// Stops looping background music and clears any pending resume on unmute.
  void stopMusic() {
    _musicRequested = false;
    _runMusic(_player.stopMusic);
  }

  /// Mutes or unmutes audio, stopping or resuming requested background music.
  void setMuted(bool muted) {
    if (_muted == muted) return;
    _muted = muted;
    if (_muted) {
      _runMusic(_player.stopMusic);
      return;
    }
    if (_musicRequested) {
      final asset = _musicAsset;
      if (asset != null && asset.trim().isNotEmpty) {
        _runMusic(() => _player.playMusic(asset));
      }
    }
  }

  /// Releases underlying audio resources and clears active music state.
  Future<void> dispose() async {
    _musicRequested = false;
    await _musicOperations;
    await _player.dispose();
  }

  /// A mute or stop must run after any in-flight platform start.
  void _runMusic(Future<void> Function() action) {
    final operation = _musicOperations.then((_) => action());
    _musicOperations = operation.catchError((Object _) {});
    _runSafely(() => operation);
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
