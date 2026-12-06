import 'dart:io';

import 'package:path/path.dart' as p;

import '../database/media_dao.dart';
import 'dataset_paths.dart';
import 'gc_controller.dart';
import 'thumbnail_service.dart';

class GcReport {
  const GcReport({
    this.skipped = false,
    this.removedMediaRows = 0,
    this.removedOrphanFiles = 0,
    this.removedStagingFiles = 0,
  });

  /// True when the sweep did not run (paused or another sweep in progress).
  final bool skipped;
  final int removedMediaRows;
  final int removedOrphanFiles;
  final int removedStagingFiles;
}

/// Garbage-collects media that nothing references (spec 8, 9.4).
///
/// Three things are removed, always only when older than [grace] so an import
/// in flight (file written, caller not yet committed) is never touched:
/// 1. `media_assets` rows with no outfit/product image, plus their file and
///    thumbnails (DB first, then file: a leftover file is an orphan, a
///    dangling row would be a bug);
/// 2. files in `media/` that have no row (crashed import);
/// 3. leftovers in `staging/import/`.
///
/// It checks [GcController] before every deletion, so backup's `pause()` stops
/// it immediately.
class MediaGarbageCollector {
  MediaGarbageCollector({
    required this.paths,
    required this.datasetId,
    required this.dao,
    required this.controller,
    required this.thumbnails,
    this.grace = const Duration(minutes: 10),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final DatasetPaths paths;
  final String datasetId;
  final MediaDao dao;
  final GcController controller;
  final ThumbnailService thumbnails;
  final Duration grace;
  final DateTime Function() _clock;

  /// Runs one sweep; also the startup orphan cleanup.
  Future<GcReport> collect() async {
    final report = await controller.runSweep<GcReport>(_sweep);
    return report ?? const GcReport(skipped: true);
  }

  Future<GcReport> _sweep() async {
    final now = _clock();
    final cutoff = now.subtract(grace);
    var rows = 0;
    var orphans = 0;
    var staging = 0;

    // 1. Unreferenced rows.
    final stale = await dao.findUnreferenced(
      cutoff.toUtc().millisecondsSinceEpoch,
    );
    for (final m in stale) {
      if (!controller.mayContinue) break;
      if (!await dao.deleteIfUnreferenced(m.id)) continue;
      rows++;
      await _deleteFile(paths.resolveMedia(datasetId, m.relativePath));
      await thumbnails.removeFor(m.id);
    }

    // 2. Files without a row.
    final mediaDir = Directory(paths.mediaDir(datasetId));
    if (mediaDir.existsSync() && controller.mayContinue) {
      final known = {
        for (final m in await dao.all()) p.basename(m.relativePath),
      };
      await for (final e in mediaDir.list()) {
        if (!controller.mayContinue) break;
        if (e is! File || known.contains(p.basename(e.path))) continue;
        if (await _olderThan(e, cutoff) && await _deleteFile(e.path)) {
          orphans++;
        }
      }
    }

    // 3. Import staging leftovers.
    final stagingDir = Directory(p.join(paths.stagingDir, 'import'));
    if (stagingDir.existsSync()) {
      await for (final e in stagingDir.list()) {
        if (!controller.mayContinue) break;
        if (e is File &&
            await _olderThan(e, cutoff) &&
            await _deleteFile(e.path)) {
          staging++;
        }
      }
    }

    return GcReport(
      removedMediaRows: rows,
      removedOrphanFiles: orphans,
      removedStagingFiles: staging,
    );
  }

  Future<bool> _olderThan(File f, DateTime cutoff) async {
    try {
      return (await f.lastModified()).isBefore(cutoff);
    } on FileSystemException {
      return false;
    }
  }

  Future<bool> _deleteFile(String path) async {
    try {
      await File(path).delete();
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
