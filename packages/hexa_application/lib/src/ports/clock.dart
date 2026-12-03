/// Application port for measuring elapsed gameplay time without reading the
/// system clock from domain rules.
abstract interface class IClock {
  Duration elapsed();
}
