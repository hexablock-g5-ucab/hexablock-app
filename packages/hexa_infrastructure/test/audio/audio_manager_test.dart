import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';
import 'package:test/test.dart';

import '../testing_api/audio_manager_testing_api.dart';

void main() {
  group('FR-013 · AudioManager event effects & mute state', () {
    test('should_play_mapped_effect_when_event_occurs_and_unmuted', () async {
      // Arrange
      final api = AudioManagerTestApi().givenManager();

      // Act
      await api.whenMappedEventOccurs();

      // Assert
      api.thenEffectWasPlayed('audio/lines_place.wav');
    });

    test(
      'should_play_default_sound_when_event_is_unmapped_and_default_is_set',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager(
          defaultSound: AudioManager.defaultEventSound,
        );

        // Act
        await api.whenUnmappedEventOccurs();

        // Assert
        api.thenEffectWasPlayed(AudioManager.defaultEventSound);
      },
    );

    test(
      'should_ignore_event_when_event_is_unmapped_and_no_default_is_set',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager();

        // Act
        await api.whenUnmappedEventOccurs();

        // Assert
        api.thenNoEffectWasPlayed();
      },
    );

    test(
      'should_preserve_mute_state_and_add_new_mappings_when_registering_sounds',
      () async {
        // Arrange
        final api = AudioManagerTestApi()
            .givenManager()
            .givenSoundsRegistered();

        // Act
        await api.whenRegisteredEventOccurs();

        // Assert
        api.thenRegisteredEffectPlayedWhileUnmuted('audio/merge_combine.wav');
      },
    );

    test(
      'should_ignore_unmapped_score_changed_even_when_default_sound_is_set',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager(
          defaultSound: AudioManager.defaultEventSound,
        );

        // Act
        await api.whenUnmappedScoreChangedOccurs();

        // Assert
        api.thenNoEffectWasPlayed();
      },
    );

    test(
      'should_play_mapped_score_changed_when_explicitly_registered',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager(
          sounds: const <Type, String>{ScoreChanged: 'audio/lines_clear.wav'},
          defaultSound: AudioManager.defaultEventSound,
        );

        // Act
        await api.whenScoreChangedOccurs();

        // Assert
        api.thenEffectWasPlayed('audio/lines_clear.wav');
      },
    );

    test('should_suppress_sound_effects_when_muted', () async {
      // Arrange
      final api = AudioManagerTestApi().givenManager().givenMuted();

      // Act
      await api.whenMappedEventOccurs();

      // Assert
      api.thenEffectsBlockedWhileMuted();
    });
  });

  group('FR-013 · AudioManager background music & mute lifecycle', () {
    test('should_play_looping_music_when_started_unmuted', () async {
      // Arrange
      final api = AudioManagerTestApi().givenManager();

      // Act
      await api.whenStartingMusic();

      // Assert
      api.thenMusicStarted(AudioManager.defaultMusicAsset);
    });

    test(
      'should_not_play_music_while_muted_even_after_start_music_is_called',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager(muted: true);

        // Act
        await api.whenStartingMusic();

        // Assert
        api.thenMusicDidNotPlayImmediately();
      },
    );

    test('should_keep_music_silent_when_muted_during_startup', () async {
      // Arrange
      final api = await AudioManagerTestApi()
          .givenManager()
          .givenMusicIsStarting();

      // Act
      await api.whenMutingDuringMusicStartup();

      // Assert
      api.thenMusicIsSilentAfterStartupCompletes();
    });

    test('should_stop_active_music_when_muted', () async {
      // Arrange
      final api = AudioManagerTestApi().givenManager().givenMusicStarted();

      // Act
      await api.whenSettingMuted(true);

      // Assert
      api.thenMusicWasStopped();
    });

    test(
      'should_resume_requested_music_when_unmuted_after_being_muted',
      () async {
        // Arrange
        final api = AudioManagerTestApi()
            .givenManager()
            .givenMusicStarted()
            .givenMuted();

        // Act
        await api.whenSettingMuted(false);

        // Assert
        api.thenMusicResumed(AudioManager.defaultMusicAsset);
      },
    );

    test('should_not_resume_music_on_unmute_when_music_was_stopped', () async {
      // Arrange
      final api = AudioManagerTestApi()
          .givenManager()
          .givenMusicStarted()
          .givenMuted()
          .givenMusicStopped();

      // Act
      await api.whenSettingMuted(false);

      // Assert
      api.thenMusicDidNotResume(AudioManager.defaultMusicAsset);
    });

    test(
      'should_do_nothing_when_set_muted_is_called_with_same_value',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager().givenMusicStarted();

        // Act
        await api.whenSettingMuted(false);

        // Assert
        api.thenMusicDidNotReplay(AudioManager.defaultMusicAsset);
      },
    );

    test(
      'should_stop_music_after_inflight_start_completes_when_muted_mid_startup',
      () async {
        // Arrange
        final api = await AudioManagerTestApi()
            .givenManager()
            .givenPausedPlayMusic()
            .givenStartedInFlightMusic();

        // Act
        await api.whenMutingWhileMusicCompletes();

        // Assert
        api.thenMusicStoppedStrictlyAfterInflightStart();
      },
    );

    test(
      'should_skip_stale_start_music_when_muted_before_queued_start_runs',
      () async {
        // Arrange
        final api = await AudioManagerTestApi()
            .givenManager()
            .givenPausedStopMusicAfterStart();

        // Act
        await api.whenUnmutingThenMutingBeforeStopFinishes();

        // Assert
        api.thenStalePlayWasSkippedWhileMuted(AudioManager.defaultMusicAsset);
      },
    );
  });

  group('FR-013 · AudioManager resilience & disposal', () {
    test(
      'should_swallow_playback_exception_without_crashing_when_player_fails',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager().givenEffectFailure(
          const FormatException('corrupt wav'),
        );

        // Act
        await api.whenEventOccursInGuardedZone();

        // Assert
        api.thenExceptionWasSwallowedSafely();
      },
    );

    test(
      'should_propagate_dart_error_when_player_throws_state_error',
      () async {
        // Arrange
        final api = AudioManagerTestApi().givenManager().givenEffectFailure(
          StateError('audio programming defect'),
        );

        // Act
        await api.whenEventOccursInGuardedZone();

        // Assert
        api.thenErrorPropagated();
      },
    );

    test('should_dispose_player_and_clear_music_state_when_disposed', () async {
      // Arrange
      final api = AudioManagerTestApi().givenManager().givenMusicStarted();

      // Act
      await api.whenDisposing();

      // Assert
      api.thenDisposedAndMusicCleared();
    });
  });
}
