import 'download_storage_slot.dart';

/// Raw stored content read from one snapshot slot.
///
/// A null [serializedEnvelope] means the slot has no stored content. A non-null
/// value is returned unchanged, even when malformed, so later recovery stages
/// can classify it. This model performs no parsing or validation.
final class DownloadStorageSlotRead {
  const DownloadStorageSlotRead({required this.slot, this.serializedEnvelope});

  /// Slot from which the content was read.
  final DownloadStorageSlot slot;

  /// Raw serialized envelope content, or null when the slot is absent.
  final String? serializedEnvelope;

  @override
  bool operator ==(Object other) =>
      other is DownloadStorageSlotRead &&
      other.slot == slot &&
      other.serializedEnvelope == serializedEnvelope;

  @override
  int get hashCode => Object.hash(slot, serializedEnvelope);

  @override
  String toString() =>
      'DownloadStorageSlotRead(slot: $slot, '
      'hasContent: ${serializedEnvelope != null})';
}
