/// How long a request waits before the app gives up on the server (D3).
class TimeoutMother {
  static Duration connect() => const Duration(seconds: 10);

  static Duration send() => const Duration(seconds: 10);

  static Duration receive() => const Duration(seconds: 15);
}
