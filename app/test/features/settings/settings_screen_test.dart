import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'testing_api/settings_testing_api.dart';

void main() {
  group('FR-013 / FR-014 · SettingsScreen', () {
    testWidgets(
      'should_render_audio_switch_and_language_chips_when_screen_opens',
      (WidgetTester tester) async {
        // Arrange
        final api = SettingsScreenTestingApi(tester);

        // Act
        await api.givenOpenedScreen(initialLocale: const Locale('en'));

        // Assert
        api
            .thenControlsVisible()
            .thenTextVisible('Settings')
            .thenTextVisible('Sound effects and music are active.');
      },
    );

    testWidgets(
      'should_mute_audio_and_show_muted_subtitle_when_tapping_mute_switch',
      (WidgetTester tester) async {
        // Arrange
        final api = await SettingsScreenTestingApi(tester)
            .givenOpenedScreen(initialLocale: const Locale('en'));

        // Act
        await api.whenTappingMuteSwitch();

        // Assert
        api
            .thenControllerMutedIs(true)
            .thenTextVisible('Sound effects and music are muted.');
      },
    );

    testWidgets(
      'should_switch_app_locale_to_spanish_live_when_tapping_spanish_chip',
      (WidgetTester tester) async {
        // Arrange
        final api = await SettingsScreenTestingApi(tester)
            .givenOpenedScreen(initialLocale: const Locale('en'));

        // Act
        await api.whenTappingLanguageChip(const Key('settings-lang-es'));

        // Assert
        api
            .thenControllerLocaleIs(const Locale('es'))
            .thenTextVisible('Ajustes')
            .thenTextVisible('Silenciar audio');
      },
    );

    testWidgets(
      'should_switch_app_locale_to_english_live_when_tapping_english_chip',
      (WidgetTester tester) async {
        // Arrange
        final api = await SettingsScreenTestingApi(tester)
            .givenOpenedScreen(initialLocale: const Locale('es'));

        // Act
        await api.whenTappingLanguageChip(const Key('settings-lang-en'));

        // Assert
        api
            .thenControllerLocaleIs(const Locale('en'))
            .thenTextVisible('Settings')
            .thenTextVisible('Mute audio');
      },
    );

    testWidgets('should_restore_system_locale_when_tapping_system_chip', (
      WidgetTester tester,
    ) async {
      // Arrange
      final api = await SettingsScreenTestingApi(tester)
          .givenOpenedScreen(initialLocale: const Locale('es'));

      // Act
      await api.whenTappingLanguageChip(const Key('settings-lang-system'));

      // Assert
      api.thenControllerLocaleIs(null);
    });
  });
}
