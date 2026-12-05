extension Intersperse<T> on Iterable<T> {
  /// The elements with [separator] between each neighbouring pair.
  Iterable<T> intersperse(T separator) sync* {
    var first = true;
    for (final element in this) {
      if (!first) yield separator;
      first = false;
      yield element;
    }
  }
}
