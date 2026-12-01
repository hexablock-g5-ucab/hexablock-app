/// A game total. It is a value object: adding points returns a new score.
class Score implements Comparable<Score> {
  const Score([this.value = 0]);

  final int value;

  Score add(int points) => Score(value + points);

  @override
  int compareTo(Score other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) => other is Score && value == other.value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Score($value)';
}
