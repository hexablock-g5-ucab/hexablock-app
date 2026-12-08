import 'package:audioplayers/audioplayers.dart';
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

    test('should_configure_effect_context_without_android_audio_focus_and_music_with_gain', () {
      // Arrange
      final effectCtx = FlutterSoundPlayer.effectAudioContext;
      final musicCtx = FlutterSoundPlayer.musicAudioContext;

      // Act & Assert
      expect(effectCtx.android.audioFocus, AndroidAudioFocus.none);
      expect(effectCtx.android.contentType, AndroidContentType.sonification);
      expect(
        effectCtx.iOS.options,
        contains(AVAudioSessionOptions.mixWithOthers),
      );
      expect(musicCtx.android.audioFocus, AndroidAudioFocus.gain);
      expect(musicCtx.android.contentType, AndroidContentType.music);
      expect(
        musicCtx.iOS.options,
        contains(AVAudioSessionOptions.mixWithOthers),
      );
    });

    test('should_rotate_across_bounded_effect_deck_pool_when_multiple_effects_play', () async {
      // Arrange
      final createdDecks = <_FakeAudioDeck>[];
      final player = FlutterSoundPlayer(
        effectPoolSize: 2,
        createEffectDeck: () {
          final deck = _FakeAudioDeck();
          createdDecks.add(deck);
          return deck;
        },
      );

      // Act
      await player.playEffect('audio/lines_place.wav');
      await player.playEffect('audio/lines_clear.wav');
      await player.playEffect('audio/sort_transfer.wav');

      // Assert
      expect(createdDecks, hasLength(2));
      expect(createdDecks[0].played, const <({String path, bool loop})>[
        (path: 'audio/lines_place.wav', loop: false),
        (path: 'audio/sort_transfer.wav', loop: false),
      ]);
      expect(createdDecks[1].played, const <({String path, bool loop})>[
        (path: 'audio/lines_clear.wav', loop: false),
      ]);
    });

    test(
      'should_dispose_all_pooled_effect_decks_and_music_deck_when_disposed',
      () async {
        // Arrange
        final effectDecks = <_FakeAudioDeck>[];
        final musicDeck = _FakeAudioDeck();
        final player = FlutterSoundPlayer(
          effectPoolSize: 2,
          createEffectDeck: () {
            final deck = _FakeAudioDeck();
            effectDecks.add(deck);
            return deck;
          },
          createMusicDeck: () => musicDeck,
        );
        await player.playEffect('audio/lines_place.wav');
        await player.playEffect('audio/lines_clear.wav');
        await player.playMusic('audio/bgm_loop.wav');

        // Act
        await player.dispose();

        // Assert
        expect(effectDecks, hasLength(2));
        expect(effectDecks.every((deck) => deck.disposeCount == 1), isTrue);
        expect(musicDeck.disposeCount, 1);
      },
    );

    test('should_reject_non_positive_effect_pool_size', () {
      // Arrange, Act & Assert
      expect(() => FlutterSoundPlayer(effectPoolSize: 0), throwsArgumentError);
    });
  });
}
