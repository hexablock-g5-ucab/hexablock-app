/// A value that may be absent, for contracts where "no value" is a valid
/// answer, such as an empty history or a game without a level.
sealed class Optional<T> {
  const Optional();

  bool get isPresent;
}

/// A present value.
final class Some<T> extends Optional<T> {
  const Some(this.value);

  final T value;

  @override
  bool get isPresent => true;

  @override
  bool operator ==(Object other) => other is Some<T> && other.value == value;

  @override
  int get hashCode => Object.hash(Some, value);

  @override
  String toString() => 'Some($value)';
}

/// No value.
final class None<T> extends Optional<T> {
  const None();

  @override
  bool get isPresent => false;

  @override
  bool operator ==(Object other) => other is None<T>;

  @override
  int get hashCode => (None).hashCode;

  @override
  String toString() => 'None';
}
