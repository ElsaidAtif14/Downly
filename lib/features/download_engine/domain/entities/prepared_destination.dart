/// Opaque handle for a staging location created by a destination store.
///
/// The domain treats [reference] as platform-owned data, never as a raw path.
class PreparedDestination {
  factory PreparedDestination({required String reference}) {
    final normalizedReference = reference.trim();
    if (normalizedReference.isEmpty) {
      throw ArgumentError.value(reference, 'reference', 'must not be empty');
    }
    return PreparedDestination._(normalizedReference);
  }

  const PreparedDestination._(this.reference);

  final String reference;

  @override
  bool operator ==(Object other) =>
      other is PreparedDestination && other.reference == reference;

  @override
  int get hashCode => reference.hashCode;

  @override
  String toString() => 'PreparedDestination($reference)';
}
