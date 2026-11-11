import 'dart:async';

/// Thrown when a cancellable operation observes an already-cancelled
/// [CancellationToken].
class OperationCancelledException implements Exception {
  /// Creates an [OperationCancelledException].
  const OperationCancelledException();

  @override
  String toString() => 'OperationCancelledException: operation was cancelled';
}

/// Cooperative cancellation signal for long-running asynchronous work.
///
/// The owner creates a token, passes it to the operation, and calls [cancel]
/// from its teardown hook (for example `ref.onDispose`). The operation calls
/// [throwIfCancelled] between await points and may await [whenCancelled] to
/// abort a blocking wait.
class CancellationToken {
  final Completer<void> _cancelled = Completer<void>();

  /// Whether [cancel] has been called.
  bool get isCancelled => _cancelled.isCompleted;

  /// Completes when the token is cancelled; never completes otherwise.
  Future<void> get whenCancelled => _cancelled.future;

  /// Marks the operation as cancelled. Calling it more than once is a no-op.
  void cancel() {
    if (!_cancelled.isCompleted) {
      _cancelled.complete();
    }
  }

  /// Throws [OperationCancelledException] when [cancel] has been called.
  void throwIfCancelled() {
    if (isCancelled) {
      throw const OperationCancelledException();
    }
  }
}
