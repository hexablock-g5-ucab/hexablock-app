import 'package:audioplayers/audioplayers.dart';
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
    await _player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
    await _player.play(
      AssetSource(assetPath),
      mode: loop ? PlayerMode.mediaPlayer : PlayerMode.lowLatency,
    );
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

/// Platform [ISoundPlayer] adapter backed by `audioplayers` (`ADR-0007`),
/// isolating short low-latency effects from looping background music.
final class FlutterSoundPlayer implements ISoundPlayer {
  FlutterSoundPlayer({
    IAudioDeck Function()? createEffectDeck,
    IAudioDeck Function()? createMusicDeck,
  }) : _createEffectDeck = createEffectDeck ?? _defaultDeckFactory,
       _createMusicDeck = createMusicDeck ?? _defaultDeckFactory;

  final IAudioDeck Function() _createEffectDeck;
  final IAudioDeck Function() _createMusicDeck;

  IAudioDeck? _effectDeck;
  IAudioDeck? _musicDeck;

  static IAudioDeck _defaultDeckFactory() => _AudioPlayersDeck();

  @override
  Future<void> playEffect(String assetPath) {
    if (assetPath.trim().isEmpty) return Future<void>.value();
    final deck = _effectDeck ??= _createEffectDeck();
    return deck.playAsset(assetPath, loop: false);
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
    final effect = _effectDeck;
    final music = _musicDeck;
    _effectDeck = null;
    _musicDeck = null;
    if (effect != null) await effect.dispose();
    if (music != null) await music.dispose();
  }
}
