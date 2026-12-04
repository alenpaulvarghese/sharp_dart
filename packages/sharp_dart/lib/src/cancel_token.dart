import 'package:meta/meta.dart';

import 'rust/api.dart' as ffi;

/// Cooperative cancellation token for in-flight [Sharp] pipelines.
///
/// Calling [cancel] aborts the underlying Tokio task in the Rust bridge,
/// which drops the `sharp-rs` future and signals `libvips` via
/// `vips_image_set_kill` to stop processing cooperatively.
///
/// A single token may be passed to one or more terminal calls (`toBytes`,
/// `toFile`, `metadata`); calling [cancel] cancels all active operations
/// associated with it.
final class SharpCancelToken {
  static int _nextTaskId = 1;

  final Set<BigInt> _activeTaskIds = <BigInt>{};
  bool _isCancelled = false;

  /// Whether [cancel] has been called on this token.
  bool get isCancelled => _isCancelled;

  /// Allocates and registers a task ID for a terminal FFI call.
  @internal
  BigInt attachTask() {
    final id = BigInt.from(_nextTaskId++);
    _activeTaskIds.add(id);
    return id;
  }

  /// Unregisters a task ID after the FFI call completes.
  @internal
  void detachTask(BigInt taskId) {
    _activeTaskIds.remove(taskId);
  }

  /// Requests cooperative cancellation of all pipelines associated with this
  /// token.
  void cancel() {
    if (_isCancelled) return;
    _isCancelled = true;
    for (final taskId in _activeTaskIds.toList(growable: false)) {
      ffi.cancelTask(taskId: taskId);
    }
    _activeTaskIds.clear();
  }
}
