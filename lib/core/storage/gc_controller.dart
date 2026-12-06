import 'dart:async';

/// Pause/resume switch for media garbage collection (spec 9.4).
///
/// Backup holds a pause from the start of the snapshot until the ZIP is built
/// and verified. Calls nest: GC runs only when every `pause()` has been
/// matched by a `resume()`. Always resume in a `finally`.
class GcController {
  int _pauses = 0;
  Completer<void>? _running;

  bool get isPaused => _pauses > 0;
  bool get isRunning => _running != null;

  /// Pauses GC. The returned future completes once a sweep that is already in
  /// progress has finished, so the caller can rely on no deletion happening
  /// after `await pause()`.
  Future<void> pause() async {
    _pauses++;
    final running = _running;
    if (running != null) await running.future;
  }

  void resume() {
    if (_pauses > 0) _pauses--;
  }

  /// Used by the collector. Returns false (and does nothing) when paused or
  /// when a sweep is already running.
  Future<T?> runSweep<T>(Future<T> Function() sweep) async {
    if (isPaused || _running != null) return null;
    final done = Completer<void>();
    _running = done;
    try {
      return await sweep();
    } finally {
      _running = null;
      done.complete();
    }
  }

  /// True while a sweep may continue (checked between deletions).
  bool get mayContinue => !isPaused;
}
