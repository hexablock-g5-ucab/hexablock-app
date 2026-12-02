/// Bodies the API answers with.
class ApiReplyMother {
  static Map<String, Object> accessToken() => {'accessToken': 'issued-token'};

  static Map<String, Object> mergedLinesProgress() => {
    'gameId': 'hexa-lines',
    'bestScore': 500,
    'data': <String, Object>{},
    'levels': <Object>[],
  };
}
