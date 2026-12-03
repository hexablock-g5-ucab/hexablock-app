/// Application port that generates unpredictable or configured seeds for new
/// game sessions.
abstract interface class ISeedProvider {
  int newSeed();
}
