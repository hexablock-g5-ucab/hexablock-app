import 'package:material_ui/material_ui.dart';

/// Observable settings state for audio mute (`FR-013`) and active locale
/// (`FR-014`). Designed so the composition root can forward mute updates to
/// `AppProviders.setMuted` without coupling presentation to infrastructure.
final class SettingsController extends ChangeNotifier {
  SettingsController({
    Locale? initialLocale,
    bool initialMuted = false,
    this._onMutedChanged,
  }) : _isMuted = initialMuted {
    _validateLocale(initialLocale);
    _locale = initialLocale;
  }

  static const Set<String> supportedLanguageCodes = <String>{'en', 'es'};

  final void Function(bool muted)? _onMutedChanged;
  Locale? _locale;
  bool _isMuted;

  /// Explicit locale override (`en` or `es`), or `null` for system default.
  Locale? get locale => _locale;

  bool get isMuted => _isMuted;

  void setLocale(Locale? next) {
    _validateLocale(next);
    if (_locale == next) return;
    _locale = next;
    notifyListeners();
  }

  void setMuted(bool muted) {
    if (_isMuted == muted) return;
    _isMuted = muted;
    _onMutedChanged?.call(muted);
    notifyListeners();
  }

  void toggleMuted() => setMuted(!_isMuted);

  static void _validateLocale(Locale? locale) {
    if (locale != null &&
        !supportedLanguageCodes.contains(locale.languageCode)) {
      throw ArgumentError.value(locale, 'locale', 'must be en or es');
    }
  }
}
