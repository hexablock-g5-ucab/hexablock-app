import 'package:hexa_application/hexa_application.dart';

/// The leaderboard side of the API, written by hand for the composition
/// tests: it records every query and every submitted score, and answers
/// each query with the scripted result. No request leaves the test.
final class RecordingLeaderboardGateway implements ILeaderboardGateway {
  RecordingLeaderboardGateway(this._top);

  Result<Leaderboard, AppFailure> _top;

  final List<LeaderboardQuery> queries = [];

  final List<ScoreEntry> submitted = [];

  void answer(Result<Leaderboard, AppFailure> result) => _top = result;

  @override
  Future<Result<Leaderboard, AppFailure>> top(LeaderboardQuery q) async {
    queries.add(q);
    return _top;
  }

  @override
  Future<Result<Unit, AppFailure>> submit(ScoreEntry s) async {
    submitted.add(s);
    return const Success(Unit.value);
  }
}
