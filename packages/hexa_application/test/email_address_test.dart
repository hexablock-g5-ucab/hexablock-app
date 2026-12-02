import 'package:test/test.dart';

import 'mothers/email_address_mother.dart';
import 'testing_api/email_address_testing_api.dart';

void main() {
  group('UC-003 · FR-015 Email address of an account', () {
    // BR-003-7
    test('should_accept_the_address_as_typed_when_it_is_well_formed', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.valid(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsAcceptedAsTyped();
    });

    // BR-003-7, boundary
    test('should_accept_the_address_when_it_has_exactly_254_characters', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.longestAccepted(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsAcceptedAsTyped();
    });

    // BR-003-7, boundary
    test('should_reject_the_address_when_it_has_255_characters', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.tooLong(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });

    // BR-003-7
    test('should_reject_the_address_when_it_is_blank', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.blank(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });

    // BR-003-7
    test('should_reject_the_address_when_it_contains_whitespace', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.withWhitespace(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });

    // BR-003-7
    test('should_reject_the_address_when_it_has_no_at_sign', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.withoutAt(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });

    // BR-003-7
    test('should_reject_the_address_when_it_has_two_at_signs', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.withTwoAts(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });

    // BR-003-7
    test('should_reject_the_address_when_nothing_comes_before_the_at_sign', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.withoutLocalPart(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });

    // BR-003-7
    test('should_reject_the_address_when_nothing_comes_after_the_at_sign', () {
      // Arrange
      final email = EmailAddressTestApi().givenTheText(
        EmailAddressMother.withoutDomain(),
      );

      // Act
      email.whenAnEmailAddressIsCreated();

      // Assert
      email.thenItIsRejected();
    });
  });
}
