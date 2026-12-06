import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/platform/flutter_sound_player.dart';

final class _FakeAudioDeck implements IAudioDeck {
  final List<({String path, bool loop})> played =
      <({String path, bool loop})>[];
  int stopCount = 0;
  int disposeCount = 0;

  @override
  Future<void> playAsset(String assetPath, {required bool loop}) async {
    played.add((path: assetPath, loop: loop));
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
  }
}

void main() {
  group('FR-013 · FlutterSoundPlayer platform adapter', () {
    test(
      'should_play_effect_without_loop_on_effect_deck_when_effect_requested',
      () async {
        // Arrange
        final effectDeck = _FakeAudioDeck();
        final musicDeck = _FakeAudioDeck();
        final player = FlutterSoundPlayer(
          createEffectDeck: () => effectDeck,
          createMusicDeck: () => musicDeck,
        );

        // Act
        await player.playEffect('audio/lines_place.wav');

        // Assert
        expect(effectDeck.played, const <({String path, bool loop})>[
          (path: 'audio/lines_place.wav', loop: false),
        ]);
        expect(musicDeck.played, isEmpty);
      },
    );

    test(
      'should_play_music_with_loop_on_music_deck_when_music_requested',
      () async {
        // Arrange
        final effectDeck = _FakeAudioDeck();
        final musicDeck = _FakeAudioDeck();
        final player = FlutterSoundPlayer(
          createEffectDeck: () => effectDeck,
          createMusicDeck: () => musicDeck,
        );

        // Act
        await player.playMusic('audio/bgm_loop.wav');

        // Assert
        expect(musicDeck.played, const <({String path, bool loop})>[
          (path: 'audio/bgm_loop.wav', loop: true),
        ]);
        expect(effectDeck.played, isEmpty);
      },
    );

    test(
      'should_ignore_blank_asset_path_without_creating_decks_when_empty',
      () async {
        // Arrange
        var createdCount = 0;
        final player = FlutterSoundPlayer(
          createEffectDeck: () {
            createdCount++;
            return _FakeAudioDeck();
          },
          createMusicDeck: () {
            createdCount++;
            return _FakeAudioDeck();
          },
        );

        // Act
        await player.playEffect('   ');
        await player.playMusic('');

        // Assert
        expect(createdCount, 0);
      },
    );

    test(
      'should_stop_only_active_music_deck_when_stop_music_is_called',
      () async {
        // Arrange
        final musicDeck = _FakeAudioDeck();
        final player = FlutterSoundPlayer(createMusicDeck: () => musicDeck);
        await player.playMusic('audio/bgm_loop.wav');

        // Act
        await player.stopMusic();

        // Assert
        expect(musicDeck.stopCount, 1);
      },
    );

    test('should_be_noop_when_stop_music_called_before_music_starts', () async {
      // Arrange
      var createdMusicDecks = 0;
      final player = FlutterSoundPlayer(
        createMusicDeck: () {
          createdMusicDecks++;
          return _FakeAudioDeck();
        },
      );

      // Act
      await player.stopMusic();

      // Assert
      expect(createdMusicDecks, 0);
    });

    test('should_dispose_all_created_decks_when_disposed', () async {
      // Arrange
      final effectDeck = _FakeAudioDeck();
      final musicDeck = _FakeAudioDeck();
      final player = FlutterSoundPlayer(
        createEffectDeck: () => effectDeck,
        createMusicDeck: () => musicDeck,
      );
      await player.playEffect('audio/lines_place.wav');
      await player.playMusic('audio/bgm_loop.wav');

      // Act
      await player.dispose();

      // Assert
      expect(effectDeck.disposeCount, 1);
      expect(musicDeck.disposeCount, 1);
    });
  });
}
