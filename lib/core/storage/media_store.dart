import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/media_dao.dart';
import 'dataset_paths.dart';
import 'image_processor.dart';

/// Imports images into the active dataset (spec section 8).
///
/// Flow: source file -> staging (decode check, EXIF orientation, GPS stripped,
/// JPEG/PNG rules) -> rename to `media/<uuid>.<ext>` -> insert the
/// `media_assets` row -> return the media id. The caller then commits its own
/// reference row (`outfit_images` / `product_images`) in its transaction. If
/// the caller never does, the media GC removes the unreferenced row and file
/// after a grace period.
///
/// The original [sourcePath] is never modified or kept: deleting it later does
/// not affect the imported copy (T15).
class MediaStore {
  MediaStore({
    required this.paths,
    required this.datasetId,
    required this.dao,
    this.policy = const MediaPolicy(),
    this.maxConcurrentImports = 2,
    DateTime Function()? clock,
    String Function()? idGenerator,
  }) : _clock = clock ?? DateTime.now,
       _newId = idGenerator ?? (() => const Uuid().v4());

  final DatasetPaths paths;
  final String datasetId;
  final MediaDao dao;
  final MediaPolicy policy;
  final int maxConcurrentImports;
  final DateTime Function() _clock;
  final String Function() _newId;

  int _active = 0;
  final Queue<Completer<void>> _waiting = Queue();

  String get _importStagingDir => p.join(paths.stagingDir, 'import');

  /// Imports one picked image. Throws [MediaImportException] when the file is
  /// not a usable image; nothing is left behind in that case.
  Future<String> importImage(String sourcePath) async {
    await _acquire();
    String? staged;
    String? finalPath;
    try {
      await Directory(_importStagingDir).create(recursive: true);
      await Directory(paths.mediaDir(datasetId)).create(recursive: true);

      final id = _newId();
      staged = p.join(_importStagingDir, '$id.tmp');
      final processed = await processImageFile(
        sourcePath: sourcePath,
        stagedPath: staged,
        policy: policy,
      );

      final relative = 'media/$id.${processed.extension}';
      finalPath = paths.resolveMedia(datasetId, relative);
      try {
        await File(staged).rename(finalPath);
      } on FileSystemException catch (e) {
        throw MediaImportException(MediaImportFailure.saveFailed, e.message);
      }
      staged = null;

      try {
        await dao.insert(
          MediaAssetsCompanion.insert(
            id: id,
            relativePath: relative,
            mime: processed.mime,
            byteSize: processed.byteSize,
            sha256: processed.sha256Hex,
            width: processed.width,
            height: processed.height,
            createdAt: _clock().toUtc().millisecondsSinceEpoch,
          ),
        );
      } on Object {
        await _deleteQuietly(finalPath);
        finalPath = null;
        throw const MediaImportException(
          MediaImportFailure.saveFailed,
          'database',
        );
      }
      return id;
    } finally {
      if (staged != null) await _deleteQuietly(staged);
      _release();
    }
  }

  /// Absolute file of a media row, or null when the row is unknown.
  Future<File?> fileFor(String mediaId) async {
    final row = await dao.findById(mediaId);
    if (row == null) return null;
    return File(paths.resolveMedia(datasetId, row.relativePath));
  }

  Future<void> _acquire() async {
    if (_active < maxConcurrentImports) {
      _active++;
      return;
    }
    final waiter = Completer<void>();
    _waiting.add(waiter);
    await waiter.future; // slot is handed over by _release
  }

  void _release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeFirst().complete();
    } else {
      _active--;
    }
  }

  Future<void> _deleteQuietly(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Leftovers are swept by the GC / startup cleanup.
    }
  }
}
