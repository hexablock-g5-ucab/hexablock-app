/// Low-level audio playback port keeping `hexa_infrastructure` free of Flutter
/// plugin dependencies (`ADR-0007`).
abstract interface class ISoundPlayer {
  /// Plays a short fire-and-forget sound effect for [assetPath].
  Future<void> playEffect(String assetPath);

  /// Starts or switches looping background music for [assetPath].
  Future<void> playMusic(String assetPath);

  /// Stops active background music, if any.
  Future<void> stopMusic();

  /// Releases underlying audio resources.
  Future<void> dispose();
}

/// Safe silent [ISoundPlayer] used by default in headless and unit tests.
final class NoOpSoundPlayer implements ISoundPlayer {
  const NoOpSoundPlayer();

  @override
  Future<void> playEffect(String assetPath) => Future<void>.value();

  @override
  Future<void> playMusic(String assetPath) => Future<void>.value();

  @override
  Future<void> stopMusic() => Future<void>.value();

  @override
  Future<void> dispose() => Future<void>.value();
}
