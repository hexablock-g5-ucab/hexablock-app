import 'dart:async';

import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Hand-written in-memory [ISoundPlayer] test double recording playback calls
/// and simulating delays or failures without platform plugins.
final class FakeSoundPlayer implements ISoundPlayer {
  final List<String> effectCalls = <String>[];
  final List<String> musicCalls = <String>[];
  final List<String> musicTimeline = <String>[];
  int stopMusicCalls = 0;
  int disposeCalls = 0;

  Completer<void>? playMusicGate;
  Completer<void>? stopMusicGate;

  Object? effectError;
  Object? musicError;
  Completer<void>? musicStartup;
  bool musicPlaying = false;
  Object? stopError;

  @override
  Future<void> playEffect(String assetPath) async {
    effectCalls.add(assetPath);
    if (effectError != null) throw effectError!;
  }

  @override
  Future<void> playMusic(String assetPath) async {
    musicCalls.add(assetPath);
    musicTimeline.add('playMusic:start');
    final gate = playMusicGate;
    if (gate != null && !gate.isCompleted) {
      await gate.future;
    }
    if (musicError != null) throw musicError!;
    await musicStartup?.future;
    musicTimeline.add('playMusic:done');
    musicPlaying = true;
  }

  @override
  Future<void> stopMusic() async {
    stopMusicCalls++;
    final gate = stopMusicGate;
    if (gate != null && !gate.isCompleted) {
      await gate.future;
    }
    musicTimeline.add('stopMusic');
    if (stopError != null) throw stopError!;
    musicPlaying = false;
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}
