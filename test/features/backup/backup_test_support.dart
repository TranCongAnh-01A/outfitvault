import 'dart:convert';

import 'package:archive/archive_io.dart';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:outfitvault/core/database/app_database.dart';
import 'package:outfitvault/core/database/connection.dart';
import 'package:outfitvault/core/platform/document_bridge.dart';
import 'package:outfitvault/core/storage/dataset_paths.dart';
import 'package:outfitvault/features/backup/data/backup_share_launcher.dart';
import 'package:path/path.dart' as p;

/// A real on-disk dataset with `n` media files, built without the image
/// pipeline so tests stay fast.
class TestDataset {
  TestDataset._(this.root, this.paths, this.datasetId, this.db);

  final Directory root;
  final DatasetPaths paths;
  final String datasetId;
  final AppDatabase db;

  static Future<TestDataset> create({
    String datasetId = 'ds-src',
    int mediaCount = 3,
  }) async {
    final root = Directory.systemTemp.createTempSync('ov_backup');
    final paths = DatasetPaths(root.path);
    await paths.ensureBaseDirs();
    await paths.ensureDatasetDirs(datasetId);
    final db = openDatasetDatabase(paths, datasetId);
    final ds = TestDataset._(root, paths, datasetId, db);
    await db.customStatement('SELECT 1'); // force creation + seed
    await ds.addOutfitWithMedia(mediaCount);
    return ds;
  }

  int _n = 0;

  /// Adds one outfit with [count] images, writing real media files.
  Future<String> addOutfitWithMedia(int count, {String? outfitId}) async {
    final id = outfitId ?? 'outfit-${_n++}';
    await db.customStatement(
      'INSERT INTO outfits (id, title, search_key, created_at, updated_at) '
      "VALUES ('$id', 'Bộ $id', 'bo $id', 1, 1)",
    );
    for (var i = 0; i < count; i++) {
      final mediaId = 'm-$id-$i';
      final bytes = Uint8List.fromList(
        List.generate(2000 + i, (k) => (k * 7 + i + id.length) & 255),
      );
      final rel = 'media/$mediaId.jpg';
      final file = File(paths.resolveMedia(datasetId, rel))
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes);
      await db.customStatement(
        'INSERT INTO media_assets (id, relative_path, mime, byte_size, '
        'sha256, width, height, created_at) VALUES (?, ?, ?, ?, ?, 10, 10, 1)',
        [
          mediaId,
          rel,
          'image/jpeg',
          file.lengthSync(),
          sha256.convert(bytes).toString(),
        ],
      );
      await db.customStatement(
        'INSERT INTO outfit_images (id, outfit_id, media_id, position) '
        "VALUES ('img-$mediaId', '$id', '$mediaId', $i)",
      );
    }
    return id;
  }

  Future<void> edit() => db.customStatement(
    "INSERT OR REPLACE INTO app_settings VALUES ('k', '${_n++}')",
  );

  Future<void> dispose() async {
    await db.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}

/// Scriptable [DocumentBridge]: records calls, copies the file for real into
/// [destination] so tests can inspect the exported bytes.
class FakeDocumentBridge extends DocumentBridge {
  String? createUri = 'content://fake/doc/1';
  Object? copyError;
  int? reportedBytes;
  Future<void> Function()? duringCopy;
  File? destination;
  String? openUri = 'content://fake/doc/open';
  File? sourceZip;
  Object? openCopyError;
  final copied = <String>[];
  final cancelled = <String>[];

  @override
  Future<String?> pickCreateDocument({
    required String suggestedName,
    String mimeType = 'application/zip',
  }) async => createUri;

  @override
  Future<String?> pickOpenDocument({
    List<String> mimeTypes = DocumentBridge.zipMimeTypes,
  }) async => openUri;

  @override
  Future<int> copyUriToFile({
    required String uri,
    required String destPath,
    int? maxBytes,
    String? operationId,
  }) async {
    final error = openCopyError;
    if (error != null) throw error;
    final src = sourceZip!;
    File(destPath).parent.createSync(recursive: true);
    src.copySync(destPath);
    return src.lengthSync();
  }

  @override
  Future<int> copyFileToUri({
    required String sourcePath,
    required String uri,
    String? operationId,
  }) async {
    copied.add(sourcePath);
    await duringCopy?.call();
    final error = copyError;
    if (error != null) throw error;
    final src = File(sourcePath);
    if (destination != null) src.copySync(destination!.path);
    return reportedBytes ?? src.lengthSync();
  }

  @override
  Future<void> cancel(String operationId) async => cancelled.add(operationId);
}

class FakeShareLauncher implements BackupShareLauncher {
  final shared = <String>[];
  Object? error;

  @override
  Future<void> shareFile(String path, String mimeType) async {
    if (error != null) throw error!;
    shared.add(path);
  }
}

String readEntryText(List<int> bytes) => utf8.decode(bytes);

String joinTmp(Directory root, String name) => p.join(root.path, name);

/// Builds a backup ZIP from [files], taking the manifest of [base] and
/// recomputing the file list (so hashes match) unless [keepFileList] is set.
/// [manifestPatch] overrides top-level manifest fields.
File craftZip(
  File out, {
  required Map<String, List<int>> files,
  required Map<String, Object?> baseManifest,
  Map<String, Object?> manifestPatch = const {},
  bool keepFileList = false,
  List<MapEntry<String, List<int>>> extraEntries = const [],
}) {
  final manifest = Map<String, Object?>.from(baseManifest)
    ..addAll(manifestPatch);
  if (!keepFileList) {
    manifest['files'] = [
      for (final e in files.entries)
        if (e.key == 'database/outfitvault.sqlite' ||
            RegExp(r'^media/[A-Za-z0-9_-]+\.(jpg|png)$').hasMatch(e.key))
          {
            'path': e.key,
            'bytes': e.value.length,
            'sha256': sha256.convert(e.value).toString(),
          },
    ];
  }
  final encoder = ZipFileEncoder()..create(out.path);
  encoder.addArchiveFile(
    ArchiveFile.string('manifest.json', jsonEncode(manifest)),
  );
  for (final e in files.entries) {
    encoder.addArchiveFile(ArchiveFile.bytes(e.key, e.value));
  }
  for (final e in extraEntries) {
    encoder.addArchiveFile(ArchiveFile.bytes(e.key, e.value));
  }
  encoder.closeSync();
  return out;
}

/// Reads every file entry of a ZIP into memory (tests only).
Map<String, List<int>> readZipEntries(File zip) {
  final archive = ZipDecoder().decodeBytes(zip.readAsBytesSync());
  return {
    for (final e in archive)
      if (e.isFile) e.name: e.readBytes()!,
  };
}
