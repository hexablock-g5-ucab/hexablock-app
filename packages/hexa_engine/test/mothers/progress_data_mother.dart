/// Saved high-score progress, as the persistence adapter hands it back.
/// Kept apart from the game results recorded during play.
class ProgressDataMother {
  static String bestScoreKey() => 'bestScore';

  static int savedBest() => 300;

  /// A saved best below the one reached in the current session.
  static int savedLowerBest() => 50;

  static Map<String, Object> savedBestOf300() => {bestScoreKey(): savedBest()};

  static Map<String, Object> savedBestOf50() => {
    bestScoreKey(): savedLowerBest(),
  };

  /// Invalid request input: saved data the progress cannot read, by label.
  static Map<String, Map<String, Object>> malformed() => {
    'missing': {},
    'text': {bestScoreKey(): '120'},
    'decimal': {bestScoreKey(): 120.5},
    'negative': {bestScoreKey(): -1},
  };
}
