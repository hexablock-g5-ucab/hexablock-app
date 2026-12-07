import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hexablock/composition/network_composition.dart';
import 'package:hexablock/composition/suite_composition.dart';
import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';
import 'package:hexa_infrastructure/hexa_infrastructure.dart';

import '../fakes/in_memory_secret_storage.dart';
import '../fakes/recording_transport.dart';

final class ScoreSubmissionTestingApi {
  static const _game = HexaLinesFactory.gameId;
  static const _accepted = {'gameId': 'hexa-lines'};
  final _queue = InMemoryScoreQueue();
  final _transport = RecordingTransport();
  late final _network = NetworkComposition(
    storage: InMemorySecretStorage(),
    transport: _transport,
  );
  late final _suite = SuiteComposition(
    network: _network,
    progress: InMemoryProgressRepository(),
    scores: _queue,
    audio: AudioManager(),
  );

  Future<ScoreSubmissionTestingApi> givenASignedInPlayer() async {
    await _network.sessionStore.save(const Session('test-token'));
    _transport.replyWithJson(201, _accepted);
    return this;
  }

  Future<ScoreSubmissionTestingApi> givenAnInvalidThenValidScore() async {
    await _network.sessionStore.save(const Session('test-token'));
    await _enqueue(2147483648);
    await _enqueue(700);
    _transport.replyWithJson(400, {});
    _transport.replyWithJson(201, _accepted);
    return this;
  }

  Future<ScoreSubmissionTestingApi> givenATemporaryFailure() async {
    await _network.sessionStore.save(const Session('test-token'));
    await _enqueue(700);
    _transport.replyWithJson(503, {});
    return this;
  }

  Future<ScoreSubmissionTestingApi> givenAScoreToRetry() async {
    await givenATemporaryFailure();
    await whenSyncingTheOutbox();
    _transport.replyWithJson(201, _accepted);
    return this;
  }

  Future<ScoreSubmissionTestingApi> givenASignedOutPendingScore() async {
    await _enqueue(700);
    return this;
  }

  Future<void> _enqueue(int points) async {
    await _queue.enqueue(
      ScoreEntry(
        gameId: _game,
        score: Score(points),
        moves: 4,
        elapsed: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> whenSyncingTheOutbox() => _suite.providers.syncPendingScores();

  Future<void> whenFinishingAMatch() async {
    final posted = Completer<void>();
    _transport.onRequest = () {
      _transport.onRequest = null;
      posted.complete();
    };
    final saved = await _suite.providers.createFacade<PlacePiece>().finish(
      GameResult(
        gameId: _game,
        outcome: GameOutcome.defeat,
        score: const Score(700),
        moves: 4,
        elapsed: const Duration(seconds: 1),
      ),
    );
    expect(saved, isA<Success<Object, AppFailure>>());
    await posted.future.timeout(const Duration(seconds: 2));
    // Wait for the in-flight acknowledgement using the same serialized queue.
    await _suite.providers.syncLeaderboardUseCase.execute(_game);
  }

  Future<void> thenBothScoresWereAttemptedAndTheQueueIsEmpty() async {
    expect(_transport.requests.map((request) => request.method), [
      'POST',
      'POST',
    ]);
    expect(
      _transport.requests.map(
        (request) => (request.data as Map<String, Object?>)['score'],
      ),
      [2147483648, 700],
    );
    expect(
      await _queue.pending(_game),
      isA<Success<List<QueuedScore>, AppFailure>>().having(
        (result) => result.value,
        'pending scores',
        isEmpty,
      ),
    );
  }

  Future<void> thenTheSameScoreWasRetriedAndTheQueueIsEmpty() async {
    expect(_transport.requests.map((request) => request.data), [
      _transport.requests.first.data,
      _transport.requests.first.data,
    ]);
    expect(
      await _queue.pending(_game),
      isA<Success<List<QueuedScore>, AppFailure>>().having(
        (result) => result.value,
        'pending scores',
        isEmpty,
      ),
    );
  }

  Future<void> thenTheScoreRemainsPending() async {
    expect(
      await _queue.pending(_game),
      isA<Success<List<QueuedScore>, AppFailure>>().having(
        (result) => result.value,
        'pending scores',
        hasLength(1),
      ),
    );
  }

  Future<void> thenTheScoreRemainsPendingWithoutARequest() async {
    expect(_transport.requests, isEmpty);
    await thenTheScoreRemainsPending();
  }

  Future<void> thenTheNewScoreWasSubmitted() async {
    final request = _transport.requests.single;
    expect(request.uri.path, endsWith('/hexa-lines/scores'));
    expect((request.data as Map<String, Object?>)['score'], 700);
    expect(
      await _queue.pending(_game),
      isA<Success<List<QueuedScore>, AppFailure>>().having(
        (result) => result.value,
        'pending scores',
        isEmpty,
      ),
    );
  }
}
