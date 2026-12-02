import 'package:hexa_application/hexa_application.dart';
import 'package:test/test.dart';

/// Scenarios for turning what the player typed into an email address.
class EmailAddressTestApi {
  String _text = '';
  EmailAddress? _created;
  ArgumentError? _rejection;

  EmailAddressTestApi givenTheText(String text) {
    _text = text;
    return this;
  }

  /// Keeps an [ArgumentError] for the `then*` methods; any other error
  /// (such as the `UnimplementedError` of a stub) fails the test.
  EmailAddressTestApi whenAnEmailAddressIsCreated() {
    try {
      _created = EmailAddress(_text);
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }

  EmailAddressTestApi thenItIsAcceptedAsTyped() {
    expect(_rejection, isNull);
    expect(_created?.value, _text);
    return this;
  }

  EmailAddressTestApi thenItIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_created, isNull);
    return this;
  }
}
