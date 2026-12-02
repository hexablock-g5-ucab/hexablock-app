import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/game_result_mother.dart';
import '../mothers/value_types_mother.dart';

/// Scenarios for identifiers, optional values and the result of a game.
class ValueTypesTestApi {
  Optional<LevelId>? _optional;
  Object? _first;
  Object? _second;
  GameResult? _result;
  ArgumentError? _rejection;

  ValueTypesTestApi whenALevelIsGiven() {
    _optional = Some(LevelId(ValueTypesMother.firstSortLevel()));
    return this;
  }

  ValueTypesTestApi whenNoLevelIsGiven() {
    _optional = const None();
    return this;
  }

  ValueTypesTestApi whenTwoGameIdsWithTheSameValueAreCompared() => _compare(
    GameId(ValueTypesMother.linesGame()),
    GameId(ValueTypesMother.linesGame()),
  );

  ValueTypesTestApi whenTwoDifferentGameIdsAreCompared() => _compare(
    GameId(ValueTypesMother.linesGame()),
    GameId(ValueTypesMother.sortGame()),
  );

  ValueTypesTestApi whenTwoLevelIdsWithTheSameValueAreCompared() => _compare(
    LevelId(ValueTypesMother.firstSortLevel()),
    LevelId(ValueTypesMother.firstSortLevel()),
  );

  ValueTypesTestApi whenTwoDifferentLevelIdsAreCompared() => _compare(
    LevelId(ValueTypesMother.firstSortLevel()),
    LevelId(ValueTypesMother.secondSortLevel()),
  );

  /// A game id and a level id share a value but are different identifiers.
  ValueTypesTestApi whenAGameIdIsComparedWithALevelIdOfTheSameValue() =>
      _compare(
        GameId(ValueTypesMother.linesGame()),
        LevelId(ValueTypesMother.linesGame()),
      );

  ValueTypesTestApi whenTwoSomesWithTheSameLevelAreCompared() => _compare(
    Some(LevelId(ValueTypesMother.firstSortLevel())),
    Some(LevelId(ValueTypesMother.firstSortLevel())),
  );

  ValueTypesTestApi whenTwoSomesWithDifferentLevelsAreCompared() => _compare(
    Some(LevelId(ValueTypesMother.firstSortLevel())),
    Some(LevelId(ValueTypesMother.secondSortLevel())),
  );

  ValueTypesTestApi whenAResultWithoutALevelIsCreated() =>
      _createResult(GameResultMother.someMoves(), GameResultMother.someTime());

  ValueTypesTestApi whenAResultWithNoMovesAndNoTimeIsCreated() =>
      _createResult(GameResultMother.noMoves(), GameResultMother.noTime());

  ValueTypesTestApi whenAResultWithNegativeMovesIsCreated() => _createResult(
    GameResultMother.negativeMoves(),
    GameResultMother.someTime(),
  );

  ValueTypesTestApi whenAResultWithNegativeTimeIsCreated() => _createResult(
    GameResultMother.someMoves(),
    GameResultMother.negativeTime(),
  );

  ValueTypesTestApi thenTheLevelIsPresent() {
    expect(_optional?.isPresent, isTrue);
    expect(
      (_optional! as Some<LevelId>).value,
      LevelId(ValueTypesMother.firstSortLevel()),
    );
    return this;
  }

  ValueTypesTestApi thenNoLevelIsPresent() {
    expect(_optional?.isPresent, isFalse);
    return this;
  }

  ValueTypesTestApi thenTheyAreEqualWithTheSameHash() {
    expect(_first, _second);
    expect(_first.hashCode, _second.hashCode);
    return this;
  }

  /// Neither value equals the other, whichever is asked.
  ValueTypesTestApi thenTheyAreDifferent() {
    expect(_first == _second, isFalse);
    expect(_second == _first, isFalse);
    return this;
  }

  /// The result keeps what it was given and has no level.
  ValueTypesTestApi thenTheResultHasNoLevel() {
    final result = _result!;
    expect(result.gameId, GameResultMother.linesGameId());
    expect(result.score, GameResultMother.linesScoreTotal());
    expect(result.outcome, GameResultMother.defeat());
    expect(result.moves, GameResultMother.someMoves());
    expect(result.elapsed, GameResultMother.someTime());
    expect(result.levelId.isPresent, isFalse);
    return this;
  }

  ValueTypesTestApi thenTheResultIsAccepted() {
    expect(_rejection, isNull);
    expect(_result, isNotNull);
    return this;
  }

  ValueTypesTestApi thenTheResultIsRejected() {
    expect(_rejection, isA<ArgumentError>());
    expect(_result, isNull);
    return this;
  }

  ValueTypesTestApi _compare(Object first, Object second) {
    _first = first;
    _second = second;
    return this;
  }

  ValueTypesTestApi _createResult(int moves, Duration elapsed) {
    try {
      _result = GameResult(
        gameId: GameResultMother.linesGameId(),
        score: GameResultMother.linesScoreTotal(),
        outcome: GameResultMother.defeat(),
        moves: moves,
        elapsed: elapsed,
      );
    } on ArgumentError catch (error) {
      _rejection = error;
    }
    return this;
  }
}
