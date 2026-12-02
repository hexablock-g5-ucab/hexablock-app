import 'package:hexa_engine/hexa_engine.dart';
import 'package:test/test.dart';

import '../mothers/slide_merge_mother.dart';

/// Fluent Testing API for [SlideMergeResolver] scenarios.
final class SlideMergeTestApi {
  late HexBoard<NumberTile> _initialBoard;
  late Map<HexCoord, NumberTile> _initialSnapshot;
  late SlideResult<NumberTile> _result;

  SlideMergeTestApi givenAnEmptyBoard() =>
      _givenBoard(SlideMergeMother.emptyBoard());

  SlideMergeTestApi givenASingleCenterTile() =>
      _givenBoard(SlideMergeMother.singleCenterTile());

  SlideMergeTestApi givenAPairOfEqualTiles() =>
      _givenBoard(SlideMergeMother.pairOfTwosOnCenterRow());

  SlideMergeTestApi givenARowOfTwoTwoFour() =>
      _givenBoard(SlideMergeMother.rowOfTwoTwoFour());

  SlideMergeTestApi givenARowOfFourTwoTwo() =>
      _givenBoard(SlideMergeMother.rowOfFourTwoTwo());

  SlideMergeTestApi givenARowOfFourFourEight() =>
      _givenBoard(SlideMergeMother.rowOfFourFourEight());

  SlideMergeTestApi givenARowOfThreeEqualTiles() =>
      _givenBoard(SlideMergeMother.rowOfThreeTwos());

  SlideMergeTestApi givenARowOfFourEqualTiles() =>
      _givenBoard(SlideMergeMother.rowOfFourTwos());

  SlideMergeTestApi givenTwoParallelMergeablePairs() =>
      _givenBoard(SlideMergeMother.twoParallelRowsWithDifferentMerges());

  SlideMergeTestApi givenNonMergeableTilesWithAGap() =>
      _givenBoard(SlideMergeMother.nonMergeableWithGap());

  SlideMergeTestApi givenNonMergeableTilesAtTheEastEdge() =>
      _givenBoard(SlideMergeMother.nonMergeableAtEastEdge());

  SlideMergeTestApi whenSliding(HexDirection direction) {
    const resolver = SlideMergeResolver<NumberTile>(
      valueOf: SlideMergeMother.tileValue,
    );
    _result = resolver.slide(_initialBoard, direction);
    return this;
  }

  SlideMergeTestApi whenSlidingWithoutValueExtractor(HexDirection direction) {
    const resolver = SlideMergeResolver<NumberTile>();
    _result = resolver.slide(_initialBoard, direction);
    return this;
  }

  SlideMergeTestApi thenTheSlideChangedTheBoard() {
    expect(_result.changed, isTrue);
    expect(_result.board, isNot(_initialBoard));
    expect(_initialBoard.cells, _initialSnapshot);
    return this;
  }

  SlideMergeTestApi thenTheBoardIsUnchanged() {
    expect(_result.changed, isFalse);
    expect(_result.board, _initialBoard);
    expect(_result.board.cells, _initialSnapshot);
    expect(_initialBoard.cells, _initialSnapshot);
    return this;
  }

  SlideMergeTestApi thenTheSingleTileLandedOnTheEdge(HexDirection direction) {
    expect(_result.board.cells, {
      SlideMergeMother.edgeCoordFor(direction): const NumberTile(2),
    });
    return this;
  }

  SlideMergeTestApi thenTheBoardHasTileValues(Map<(int, int), int> expected) {
    final expectedCells = <HexCoord, NumberTile>{
      for (final entry in expected.entries)
        HexCoord(entry.key.$1, entry.key.$2): NumberTile(entry.value),
    };
    expect(_result.board.cells, expectedCells);
    return this;
  }

  SlideMergeTestApi thenTheMergeCountIs(int expected) {
    expect(_result.mergeCount, expected);
    return this;
  }

  SlideMergeTestApi thenTheMergedValueIs(int expected) {
    expect(_result.mergedValue, expected);
    return this;
  }

  SlideMergeTestApi _givenBoard(HexBoard<NumberTile> board) {
    _initialBoard = board;
    _initialSnapshot = Map<HexCoord, NumberTile>.of(board.cells);
    return this;
  }
}
