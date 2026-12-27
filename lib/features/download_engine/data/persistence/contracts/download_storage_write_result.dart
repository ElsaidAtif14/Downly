/// Publication outcome reported by a snapshot slot write adapter.
enum DownloadStorageWriteOutcome {
  /// The exact requested publication is durably confirmed.
  committed,

  /// Publication definitively did not occur, and no delayed publication from
  /// that specific write call can occur later.
  notApplied,

  /// Publication outcome cannot be established conclusively.
  indeterminate,
}

/// Immutable outcome of one snapshot slot write operation.
///
/// A failed or timed-out write Future alone never proves [notApplied]; the
/// adapter must prove both non-publication and publication quiescence. Any
/// uncertain outcome must be [indeterminate].
///
/// A [committed] result cannot carry diagnostics. Non-committed results may
/// carry a safe machine-readable [diagnosticCode] and optional static
/// [diagnosticMessage]. Raw exceptions, stack traces, source URLs, credentials,
/// and sensitive paths must never be placed in these public fields.
final class DownloadStorageWriteResult {
  const DownloadStorageWriteResult._({
    required this.outcome,
    this.diagnosticCode,
    this.diagnosticMessage,
  });

  /// The exact requested publication is durably confirmed.
  factory DownloadStorageWriteResult.committed() {
    return const DownloadStorageWriteResult._(
      outcome: DownloadStorageWriteOutcome.committed,
    );
  }

  /// Publication definitively did not occur and cannot occur later.
  factory DownloadStorageWriteResult.notApplied({
    String? diagnosticCode,
    String? diagnosticMessage,
  }) {
    return DownloadStorageWriteResult._validated(
      outcome: DownloadStorageWriteOutcome.notApplied,
      diagnosticCode: diagnosticCode,
      diagnosticMessage: diagnosticMessage,
    );
  }

  /// Publication outcome cannot be established conclusively.
  factory DownloadStorageWriteResult.indeterminate({
    String? diagnosticCode,
    String? diagnosticMessage,
  }) {
    return DownloadStorageWriteResult._validated(
      outcome: DownloadStorageWriteOutcome.indeterminate,
      diagnosticCode: diagnosticCode,
      diagnosticMessage: diagnosticMessage,
    );
  }

  factory DownloadStorageWriteResult._validated({
    required DownloadStorageWriteOutcome outcome,
    String? diagnosticCode,
    String? diagnosticMessage,
  }) {
    final validatedCode = _validateDiagnosticCode(diagnosticCode);
    final validatedMessage = _validateDiagnosticMessage(
      validatedCode,
      diagnosticMessage,
    );
    return DownloadStorageWriteResult._(
      outcome: outcome,
      diagnosticCode: validatedCode,
      diagnosticMessage: validatedMessage,
    );
  }

  /// Outcome classification.
  final DownloadStorageWriteOutcome outcome;

  /// Safe lowercase snake_case diagnostic code for non-committed outcomes.
  final String? diagnosticCode;

  /// Optional static developer-safe explanation tied to [diagnosticCode].
  final String? diagnosticMessage;

  @override
  bool operator ==(Object other) =>
      other is DownloadStorageWriteResult &&
      other.outcome == outcome &&
      other.diagnosticCode == diagnosticCode &&
      other.diagnosticMessage == diagnosticMessage;

  @override
  int get hashCode => Object.hash(outcome, diagnosticCode, diagnosticMessage);

  @override
  String toString() =>
      'DownloadStorageWriteResult(outcome: $outcome, '
      'diagnosticCode: $diagnosticCode)';

  static String? _validateDiagnosticCode(String? code) {
    if (code == null) return null;
    if (code.isEmpty || code.length > 64) {
      throw ArgumentError(
        'diagnosticCode must be 1 to 64 lowercase snake_case characters.',
      );
    }
    final first = code.codeUnitAt(0);
    if (first < 0x61 || first > 0x7A) {
      throw ArgumentError(
        'diagnosticCode must start with a lowercase ASCII letter.',
      );
    }
    for (var index = 1; index < code.length; index++) {
      final codeUnit = code.codeUnitAt(index);
      final isLowercaseLetter = codeUnit >= 0x61 && codeUnit <= 0x7A;
      final isDigit = codeUnit >= 0x30 && codeUnit <= 0x39;
      final isUnderscore = codeUnit == 0x5F;
      if (!isLowercaseLetter && !isDigit && !isUnderscore) {
        throw ArgumentError(
          'diagnosticCode must contain only lowercase letters, digits, and '
          'underscores.',
        );
      }
    }
    return code;
  }

  static String? _validateDiagnosticMessage(
    String? diagnosticCode,
    String? message,
  ) {
    if (message == null) return null;
    if (diagnosticCode == null) {
      throw ArgumentError(
        'diagnosticMessage is only allowed when diagnosticCode is present.',
      );
    }
    if (message.trim().isEmpty) {
      throw ArgumentError('diagnosticMessage must not be empty.');
    }
    if (message.length > 256) {
      throw ArgumentError('diagnosticMessage must not exceed 256 characters.');
    }
    for (final codeUnit in message.codeUnits) {
      if (codeUnit < 0x20 || codeUnit == 0x7F) {
        throw ArgumentError(
          'diagnosticMessage must not contain control characters.',
        );
      }
    }
    return message;
  }
}
