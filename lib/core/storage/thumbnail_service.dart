import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../database/media_dao.dart';
import 'dataset_paths.dart';
import 'image_processor.dart';

/// Lazily creates and caches thumbnails in `cache/thumbnails/` (spec 8).
///
/// Thumbnails are derived data: they live outside the dataset, are never
/// backed up and never touch the database, so creating one does not change
/// `data_revision` (T44). PNG sources keep PNG thumbnails (small text stays
/// sharp); everything else is JPEG.
class ThumbnailService {
  ThumbnailService({
    required this.paths,
    required this.datasetId,
    required this.dao,
  });

  final DatasetPaths paths;
  final String datasetId;
  final MediaDao dao;

  static const defaultMaxEdge = 360;
  static const minMaxEdge = 320;
  static const maxMaxEdge = 480;

  final Map<String, Future<File>> _inFlight = {};

  /// Returns the thumbnail file for [mediaId], creating it when missing.
  /// [maxEdge] is clamped to 320..480. Concurrent calls for the same media and
  /// size share one job. Throws [MediaImportException] when the media is
  /// unknown or its file is unreadable.
  Future<File> thumbnailFor(String mediaId, {int maxEdge = defaultMaxEdge}) {
    final size = maxEdge.clamp(minMaxEdge, maxMaxEdge);
    final key = '${mediaId}_$size';
    final existing = _inFlight[key];
    if (existing != null) return existing;
    final job = _create(mediaId, size);
    _inFlight[key] = job;
    // Block body on purpose: an arrow returning the removed future would make
    // whenComplete wait for itself.
    unawaited(
      job.then<void>(
        (_) {
          _inFlight.remove(key);
        },
        onError: (Object _) {
          _inFlight.remove(key);
        },
      ),
    );
    return job;
  }

  Future<File> _create(String mediaId, int size) async {
    final row = await dao.findById(mediaId);
    if (row == null) {
      throw const MediaImportException(
        MediaImportFailure.unreadable,
        'unknown media',
      );
    }
    final ext = row.mime == 'image/png' ? 'png' : 'jpg';
    final target = File(p.join(paths.thumbnailsDir, '${mediaId}_$size.$ext'));
    if (await target.exists()) return target;
    await Directory(paths.thumbnailsDir).create(recursive: true);
    await writeThumbnail(
      sourcePath: paths.resolveMedia(datasetId, row.relativePath),
      targetPath: target.path,
      maxEdge: size,
    );
    return target;
  }

  /// Deletes every cached thumbnail of [mediaId].
  Future<void> removeFor(String mediaId) async {
    final dir = Directory(paths.thumbnailsDir);
    if (!await dir.exists()) return;
    await for (final e in dir.list()) {
      if (e is File && p.basename(e.path).startsWith('${mediaId}_')) {
        try {
          await e.delete();
        } on FileSystemException {
          // best effort
        }
      }
    }
  }

  /// Settings: clears the whole cache. Returns bytes freed.
  Future<int> clear() async {
    final dir = Directory(paths.thumbnailsDir);
    if (!await dir.exists()) return 0;
    var freed = 0;
    await for (final e in dir.list()) {
      if (e is File) {
        try {
          final len = await e.length();
          await e.delete();
          freed += len;
        } on FileSystemException {
          // best effort
        }
      }
    }
    return freed;
  }
}
