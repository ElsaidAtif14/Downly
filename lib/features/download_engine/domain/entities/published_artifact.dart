/// Opaque reference to a fully published download artifact.
class PublishedArtifact {
  factory PublishedArtifact({
    required String reference,
    required String displayName,
    int? sizeInBytes,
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
    if (sizeInBytes != null && sizeInBytes < 0) {
      throw ArgumentError.value(
        sizeInBytes,
        'sizeInBytes',
        'must not be negative',
      );
    }
    return PublishedArtifact._(
      reference: normalizedReference,
      displayName: normalizedDisplayName,
      sizeInBytes: sizeInBytes,
    );
  }

  const PublishedArtifact._({
    required this.reference,
    required this.displayName,
    this.sizeInBytes,
  });

  final String reference;
  final String displayName;
  final int? sizeInBytes;

  @override
  bool operator ==(Object other) =>
      other is PublishedArtifact &&
      other.reference == reference &&
      other.displayName == displayName &&
      other.sizeInBytes == sizeInBytes;

  @override
  int get hashCode => Object.hash(reference, displayName, sizeInBytes);
}
