/// Platform-independent, opaque reference to where a download will be stored.
///
/// The domain never assumes a raw filesystem path. Platform stores interpret
/// [reference] according to their own storage rules.
class DownloadDestination {
  factory DownloadDestination({
    required String reference,
    required String displayName,
  }) {
    final normalizedReference = reference.trim();
    final normalizedDisplayName = displayName.trim();
    if (normalizedReference.isEmpty) {
      throw ArgumentError.value(reference, 'reference', 'must not be empty');
    }
    if (normalizedDisplayName.isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'must not be empty',
      );
    }
    return DownloadDestination._(
      reference: normalizedReference,
      displayName: normalizedDisplayName,
    );
  }

  const DownloadDestination._({
    required this.reference,
    required this.displayName,
  });

  /// Opaque destination handle understood by a destination store.
  final String reference;

  /// User-facing label for the destination.
  final String displayName;

  @override
  bool operator ==(Object other) =>
      other is DownloadDestination &&
      other.reference == reference &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(reference, displayName);

  @override
  String toString() => 'DownloadDestination($reference)';
}
