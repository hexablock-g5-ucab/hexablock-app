import 'dart:async';

import 'package:hexa_infrastructure/hexa_infrastructure.dart';

/// Hand-written in-memory [ISoundPlayer] test double recording playback calls
/// and simulating failures without platform plugins.
final class FakeSoundPlayer implements ISoundPlayer {
  final List<String> effectCalls = <String>[];
  final List<String> musicCalls = <String>[];
  int stopMusicCalls = 0;
  int disposeCalls = 0;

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
    if (musicError != null) throw musicError!;
    await musicStartup?.future;
    musicPlaying = true;
  }

  @override
  Future<void> stopMusic() async {
    stopMusicCalls++;
    if (stopError != null) throw stopError!;
    musicPlaying = false;
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
  }
}
