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

  /// No description provided for @auth_confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get auth_confirmPasswordLabel;

  /// No description provided for @auth_displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Player name'**
  String get auth_displayNameLabel;

  /// No description provided for @auth_emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_emailLabel;

  /// No description provided for @auth_errorCheckDetails.
  ///
  /// In en, this message translates to:
  /// **'The server did not accept these details. Check them and try again.'**
  String get auth_errorCheckDetails;

  /// No description provided for @auth_errorDisplayNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a player name.'**
  String get auth_errorDisplayNameRequired;

  /// No description provided for @auth_errorDisplayNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use 50 characters or fewer.'**
  String get auth_errorDisplayNameTooLong;

  /// No description provided for @auth_errorEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account. Sign in instead.'**
  String get auth_errorEmailAlreadyRegistered;

  /// No description provided for @auth_errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get auth_errorInvalidEmail;

  /// No description provided for @auth_errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection and try again.'**
  String get auth_errorNoConnection;

  /// No description provided for @auth_errorNotSupported.
  ///
  /// In en, this message translates to:
  /// **'This server does not offer accounts.'**
  String get auth_errorNotSupported;

  /// No description provided for @auth_errorPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get auth_errorPasswordRequired;

  /// No description provided for @auth_errorPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'The password is too long. Use fewer characters, accents or emoji.'**
  String get auth_errorPasswordTooLong;

  /// No description provided for @auth_errorPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get auth_errorPasswordTooShort;

  /// No description provided for @auth_errorPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get auth_errorPasswordsDoNotMatch;

  /// No description provided for @auth_errorSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out. Try again.'**
  String get auth_errorSignOutFailed;

  /// No description provided for @auth_errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get auth_errorUnexpected;

  /// No description provided for @auth_errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get auth_errorWrongCredentials;

  /// No description provided for @auth_loginAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get auth_loginAction;

  /// No description provided for @auth_noAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'No account yet?'**
  String get auth_noAccountPrompt;

  /// No description provided for @auth_noticeAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Account created. Sign in to continue.'**
  String get auth_noticeAccountCreated;

  /// No description provided for @auth_noticeSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again; your progress is safe on this device.'**
  String get auth_noticeSessionExpired;

  /// No description provided for @auth_passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_passwordLabel;

  /// No description provided for @auth_registerAction.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get auth_registerAction;

  /// No description provided for @auth_registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get auth_registerTitle;

  /// No description provided for @auth_signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your best scores on every device.'**
  String get auth_signInSubtitle;

  /// No description provided for @auth_signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get auth_signInTitle;

  /// No description provided for @auth_signOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get auth_signOutAction;

  /// No description provided for @auth_signedInStatus.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get auth_signedInStatus;

  /// No description provided for @common_appTitle.
  ///
  /// In en, this message translates to:
  /// **'HexaBlock Suite'**
  String get common_appTitle;

  /// Formatted best score label shown on endless game cards.
  ///
  /// In en, this message translates to:
  /// **'Best: {score}'**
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

  /// No description provided for @common_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue playing'**
  String get common_continue;

  /// No description provided for @common_defeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get common_defeatTitle;

  /// No description provided for @common_languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get common_languageEnglish;

  /// No description provided for @common_languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get common_languageLabel;

  /// No description provided for @common_languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get common_languageSpanish;

  /// No description provided for @common_languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get common_languageSystem;

  /// No description provided for @common_leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No scores yet. Finish a game to be the first.'**
  String get common_leaderboardEmpty;

  /// No description provided for @common_leaderboardErrorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the leaderboard. Check your connection.'**
  String get common_leaderboardErrorNoConnection;

  /// No description provided for @common_leaderboardErrorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The leaderboard couldn\'t be loaded.'**
  String get common_leaderboardErrorUnexpected;

  /// Level picker chip on the leaderboard, by the level's position.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String common_leaderboardLevelLabel(int number);

  /// Screen reader description of one leaderboard row.
  ///
  /// In en, this message translates to:
  /// **'Rank {rank}, {name}, {score} points'**
  String common_leaderboardRowSemantics(int rank, String name, int score);

  /// No description provided for @common_leaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get common_leaderboardTitle;

  /// Completed levels summary shown on level-based game cards.
  ///
  /// In en, this message translates to:
  /// **'{count} completed'**
  String common_levelsProgress(int count);

  /// No description provided for @common_nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get common_nextLevel;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the match. Try again.'**
  String get common_saveFailed;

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

  /// No description provided for @common_soundLabel.
  ///
  /// In en, this message translates to:
  /// **'Mute audio'**
  String get common_soundLabel;

  /// No description provided for @common_soundMuted.
  ///
  /// In en, this message translates to:
  /// **'Sound effects and music are muted.'**
  String get common_soundMuted;

  /// No description provided for @common_soundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound effects and music are active.'**
  String get common_soundOn;

  /// No description provided for @common_undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get common_undo;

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

  /// No description provided for @merge_bestTile.
  ///
  /// In en, this message translates to:
  /// **'Best tile: {value}'**
  String merge_bestTile(int value);

  /// No description provided for @merge_cell.
  ///
  /// In en, this message translates to:
  /// **'Cell {q}, {r}'**
  String merge_cell(int q, int r);

  /// No description provided for @merge_dirEast.
  ///
  /// In en, this message translates to:
  /// **'Slide east'**
  String get merge_dirEast;

  /// No description provided for @merge_dirNorthEast.
  ///
  /// In en, this message translates to:
  /// **'Slide north-east'**
  String get merge_dirNorthEast;

  /// No description provided for @merge_dirNorthWest.
  ///
  /// In en, this message translates to:
  /// **'Slide north-west'**
  String get merge_dirNorthWest;

  /// No description provided for @merge_dirSouthEast.
  ///
  /// In en, this message translates to:
  /// **'Slide south-east'**
  String get merge_dirSouthEast;

  /// No description provided for @merge_dirSouthWest.
  ///
  /// In en, this message translates to:
  /// **'Slide south-west'**
  String get merge_dirSouthWest;

  /// No description provided for @merge_dirWest.
  ///
  /// In en, this message translates to:
  /// **'Slide west'**
  String get merge_dirWest;

  /// No description provided for @merge_invalidSlide.
  ///
  /// In en, this message translates to:
  /// **'No tiles can move in that direction.'**
  String get merge_invalidSlide;

  /// No description provided for @merge_mergedPoints.
  ///
  /// In en, this message translates to:
  /// **'+{points} pts'**
  String merge_mergedPoints(int points);

  /// No description provided for @merge_swipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe in 6 directions or tap an arrow to merge tiles.'**
  String get merge_swipeHint;

  /// No description provided for @merge_targetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target: {value}'**
  String merge_targetLabel(int value);

  /// No description provided for @merge_targetReached.
  ///
  /// In en, this message translates to:
  /// **'Target {value} reached!'**
  String merge_targetReached(int value);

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

  /// No description provided for @sort_cell.
  ///
  /// In en, this message translates to:
  /// **'Cell {q}, {r}'**
  String sort_cell(int q, int r);

  /// No description provided for @sort_chooseStackFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a stack first.'**
  String get sort_chooseStackFirst;

  /// No description provided for @sort_colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get sort_colorBlue;

  /// No description provided for @sort_colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get sort_colorGreen;

  /// No description provided for @sort_colorProgress.
  ///
  /// In en, this message translates to:
  /// **'{color}: {current}/{target}'**
  String sort_colorProgress(String color, int current, int target);

  /// No description provided for @sort_colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get sort_colorPurple;

  /// No description provided for @sort_colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get sort_colorRed;

  /// No description provided for @sort_colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get sort_colorYellow;

  /// No description provided for @sort_invalidPlacement.
  ///
  /// In en, this message translates to:
  /// **'That cell is already occupied. Choose an empty cell.'**
  String get sort_invalidPlacement;

  /// No description provided for @sort_levelCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sort_levelCompleted;

  /// Label identifying a Hexa Sort level by its order number.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String sort_levelLabel(int number);

  /// No description provided for @sort_levelLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get sort_levelLocked;

  /// No description provided for @sort_levelsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load levels.'**
  String get sort_levelsLoadError;

  /// No description provided for @sort_levelsProgress.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} completed'**
  String sort_levelsProgress(int completed, int total);

  /// No description provided for @sort_levelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hexa Sort Levels'**
  String get sort_levelsTitle;

  /// No description provided for @sort_nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get sort_nextLevel;

  /// No description provided for @sort_placeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a stack, then tap an empty cell.'**
  String get sort_placeHint;

  /// No description provided for @sort_scoreGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal: {current}/{target} pts'**
  String sort_scoreGoal(int current, int target);

  /// No description provided for @sort_stacksCleared.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 stack cleared} other{{count} stacks cleared}}'**
  String sort_stacksCleared(int count);

  /// No description provided for @sort_title.
  ///
  /// In en, this message translates to:
  /// **'Hexa Sort'**
  String get sort_title;

  /// No description provided for @sort_trayStack.
  ///
  /// In en, this message translates to:
  /// **'Stack {number} ({count} chips)'**
  String sort_trayStack(int number, int count);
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
