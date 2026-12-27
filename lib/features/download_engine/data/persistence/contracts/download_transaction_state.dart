/// Lifecycle state of one candidate download-state transaction.
///
/// [indeterminate] is a permanent terminal state for that transaction once
/// entered. Closure is terminal except for internal pre-terminal verification.
enum DownloadTransactionState { open, committed, aborted, indeterminate }
