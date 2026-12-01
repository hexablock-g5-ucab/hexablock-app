import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Locales supported by HexaBlock Suite, with English (`en`) first as fallback.
const List<Locale> appSupportedLocales = AppLocalizations.supportedLocales;

/// Localization delegates combining generated app strings with `material_ui`'s
/// Material, Cupertino, and Widgets delegates.
///
/// Always pass [appLocalizationsDelegates] to `MaterialApp.localizationsDelegates`
/// instead of [AppLocalizations.localizationsDelegates], because `material_ui`
/// defines its own `MaterialLocalizations` distinct from `flutter_localizations`.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

/// Convenience accessor for localized UI strings from a [BuildContext].
extension AppL10nX on BuildContext {
  /// Returns the nearest [AppLocalizations] instance in the widget tree.
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
