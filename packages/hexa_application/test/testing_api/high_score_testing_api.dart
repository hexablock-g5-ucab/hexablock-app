import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/high_score_mother.dart';

final class HighScoreTestApi {
  HighScoreTestApi.given({
    int? linesBest,
    int? mergeBest,
    bool unavailable = false,
  }) : _store = _MemoryStore({
         if (linesBest != null) HighScoreMother.lines: Score(linesBest),
         if (mergeBest != null) HighScoreMother.merge: Score(mergeBest),
       }, unavailable);

  final _MemoryStore _store;
  late Result<Score, AppFailure> _result;

  Future<void> whenLoadingLines() async {
    _result = await LoadHighScoreUseCase(_store).execute(HighScoreMother.lines);
  }

  Future<void> whenSaving(GameResult game) async {
    _result = await SaveHighScoreUseCase(_store).execute(game);
  }

  void thenLoads(int points) {
    _expectScore(points);
    expect(_store.reads, [HighScoreMother.lines]);
    expect(_store.writes, isEmpty);
  }

  void thenKeepsLinesBest({required int candidate, required int best}) {
    _expectScore(best);
    expect(_store.reads, isEmpty);
    expect(_store.writes, [(HighScoreMother.lines, Score(candidate))]);
    expect(_store.records[HighScoreMother.lines], Score(best));
  }

  void thenMergeStillHas(int points) =>
      expect(_store.records[HighScoreMother.merge], Score(points));

  void thenRejectsWithoutContactingStore() {
    _expectFailure(FailureKind.invalidInput);
    expect(_store.reads, isEmpty);
    expect(_store.writes, isEmpty);
  }

  void thenReportsUnavailable() => _expectFailure(FailureKind.unavailable);

  void _expectScore(int points) {
    expect(
      _result,
      isA<Success<Score, AppFailure>>().having(
        (r) => r.value,
        'record',
        Score(points),
      ),
    );
  }

  void _expectFailure(FailureKind kind) {
    expect(
      _result,
      isA<Failure<Score, AppFailure>>().having(
        (r) => r.error.kind,
        'failure kind',
        kind,
      ),
    );
  }
}

final class _MemoryStore implements IHighScoreStore {
  _MemoryStore(this.records, this.unavailable);
  final Map<GameId, Score> records;
  final bool unavailable;
  final reads = <GameId>[];
  final writes = <(GameId, Score)>[];

  @override
  Future<Result<Score, AppFailure>> read(GameId gameId) async {
    reads.add(gameId);
    if (unavailable) return const Failure(AppFailure(FailureKind.unavailable));
    return Success(records[gameId] ?? const Score());
  }

  @override
  Future<Result<Score, AppFailure>> keepBest(
    GameId gameId,
    Score candidate,
  ) async {
    writes.add((gameId, candidate));
    if (unavailable) return const Failure(AppFailure(FailureKind.unavailable));
    final stored = records[gameId] ?? const Score();
    final best = candidate.compareTo(stored) > 0 ? candidate : stored;
    records[gameId] = best;
    return Success(best);
  }
}
