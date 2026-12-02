/// HTTP statuses grouped by the failure kind they must map to (BR-003-5).
class HttpStatusMother {
  /// Includes 418 as an "other 4xx not listed".
  static List<int> invalidInput() => [400, 413, 415, 422, 418];

  static List<int> unauthorized() => [401, 403];

  static List<int> conflict() => [409];

  static List<int> unsupported() => [404, 405, 501];

  /// Includes the first and last 5xx and two redirects.
  static List<int> unavailable() => [
    408,
    429,
    500,
    502,
    503,
    504,
    599,
    301,
    302,
  ];

  static int ok() => 200;

  static int badRequest() => 400;

  static int unauthorizedStatus() => 401;

  static int conflictStatus() => 409;

  static int serviceUnavailable() => 503;

  static int notImplemented() => 501;

  static int internalServerError() => 500;
}
