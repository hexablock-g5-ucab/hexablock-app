import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// What the player types on the sign-in and registration screens, and what
/// the use cases answer (UC-003, FR-015).
final class AuthInputMother {
  const AuthInputMother._();

  // Email addresses

  static String email() => 'player@example.com';

  static String emailWithSurroundingSpaces() => '  player@example.com  ';

  /// Invalid request input: no `@` (BR-003-7).
  static String invalidEmail() => 'player.example.com';

  // Passwords

  static String password() => 'correct-horse-9';

  static String emptyPassword() => '';

  /// Seven characters, one under the API minimum for a new account.
  static String sevenCharacterPassword() => 'abcdefg';

  /// Eight characters, the API minimum for a new account.
  static String eightCharacterPassword() => 'abcdefgh';

  /// 36 characters of two bytes each: exactly the 72-byte bcrypt limit.
  static String seventyTwoBytePassword() => 'ñ' * 36;

  /// One byte over the 72-byte bcrypt limit.
  static String seventyThreeBytePassword() => '${'ñ' * 36}a';

  static String otherPassword() => 'battery-staple-7';

  // Display names

  static String displayName() => 'Daniel';

  static String blankDisplayName() => '   ';

  /// 49 letters and one emoji: 50 characters for the API, 51 UTF-16 units.
  static String fiftyCharacterDisplayNameWithEmoji() => '${'a' * 49}😀';

  static String fiftyOneCharacterDisplayName() => 'a' * 51;

  // Games and answers

  static List<GameId> twoGames() => const [
    GameId('hexa-lines'),
    GameId('hexa-merge'),
  ];

  static Result<Session, AppFailure> signedIn() =>
      const Success(Session('issued-token'));

  static Result<Unit, AppFailure> registered() => const Success(Unit.value);

  static Result<Progress, AppFailure> synced() => Success(
    Progress(gameId: const GameId('hexa-lines'), data: {'bestScore': 500}),
  );

  static Result<bool, AppFailure> sessionStored() => const Success(true);

  static Result<bool, AppFailure> noSessionStored() => const Success(false);

  static Result<Unit, AppFailure> signedOut() => const Success(Unit.value);

  static Result<O, AppFailure> failure<O>(FailureKind kind) =>
      Failure(AppFailure(kind));
}
