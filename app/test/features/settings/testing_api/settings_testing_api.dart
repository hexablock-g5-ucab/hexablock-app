import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/features/settings/settings_controller.dart';
import 'package:hexablock/features/settings/settings_screen.dart';
import 'package:hexablock/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// Testing API for [SettingsController].
final class SettingsControllerTestingApi {
  late SettingsController _controller;
  int listenerCalls = 0;
  final List<bool> mutedCallbacks = <bool>[];
  Object? _lastError;

  SettingsControllerTestingApi givenController({
    Locale? initialLocale,
    bool initialMuted = false,
  }) {
    listenerCalls = 0;
    mutedCallbacks.clear();
    _lastError = null;
    _controller = SettingsController(
      initialLocale: initialLocale,
      initialMuted: initialMuted,
      onMutedChanged: mutedCallbacks.add,
    )..addListener(() => listenerCalls++);
    return this;
  }

  SettingsControllerTestingApi whenSettingLocale(Locale? next) {
    _lastError = null;
    try {
      _controller.setLocale(next);
    } catch (error) {
      _lastError = error;
    }
    return this;
  }

  SettingsControllerTestingApi whenSettingMuted(bool muted) {
    _controller.setMuted(muted);
    return this;
  }

  SettingsControllerTestingApi whenTogglingMuted() {
    _controller.toggleMuted();
    return this;
  }

  SettingsControllerTestingApi thenLocaleIs(Locale? expected) {
    expect(_controller.locale, expected);
    return this;
  }

  SettingsControllerTestingApi thenIsMutedIs(bool expected) {
    expect(_controller.isMuted, expected);
    return this;
  }

  SettingsControllerTestingApi thenListenerCallCountIs(int expected) {
    expect(listenerCalls, expected);
    return this;
  }

  SettingsControllerTestingApi thenMutedCallbacksEqual(List<bool> expected) {
    expect(mutedCallbacks, orderedEquals(expected));
    return this;
  }

  SettingsControllerTestingApi thenArgumentErrorWasThrown() {
    expect(_lastError, isA<ArgumentError>());
    return this;
  }
}

/// Testing API driving [SettingsScreen] inside a reactive localized [MaterialApp].
final class SettingsScreenTestingApi {
  SettingsScreenTestingApi(this.tester);

  final WidgetTester tester;
  late SettingsController _controller;
  final List<bool> mutedCallbacks = <bool>[];

  Future<SettingsScreenTestingApi> givenOpenedScreen({
    Locale? initialLocale = const Locale('en'),
    bool initialMuted = false,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    mutedCallbacks.clear();
    _controller = SettingsController(
      initialLocale: initialLocale,
      initialMuted: initialMuted,
      onMutedChanged: mutedCallbacks.add,
    );

    await tester.pumpWidget(
      ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => MaterialApp(
          locale: _controller.locale,
          supportedLocales: appSupportedLocales,
          localizationsDelegates: appLocalizationsDelegates,
          home: SettingsScreen(controller: _controller),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return this;
  }

  Future<SettingsScreenTestingApi> whenTappingMuteSwitch() async {
    await tester.tap(find.byKey(const Key('settings-mute-switch')));
    await tester.pumpAndSettle();
    return this;
  }

  Future<SettingsScreenTestingApi> whenTappingLanguageChip(Key key) async {
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();
    return this;
  }

  SettingsScreenTestingApi thenControlsVisible() {
    expect(find.byKey(const Key('settings-mute-switch')), findsOneWidget);
    expect(find.byKey(const Key('settings-lang-system')), findsOneWidget);
    expect(find.byKey(const Key('settings-lang-es')), findsOneWidget);
    expect(find.byKey(const Key('settings-lang-en')), findsOneWidget);
    return this;
  }

  SettingsScreenTestingApi thenTextVisible(String expected) {
    expect(find.text(expected), findsOneWidget);
    return this;
  }

  SettingsScreenTestingApi thenControllerMutedIs(bool expected) {
    expect(_controller.isMuted, expected);
    expect(mutedCallbacks, orderedEquals(<bool>[expected]));
    return this;
  }

  SettingsScreenTestingApi thenControllerLocaleIs(Locale? expected) {
    expect(_controller.locale, expected);
    return this;
  }
}
