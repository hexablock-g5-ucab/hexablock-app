import 'dart:convert';

import 'package:hexa_application/hexa_application.dart';

import 'auth_ui_models.dart';

/// The account input rules of `hexablock-api` (`auth.dto.ts`), checked
/// before anything is sent (UC-003, FR-015). The server stays the authority:
/// whatever it still rejects comes back as `invalidInput`.
abstract final class AuthInputRules {
  /// bcrypt reads at most 72 bytes, so the API rejects longer passwords.
  static const int passwordMaxBytes = 72;

  /// `MinLength(8)` on the register password.
  static const int newPasswordMinLength = 8;

  /// `MaxLength(50)` on the trimmed display name.
  static const int displayNameMaxLength = 50;

  /// The address the player typed, without surrounding spaces, or `null`
  /// when it breaks BR-003-7.
  static EmailAddress? email(String typed) {
    try {
      return EmailAddress(typed.trim());
    } on ArgumentError {
      return null;
    }
  }

  /// Sign-in: `IsNotEmpty` and at most 72 bytes. Never trimmed.
  static AuthFieldError? signInPassword(String password) {
    if (password.isEmpty) return AuthFieldError.passwordRequired;
    if (_bytes(password) > passwordMaxBytes) {
      return AuthFieldError.passwordTooLong;
    }
    return null;
  }

  /// Register: at least 8 characters and at most 72 bytes. Never trimmed.
  static AuthFieldError? newPassword(String password) {
    if (password.isEmpty) return AuthFieldError.passwordRequired;
    if (apiLength(password) < newPasswordMinLength) {
      return AuthFieldError.passwordTooShort;
    }
    if (_bytes(password) > passwordMaxBytes) {
      return AuthFieldError.passwordTooLong;
    }
    return null;
  }

  static AuthFieldError? confirmation(String password, String repeated) =>
      password == repeated ? null : AuthFieldError.passwordsDoNotMatch;

  /// Trimmed, not blank, at most 50 characters.
  static AuthFieldError? displayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return AuthFieldError.displayNameRequired;
    if (apiLength(trimmed) > displayNameMaxLength) {
      return AuthFieldError.displayNameTooLong;
    }
    return null;
  }

  /// The length `class-validator` measures (validator.js `isLength`): UTF-16
  /// units, with a surrogate pair or a character followed by a presentation
  /// selector counted once.
  static int apiLength(String value) =>
      value.length -
      _presentationSequence.allMatches(value).length -
      _surrogatePair.allMatches(value).length;

  static final RegExp _presentationSequence = RegExp(
    r'[^\uFE0F\uFE0E][\uFE0F\uFE0E]',
  );

  static final RegExp _surrogatePair = RegExp(
    r'[\uD800-\uDBFF][\uDC00-\uDFFF]',
  );

  static int _bytes(String value) => utf8.encode(value).length;
}
