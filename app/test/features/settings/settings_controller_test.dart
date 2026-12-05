import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'testing_api/settings_testing_api.dart';

void main() {
  group('FR-013 / FR-014 · SettingsController', () {
    test(
      'should_start_unmuted_with_system_locale_when_created_with_defaults',
      () {
        // Arrange & Act
        final api = SettingsControllerTestingApi().givenController();

        // Assert
        api.thenLocaleIs(null).thenIsMutedIs(false).thenListenerCallCountIs(0);
      },
    );

    test(
      'should_update_locale_and_notify_listeners_when_setting_supported_locale',
      () {
        // Arrange
        final api = SettingsControllerTestingApi().givenController();

        // Act
        api.whenSettingLocale(const Locale('es'));

        // Assert
        api.thenLocaleIs(const Locale('es')).thenListenerCallCountIs(1);
      },
    );

    test('should_reset_to_system_locale_when_setting_null_locale', () {
      // Arrange
      final api = SettingsControllerTestingApi().givenController(
        initialLocale: const Locale('en'),
      );

      // Act
      api.whenSettingLocale(null);

      // Assert
      api.thenLocaleIs(null).thenListenerCallCountIs(1);
    });

    test('should_not_notify_listeners_when_setting_same_locale', () {
      // Arrange
      final api = SettingsControllerTestingApi().givenController(
        initialLocale: const Locale('es'),
      );

      // Act
      api.whenSettingLocale(const Locale('es'));

      // Assert
      api.thenLocaleIs(const Locale('es')).thenListenerCallCountIs(0);
    });

    test('should_throw_argument_error_when_setting_unsupported_locale', () {
      // Arrange
      final api = SettingsControllerTestingApi().givenController();

      // Act
      api.whenSettingLocale(const Locale('fr'));

      // Assert
      api
          .thenArgumentErrorWasThrown()
          .thenLocaleIs(null)
          .thenListenerCallCountIs(0);
    });

    test('should_update_mute_state_and_invoke_callback_when_muting_audio', () {
      // Arrange
      final api = SettingsControllerTestingApi().givenController();

      // Act
      api.whenSettingMuted(true);

      // Assert
      api
          .thenIsMutedIs(true)
          .thenListenerCallCountIs(1)
          .thenMutedCallbacksEqual(const <bool>[true]);
    });

    test(
      'should_not_notify_or_invoke_callback_when_mute_state_is_unchanged',
      () {
        // Arrange
        final api = SettingsControllerTestingApi().givenController(
          initialMuted: true,
        );

        // Act
        api.whenSettingMuted(true);

        // Assert
        api
            .thenIsMutedIs(true)
            .thenListenerCallCountIs(0)
            .thenMutedCallbacksEqual(const <bool>[]);
      },
    );

    test('should_flip_mute_state_when_toggling_muted', () {
      // Arrange
      final api = SettingsControllerTestingApi().givenController(
        initialMuted: false,
      );

      // Act
      api.whenTogglingMuted();

      // Assert
      api
          .thenIsMutedIs(true)
          .thenListenerCallCountIs(1)
          .thenMutedCallbacksEqual(const <bool>[true]);
    });
  });
}
