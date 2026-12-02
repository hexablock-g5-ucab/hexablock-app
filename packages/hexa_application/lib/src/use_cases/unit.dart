/// The result of an operation that succeeded with nothing to return.
final class Unit {
  const Unit._();

  /// The only value.
  static const Unit value = Unit._();

  @override
  String toString() => 'Unit';
}
