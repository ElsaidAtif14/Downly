import '../entities/download_task.dart';
import '../entities/prepared_destination.dart';
import '../entities/published_artifact.dart';

/// Storage port responsible for staging and safely publishing files.
abstract interface class DownloadDestinationStore {
  /// Creates a staging location for [task].
  Future<PreparedDestination> prepare(DownloadTask task);

  /// Verifies and publishes the staged data as the final artifact.
  Future<PublishedArtifact> finalize(
    DownloadTask task,
    PreparedDestination prepared,
  );

  /// Removes staged data that will not be published.
  Future<void> discard(PreparedDestination prepared);

  /// Deletes a previously published artifact.
  Future<void> deletePublished(PublishedArtifact artifact);

  /// Opens a previously published artifact with the platform handler.
  Future<void> openPublished(PublishedArtifact artifact);
}
