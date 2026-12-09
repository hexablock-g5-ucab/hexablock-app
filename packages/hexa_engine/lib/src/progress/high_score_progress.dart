import '../scoring/score.dart';
import 'game_result.dart';
import 'progress_model.dart';

/// The progress of the endless modes: the best score ever reached. Recording
/// a game never lowers it; the outcome and the level do not matter.
class HighScoreProgress implements IProgressModel {
  static const String _bestScoreKey = 'bestScore';

  Score _best = const Score();

  /// The best score reached so far, as the player sees it.
  Score get best => _best;

  /// Raises the best when [result] scored strictly more.
  @override
  ProgressDelta record(GameResult result) {
    if (result.score.compareTo(_best) <= 0) {
      return ProgressDelta(changed: false);
    }
    _best = result.score;
    return ProgressDelta(changed: true, changes: _saved());
  }

  @override
  Map<String, Object> toJson() => _saved();

  /// Loads the saved best as it is. Throws a [FormatException], keeping the
  /// current best, when it is missing, not an integer or negative.
  @override
  void restore(Map<String, Object> data) {
    final value = data[_bestScoreKey];
    if (value is! int || value < 0) {
      throw FormatException(
        'The saved best score must be a non-negative integer',
        data,
      );
    }
    _best = Score(value);
  }

  Map<String, Object> _saved() => {_bestScoreKey: _best.value};
}
