import 'package:hexa_application/hexa_application.dart';
import 'package:hexa_engine/hexa_engine.dart';

/// Stored progress for Home's records (UC-004 Flow C), as the store hands it
/// back. Kept apart from the values Home is expected to show.
class ProgressSummaryMother {
  static const lines = GameId('hexa-lines');
  static const sort = GameId('hexa-sort');

  static int storedLinesBest() => 300;

  static List<String> storedSortLevels() => const ['sort-001', 'sort-002'];

  static Progress linesBest() =>
      Progress(gameId: lines, data: {'bestScore': storedLinesBest()});

  static Progress sortCompleted() =>
      Progress(gameId: sort, data: {'completed': storedSortLevels()});

  /// Stored data the Lines model cannot read: the best is not an integer.
  static Progress linesCorrupted() =>
      Progress(gameId: lines, data: {'bestScore': 'not-a-score'});

  /// Stored data the Sort model cannot read: the levels are not a list.
  static Progress sortCorrupted() =>
      Progress(gameId: sort, data: {'completed': 'not-a-list'});
}
