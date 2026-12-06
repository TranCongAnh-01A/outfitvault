/// Keeps backup/restore operations from overlapping (spec 9.4).
///
/// Non-blocking: a second caller is told it is busy rather than queued, because
/// a queued restore would act on stale user confirmation.
class OperationMutex {
  bool _held = false;

  bool get isHeld => _held;

  /// Returns true and takes the lock, or false when it is already held.
  bool tryAcquire() {
    if (_held) return false;
    _held = true;
    return true;
  }

  void release() => _held = false;
}
