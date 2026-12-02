/// Texts offered as an email address, valid and invalid (BR-003-7).
class EmailAddressMother {
  static String valid() => 'player@example.com';

  /// Exactly 254 characters: the longest address accepted.
  static String longestAccepted() => '${'a' * 64}@${'b' * 185}.com';

  /// 255 characters: one more than the longest accepted.
  static String tooLong() => '${'a' * 64}@${'b' * 186}.com';

  static String blank() => '   ';

  static String withWhitespace() => 'player one@example.com';

  static String withoutAt() => 'player.example.com';

  static String withTwoAts() => 'player@home@example.com';

  static String withoutLocalPart() => '@example.com';

  static String withoutDomain() => 'player@';
}
