import 'package:test/test.dart';

import '../mothers/auth_request_mother.dart';
import '../mothers/session_mother.dart';

/// Scenarios for what a sign-in or registration request, or a session,
/// shows as text, for example in a log line.
class AuthRequestsTestApi {
  Object? _value;
  String _text = '';

  AuthRequestsTestApi givenASignInRequest() {
    _value = AuthRequestMother.signIn();
    return this;
  }

  AuthRequestsTestApi givenARegistrationRequest() {
    _value = AuthRequestMother.registration();
    return this;
  }

  AuthRequestsTestApi givenASignedInSession() {
    _value = SessionMother.signedIn();
    return this;
  }

  AuthRequestsTestApi whenItIsWrittenAsText() {
    _text = _value.toString();
    return this;
  }

  AuthRequestsTestApi thenThePasswordIsNotShown() {
    expect(_text, isNot(contains(AuthRequestMother.password())));
    return this;
  }

  AuthRequestsTestApi thenTheAccessTokenIsNotShown() {
    expect(_text, isNot(contains(SessionMother.accessToken())));
    return this;
  }
}
