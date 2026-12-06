import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

/// Thrown when `control/active_dataset.json` exists but cannot be trusted.
///
/// We never silently create a new dataset in this case: the old data may still
/// be on disk and the user (or the recovery flow) must decide.
class ActiveDatasetCorruptException implements Exception {
  ActiveDatasetCorruptException(this.message);
  final String message;

  @override
  String toString() => 'ActiveDatasetCorruptException: $message';
}

/// All app-private locations (spec section 8).
///
/// ```
/// <root>/control/active_dataset.json, operation_journal.json
/// <root>/datasets/<id>/database/outfitvault.sqlite, media/, export_marker.json, restore_info.json
/// <root>/cache/thumbnails/   <root>/staging/   <root>/export_tmp/
/// ```
///
/// Pure path arithmetic plus [ensureBaseDirs]; no database access.
class DatasetPaths {
  DatasetPaths(this.root);

  /// App-private root (e.g. `getApplicationSupportDirectory()`).
  final String root;

  static const _datasetIdPattern = r'^[A-Za-z0-9_-]{1,64}$';

  String get controlDir => p.join(root, 'control');
  String get datasetsDir => p.join(root, 'datasets');
  String get cacheDir => p.join(root, 'cache');
  String get thumbnailsDir => p.join(cacheDir, 'thumbnails');
  String get stagingDir => p.join(root, 'staging');
  String get exportTmpDir => p.join(root, 'export_tmp');

  String get activeDatasetFile => p.join(controlDir, 'active_dataset.json');
  String get operationJournalFile =>
      p.join(controlDir, 'operation_journal.json');

  /// Validates a dataset id before it is used as a directory name.
  static bool isValidDatasetId(String id) =>
      RegExp(_datasetIdPattern).hasMatch(id);

  String datasetDir(String datasetId) {
    if (!isValidDatasetId(datasetId)) {
      throw ArgumentError.value(datasetId, 'datasetId', 'invalid dataset id');
    }
    return p.join(datasetsDir, datasetId);
  }

  String databaseDir(String datasetId) =>
      p.join(datasetDir(datasetId), 'database');
  String databaseFile(String datasetId) =>
      p.join(databaseDir(datasetId), 'outfitvault.sqlite');
  String mediaDir(String datasetId) => p.join(datasetDir(datasetId), 'media');
  String exportMarkerFile(String datasetId) =>
      p.join(datasetDir(datasetId), 'export_marker.json');
  String restoreInfoFile(String datasetId) =>
      p.join(datasetDir(datasetId), 'restore_info.json');

  /// Resolves a media path stored relative in the DB (e.g. `media/<uuid>.jpg`)
  /// to an absolute file path, rejecting anything that escapes the dataset.
  String resolveMedia(String datasetId, String relativePath) {
    final base = datasetDir(datasetId);
    final full = p.normalize(p.join(base, relativePath));
    if (!p.isWithin(base, full)) {
      throw ArgumentError.value(
        relativePath,
        'relativePath',
        'escapes dataset',
      );
    }
    return full;
  }

  /// Creates the dataset-independent directories.
  Future<void> ensureBaseDirs() async {
    for (final d in [
      controlDir,
      datasetsDir,
      thumbnailsDir,
      stagingDir,
      exportTmpDir,
    ]) {
      await Directory(d).create(recursive: true);
    }
  }

  /// Creates the directory tree of one dataset.
  Future<void> ensureDatasetDirs(String datasetId) async {
    await Directory(databaseDir(datasetId)).create(recursive: true);
    await Directory(mediaDir(datasetId)).create(recursive: true);
  }
}

/// Reads/writes `control/active_dataset.json` atomically.
///
/// Format: `{"version":1,"datasetId":"<id>"}`.
class ActiveDatasetStore {
  ActiveDatasetStore(this.paths);

  final DatasetPaths paths;

  /// Returns the active dataset id, or null when the file does not exist.
  /// Throws [ActiveDatasetCorruptException] when it exists but is invalid.
  Future<String?> read() async {
    final file = File(paths.activeDatasetFile);
    if (!await file.exists()) return null;
    final Object? json;
    try {
      json = jsonDecode(await file.readAsString());
    } on FormatException catch (e) {
      throw ActiveDatasetCorruptException('not valid JSON: ${e.message}');
    }
    if (json is! Map<String, Object?>) {
      throw ActiveDatasetCorruptException('root is not an object');
    }
    final id = json['datasetId'];
    if (id is! String || !DatasetPaths.isValidDatasetId(id)) {
      throw ActiveDatasetCorruptException('missing or invalid datasetId');
    }
    return id;
  }

  /// Atomically points the app at [datasetId]: write temp file, flush, rename.
  /// A crash leaves either the old or the new file, never a half-written one.
  Future<void> write(String datasetId) async {
    if (!DatasetPaths.isValidDatasetId(datasetId)) {
      throw ArgumentError.value(datasetId, 'datasetId', 'invalid dataset id');
    }
    await Directory(paths.controlDir).create(recursive: true);
    final tmp = File('${paths.activeDatasetFile}.tmp');
    final raf = await tmp.open(mode: FileMode.write);
    try {
      await raf.writeString(jsonEncode({'version': 1, 'datasetId': datasetId}));
      await raf.flush();
    } finally {
      await raf.close();
    }
    await tmp.rename(paths.activeDatasetFile);
  }

  /// First launch: creates the base dirs and a fresh dataset when none is
  /// active; otherwise returns the existing id (and makes sure its directories
  /// exist).
  Future<String> readOrCreate({String Function()? idGenerator}) async {
    await paths.ensureBaseDirs();
    var id = await read();
    if (id == null) {
      id = (idGenerator ?? () => const Uuid().v4())();
      await paths.ensureDatasetDirs(id);
      await write(id);
    } else {
      await paths.ensureDatasetDirs(id);
    }
    return id;
  }
}
