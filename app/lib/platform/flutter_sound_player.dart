import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Minimal playback deck seam wrapped by [FlutterSoundPlayer] so unit tests
/// can verify effect vs. loop-music routing without invoking platform channels.
abstract interface class IAudioDeck {
  Future<void> playAsset(String assetPath, {required bool loop});

  Future<void> stop();

  Future<void> dispose();
}

final class _AudioPlayersDeck implements IAudioDeck {
  _AudioPlayersDeck() : _player = AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> playAsset(String assetPath, {required bool loop}) async {
    if (!loop) {
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.play(
        AssetSource(assetPath),
        mode: PlayerMode.mediaPlayer,
        ctx: FlutterSoundPlayer.effectAudioContext,
      );
      return;
    }
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(
      AssetSource(assetPath),
      mode: PlayerMode.mediaPlayer,
      ctx: FlutterSoundPlayer.musicAudioContext,
    );
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

/// Platform [ISoundPlayer] adapter backed by `audioplayers` (`ADR-0007`),
/// isolating a bounded pool of non-focus SFX decks from looping background music.
final class FlutterSoundPlayer implements ISoundPlayer {
  FlutterSoundPlayer({
    IAudioDeck Function()? createEffectDeck,
    IAudioDeck Function()? createMusicDeck,
    int effectPoolSize = defaultEffectPoolSize,
  }) : _createEffectDeck = createEffectDeck ?? _defaultDeckFactory,
       _createMusicDeck = createMusicDeck ?? _defaultDeckFactory,
       _effectPoolSize = effectPoolSize {
    if (effectPoolSize < 1) {
      throw ArgumentError.value(
        effectPoolSize,
        'effectPoolSize',
        'must be at least 1',
      );
    }
  }

  static const int defaultEffectPoolSize = 4;

  /// Audio context for short SFX: requests no Android audio focus and mixes on
  /// iOS so overlapping effects never pause background music.
  @visibleForTesting
  static final AudioContext effectAudioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const <AVAudioSessionOptions>{
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

  /// Audio context for looping background music.
  @visibleForTesting
  static final AudioContext musicAudioContext = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const <AVAudioSessionOptions>{
        AVAudioSessionOptions.mixWithOthers,
      },
    ),
  );

  final IAudioDeck Function() _createEffectDeck;
  final IAudioDeck Function() _createMusicDeck;
  final int _effectPoolSize;

  final List<IAudioDeck> _effectDecks = <IAudioDeck>[];
  int _nextEffectSlot = 0;
  IAudioDeck? _musicDeck;

  static IAudioDeck _defaultDeckFactory() => _AudioPlayersDeck();

  @override
  Future<void> playEffect(String assetPath) {
    if (assetPath.trim().isEmpty) return Future<void>.value();
    final deck = _acquireEffectDeck();
    return deck.playAsset(assetPath, loop: false);
  }

  IAudioDeck _acquireEffectDeck() {
    if (_effectDecks.length < _effectPoolSize) {
      final created = _createEffectDeck();
      _effectDecks.add(created);
      _nextEffectSlot = (_nextEffectSlot + 1) % _effectPoolSize;
      return created;
    }
    final deck = _effectDecks[_nextEffectSlot];
    _nextEffectSlot = (_nextEffectSlot + 1) % _effectPoolSize;
    return deck;
  }

  @override
  Future<void> playMusic(String assetPath) {
    if (assetPath.trim().isEmpty) return Future<void>.value();
    final deck = _musicDeck ??= _createMusicDeck();
    return deck.playAsset(assetPath, loop: true);
  }

  @override
  Future<void> stopMusic() {
    final deck = _musicDeck;
    if (deck == null) return Future<void>.value();
    return deck.stop();
  }

  @override
  Future<void> dispose() async {
    final effects = List<IAudioDeck>.of(_effectDecks);
    final music = _musicDeck;
    _effectDecks.clear();
    _nextEffectSlot = 0;
    _musicDeck = null;
    for (final effect in effects) {
      await effect.dispose();
    }
    if (music != null) await music.dispose();
  }
}
