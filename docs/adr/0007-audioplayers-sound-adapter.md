# ADR-0007 — audioplayers for game sound effects and background music

- Status: Proposed
- Date: 2026-12-06
- Deciders: Jonathan (Role B, proposer and FR-013 owner); team review in the pull request

## Context

`FR-013` requires sound effects and background music with a shared mute toggle (`AudioManager` in the v6.3 class diagram, already integrated with `SettingsController` from `#51` and `GameServiceFacade` / `AppProviders` from `#36` and `#44`).

- `packages/hexa_infrastructure` is **pure Dart** (enforced by `packages/hexa_infrastructure/test/architecture_test.dart`, per [ADR-0004](0004-dio-http-client.md)); Flutter platform plugins cannot live in `hexa_infrastructure`.
- Game modules (`HexaLinesModule`, `HexaSortModule`, `HexaMergeModule`) already expose immutable `Map<Type, String> get sounds` mappings (`audio/*.wav`), and `GameServiceFacade` currently holds a stub `AudioManager` awaiting a real adapter and bundled audio files.
- Unit tests run headless in CI (Ubuntu) and on Windows without audio hardware, while release APK builds on Android must keep existing SDK settings (`minSdk = flutter.minSdkVersion`, API 24 on Flutter 3.50).

## Decision

1. Define a pure-Dart port `ISoundPlayer` (with `const NoOpSoundPlayer()` default) and relocate `AudioManager` to `packages/hexa_infrastructure/lib/src/audio/` (exported from `hexa_infrastructure.dart` and re-exported by `game_service_facade.dart` for backwards compatibility).
2. `AudioManager` supports mapped event SFX, an optional `defaultSound` fallback, a looping `musicAsset` (`startMusic()`, `stopMusic()`), mute synchronization (`setMuted(true)` stops active music and blocks effects; `setMuted(false)` resumes requested music), and exception safety (ignoring `Exception` failures from audio channels while propagating `Error`s).
3. Add `audioplayers: ^6.8.1` (`audioplayers_android: 5.3.0`, whose `minSdkVersion 19` fits Flutter's default `minSdk 24` with no `build.gradle.kts` edits) to `app/pubspec.yaml`.
4. Implement `FlutterSoundPlayer implements ISoundPlayer` in `app/lib/platform/flutter_sound_player.dart` with separate lazily created `PlayerMode.mediaPlayer` decks behind `IAudioDeck`: a bounded round-robin pool (`defaultEffectPoolSize = 4`, `ReleaseMode.stop`) configured with `AndroidAudioFocus.none` + iOS `mixWithOthers` so rapid/overlapping SFX never steal focus or stall Android `SoundPool`, and a dedicated music deck (`ReleaseMode.loop`, `AndroidAudioFocus.gain` + iOS `mixWithOthers`).
5. Bundle 11 lightweight synthesized mono 16-bit PCM `.wav` assets under `app/assets/audio/` and declare `- assets/audio/` in `app/pubspec.yaml` (`AudioCache`'s default `'assets/'` prefix resolves `'audio/*.wav'` directly).

## Alternatives considered

- **`just_audio`:** heavier focus on streaming playlists; `audioplayers` provides lighter `PlayerMode.lowLatency` SFX playback and explicit `ReleaseMode.loop` out of the box with zero native boilerplate.
- **Custom Android `MethodChannel` + `SoundPool`/`MediaPlayer`:** duplicates platform lifecycle handling across Android/Windows without benefit over an established plugin.
- **Putting `audioplayers` directly in `hexa_infrastructure`:** breaks pure-Dart `dart test` isolation in `packages/hexa_infrastructure`.

## Consequences

- `pubspec.lock` gains `audioplayers` and its federated platform packages (`audioplayers_android`, `_darwin`, `_linux`, `_platform_interface`, `_web`, `_windows`, `http`, `synchronized`, `uuid`), all isolated in `app/`.
- `app/assets/audio/` adds ~300 KB total across all 11 WAV assets (easily replaceable with mastered WAVs later without touching code).
- Headless tests exercise `AudioManager` via `FakeSoundPlayer`, `FlutterSoundPlayer` via `IAudioDeck`, and real asset bundling via `rootBundle`.
