import 'dart:async';

import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../fakes/fake_sound_player.dart';

/// Sample domain event with a mapped sound in tests.
final class MappedAudioEvent extends GameEvent {
  MappedAudioEvent() : super();
}

/// Sample domain event without an explicit mapping in tests.
final class UnmappedAudioEvent extends GameEvent {
  UnmappedAudioEvent() : super();
}

/// Sample extra variant event registered dynamically after construction.
final class RegisteredAudioEvent extends GameEvent {
  RegisteredAudioEvent() : super();
}

/// Deterministic DSL driving [AudioManager] with a [FakeSoundPlayer].
final class AudioManagerTestApi {
  final FakeSoundPlayer _player = FakeSoundPlayer();
  late AudioManager _manager;
  final List<Object> _uncaughtErrors = <Object>[];
  String? _resolvedAsset;

  AudioManagerTestApi givenManager({
    Map<Type, String> sounds = const <Type, String>{},
    String? defaultSound,
    String? musicAsset = AudioManager.defaultMusicAsset,
    bool muted = false,
  }) {
    _manager = AudioManager(
      sounds: sounds.isEmpty
          ? <Type, String>{MappedAudioEvent: 'audio/lines_place.wav'}
          : sounds,
      player: _player,
      defaultSound: defaultSound,
      musicAsset: musicAsset,
      muted: muted,
    );
    return this;
  }

  AudioManagerTestApi givenMuted() {
    _manager.setMuted(true);
    return this;
  }

  AudioManagerTestApi givenSoundsRegistered() {
    _manager.registerSounds(<Type, String>{
      RegisteredAudioEvent: 'audio/merge_combine.wav',
    });
    return this;
  }

  AudioManagerTestApi givenMusicStarted() {
    _manager.startMusic();
    return this;
  }

  AudioManagerTestApi givenMusicStopped() {
    _manager.stopMusic();
    return this;
  }

  AudioManagerTestApi givenEffectFailure(Object error) {
    _player.effectError = error;
    return this;
  }

  AudioManagerTestApi givenPausedPlayMusic() {
    _player.playMusicGate = Completer<void>();
    return this;
  }

  Future<AudioManagerTestApi> givenStartedInFlightMusic() async {
    _manager.startMusic();
    await _flushQueue();
    return this;
  }

  Future<AudioManagerTestApi> givenPausedStopMusicAfterStart() async {
    _manager.startMusic();
    await _flushQueue();
    _player.stopMusicGate = Completer<void>();
    _manager.setMuted(true);
    await _flushQueue();
    return this;
  }

