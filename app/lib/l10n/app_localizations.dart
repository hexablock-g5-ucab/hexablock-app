// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @auth_loginAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get auth_loginAction;

  /// No description provided for @auth_registerAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get auth_registerAction;

  /// No description provided for @common_appTitle.
  ///
  /// In en, this message translates to:
  /// **'HexaBlock Suite'**
  String get common_appTitle;

  /// No description provided for @common_bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best score: {score}'**
  String common_bestScore(int score);

  /// No description provided for @common_chooseGame.
  ///
  /// In en, this message translates to:
  /// **'Choose a game'**
  String get common_chooseGame;

  /// No description provided for @common_comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get common_comingSoon;

  /// No description provided for @common_defeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get common_defeatTitle;

  /// No description provided for @common_languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get common_languageLabel;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// Formatted score label shown in game and result screens.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}'**
  String common_score(int score);

  /// No description provided for @common_settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get common_settingsTitle;

  /// No description provided for @common_victoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Victory!'**
  String get common_victoryTitle;

  /// No description provided for @lines_cell.
  ///
  /// In en, this message translates to:
  /// **'Cell {q}, {r}'**
  String lines_cell(int q, int r);

  /// No description provided for @lines_choosePieceFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a piece first.'**
  String get lines_choosePieceFirst;

  /// No description provided for @lines_cleared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 line cleared} other{{count} lines cleared}}'**
  String lines_cleared(int count);

  /// No description provided for @lines_guideGoal.
  ///
  /// In en, this message translates to:
  /// **'Complete lines in three directions'**
  String get lines_guideGoal;

  /// No description provided for @lines_guideInstructions.
  ///
  /// In en, this message translates to:
  /// **'Rotate a piece from the tray and place it in an empty space. Fill a line from edge to edge to clear its tiles.'**
  String get lines_guideInstructions;

  /// No description provided for @lines_guideTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get lines_guideTitle;

  /// No description provided for @lines_guideUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Gameplay coming soon.'**
  String get lines_guideUnavailable;

  /// No description provided for @lines_invalidPlacement.
  ///
  /// In en, this message translates to:
  /// **'The piece does not fit here. Try another cell or rotate it.'**
  String get lines_invalidPlacement;

  /// No description provided for @lines_placeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a piece, then tap a cell.'**
  String get lines_placeHint;

  /// No description provided for @lines_play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get lines_play;

  /// No description provided for @lines_recordUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not access the local record.'**
  String get lines_recordUnavailable;

  /// No description provided for @lines_retryRecord.
  ///
  /// In en, this message translates to:
  /// **'Retry record'**
  String get lines_retryRecord;

  /// No description provided for @lines_rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate 60°'**
  String get lines_rotate;

  /// No description provided for @lines_streak.
  ///
  /// In en, this message translates to:
  /// **'Streak: {count}'**
  String lines_streak(int count);

  /// No description provided for @lines_title.
  ///
  /// In en, this message translates to:
  /// **'Hexa Lines'**
  String get lines_title;

  /// No description provided for @lines_trayPiece.
  ///
  /// In en, this message translates to:
  /// **'Piece {number}'**
  String lines_trayPiece(int number);

  /// No description provided for @merge_title.
  ///
  /// In en, this message translates to:
  /// **'Hexa Merge'**
  String get merge_title;

  /// No description provided for @merge_undoAction.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get merge_undoAction;

  /// Label identifying a Hexa Sort level by its order number.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String sort_levelLabel(int number);

  /// No description provided for @sort_nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get sort_nextLevel;

  /// No description provided for @sort_title.
  ///
  /// In en, this message translates to:
  /// **'Hexa Sort'**
  String get sort_title;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