  Future<AudioManagerTestApi> whenMappedEventOccurs() async {
    _manager.onEvent(MappedAudioEvent());
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> whenUnmappedEventOccurs() async {
    _resolvedAsset = _manager.assetFor(UnmappedAudioEvent());
    _manager.onEvent(UnmappedAudioEvent());
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> whenRegisteredEventOccurs() async {
    _manager.onEvent(RegisteredAudioEvent());
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> whenEventOccursInGuardedZone() async {
    runZonedGuarded(
      () => _manager.onEvent(MappedAudioEvent()),
      (error, _) => _uncaughtErrors.add(error),
    );
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> givenMusicIsStarting() async {
    _player.musicStartup = Completer<void>();
    _manager.startMusic();
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> whenMutingDuringMusicStartup() async {
    _manager.setMuted(true);
    _player.musicStartup!.complete();
    await _flushQueue();
    return this;
  }

  void thenMusicIsSilentAfterStartupCompletes() {
    expect(_manager.isMuted, isTrue);
    expect(_player.musicPlaying, isFalse);
  }

  Future<AudioManagerTestApi> whenStartingMusic() async {
    _manager.startMusic();
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> whenStoppingMusic() async {
    _manager.stopMusic();
    await Future<void>.delayed(Duration.zero);
    return this;
  }

  Future<AudioManagerTestApi> whenSettingMuted(bool muted) async {
    _manager.setMuted(muted);
    await _flushQueue();
    return this;
  }

  Future<AudioManagerTestApi> whenMutingWhileMusicCompletes() async {
    _manager.setMuted(true);
    _player.playMusicGate!.complete();
    await _flushQueue();
    return this;
  }

  Future<AudioManagerTestApi> whenUnmutingThenMutingBeforeStopFinishes() async {
    _manager.setMuted(false);
    _manager.setMuted(true);
    _player.stopMusicGate!.complete();
    await _flushQueue();
    return this;
  }

  Future<AudioManagerTestApi> whenUnmappedScoreChangedOccurs() async {
    _manager.onEvent(ScoreChanged(const Score(10)));
    await _flushQueue();
    return this;
  }

  Future<AudioManagerTestApi> whenScoreChangedOccurs() async {
    _manager.onEvent(ScoreChanged(const Score(10)));
    await _flushQueue();
    return this;
  }

  Future<void> _flushQueue() async {
    for (var i = 0; i < 6; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<AudioManagerTestApi> whenDisposing() async {
    await _manager.dispose();
    return this;
  }

  void thenEffectWasPlayed(String expectedAsset) {
    expect(_player.effectCalls, <String>[expectedAsset]);
  }

  void thenNoEffectWasPlayed() {
    expect(_resolvedAsset, isNull);
    expect(_player.effectCalls, isEmpty);
  }

  void thenEffectsBlockedWhileMuted() {
    expect(_manager.isMuted, isTrue);
    expect(_player.effectCalls, isEmpty);
  }

  void thenRegisteredEffectPlayedWhileUnmuted(String expectedAsset) {
    expect(_manager.isMuted, isFalse);
    expect(_player.effectCalls, <String>[expectedAsset]);
  }

  void thenMusicStarted(String expectedAsset) {
    expect(_manager.isMusicActive, isTrue);
    expect(_player.musicCalls, <String>[expectedAsset]);
  }

  void thenMusicDidNotPlayImmediately() {
    expect(_manager.isMusicActive, isFalse);
    expect(_player.musicCalls, isEmpty);
  }

  void thenMusicWasStopped() {
    expect(_manager.isMusicActive, isFalse);
    expect(_player.stopMusicCalls, 1);
  }

  void thenMusicResumed(String expectedAsset) {
    expect(_manager.isMusicActive, isTrue);
    expect(_player.musicCalls, <String>[expectedAsset, expectedAsset]);
  }

  void thenMusicDidNotResume(String expectedAsset) {
    expect(_manager.isMusicActive, isFalse);
    expect(_player.musicCalls, <String>[expectedAsset]);
  }

  void thenMusicDidNotReplay(String expectedAsset) {
    expect(_player.stopMusicCalls, 0);
    expect(_player.musicCalls, <String>[expectedAsset]);
  }

  void thenExceptionWasSwallowedSafely() {
    expect(_player.effectCalls, hasLength(1));
    expect(_uncaughtErrors, isEmpty);
  }

  void thenErrorPropagated() {
    expect(_uncaughtErrors, hasLength(1));
    expect(_uncaughtErrors.single, isA<StateError>());
  }

  void thenDisposedAndMusicCleared() {
    expect(_manager.isMusicActive, isFalse);
    expect(_player.disposeCalls, 1);
  }

  void thenMusicStoppedStrictlyAfterInflightStart() {
    expect(_manager.isMuted, isTrue);
    expect(_manager.isMusicActive, isFalse);
    expect(_player.stopMusicCalls, 1);
    expect(_player.musicTimeline, const <String>[
      'playMusic:start',
      'playMusic:done',
      'stopMusic',
    ]);
  }

  void thenStalePlayWasSkippedWhileMuted(String expectedAsset) {
    expect(_manager.isMuted, isTrue);
    expect(_manager.isMusicActive, isFalse);
    expect(_player.musicCalls, <String>[expectedAsset]);
  }
}
